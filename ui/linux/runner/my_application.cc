#include "my_application.h"

#include <flutter_linux/flutter_linux.h>
#ifdef GDK_WINDOWING_X11
#include <gdk/gdkx.h>
#endif

#include "flutter/generated_plugin_registrant.h"

struct _MyApplication {
  GtkApplication parent_instance;
  FlMethodChannel* lifecycle_channel;
  char** dart_entrypoint_arguments;
  GtkWindow* window;  // 已经打开的窗口：再次启动时把它调到前面，而不是再开一个
};

// 与 macOS、Windows 一致：默认 960×640，最小 760×520
static const int kDefaultWidth = 960;
static const int kDefaultHeight = 640;
static const int kMinWidth = 760;
static const int kMinHeight = 520;

// set_window_icon 用随程序一起发布的图标。装了 .deb（或运行过 install.sh）时，
// 桌面会按应用 ID 找到系统里的图标；直接解压运行时靠这一份。
static void set_window_icon(GtkWindow* window) {
  gtk_window_set_icon_name(window, APPLICATION_ID);
  g_autofree gchar* exe = g_file_read_link("/proc/self/exe", nullptr);
  if (exe == nullptr) {
    return;
  }
  g_autofree gchar* dir = g_path_get_dirname(exe);
  g_autofree gchar* icon = g_build_filename(dir, "data", "flutter_assets", "assets", "app_icon.png", nullptr);
  gtk_window_set_icon_from_file(window, icon, nullptr);
}

G_DEFINE_TYPE(MyApplication, my_application, GTK_TYPE_APPLICATION)

// Called when first Flutter frame received.
static void first_frame_cb(MyApplication* self, FlView* view) {
  gtk_widget_show(gtk_widget_get_toplevel(GTK_WIDGET(view)));
}

static gboolean close_window(GtkWidget*, GdkEvent*, gpointer data) {
  auto* self = MY_APPLICATION(data);
  if (self->lifecycle_channel != nullptr) {
    fl_method_channel_invoke_method(self->lifecycle_channel, "closeRequested", nullptr,
                                   nullptr, nullptr, nullptr);
  }
  return TRUE;
}

// 界面缩放（设置 →「外观」）：最小尺寸跟着放大。窗口比它小时 GTK 会把窗口放大到装得下 view。
// 不超出屏幕的工作区（留出标题栏），屏幕放不下时 Flutter 那边自己降倍数
static void apply_ui_scale(MyApplication* self, double scale) {
  if (self->window == nullptr) return;
  GtkWidget* view = gtk_bin_get_child(GTK_BIN(self->window));
  if (view == nullptr) return;
  if (scale <= 0) scale = 1.0;
  int w = static_cast<int>(kMinWidth * scale + 0.5);
  int h = static_cast<int>(kMinHeight * scale + 0.5);
  GdkDisplay* display = gtk_widget_get_display(GTK_WIDGET(self->window));
  GdkWindow* gdk_window = gtk_widget_get_window(GTK_WIDGET(self->window));
  GdkMonitor* monitor = gdk_window != nullptr ? gdk_display_get_monitor_at_window(display, gdk_window)
                                              : gdk_display_get_primary_monitor(display);
  if (monitor != nullptr) {
    GdkRectangle area;
    gdk_monitor_get_workarea(monitor, &area);
    w = MIN(w, area.width);
    h = MIN(h, area.height - 64);
  }
  gtk_widget_set_size_request(view, w, h);
}

static void lifecycle_method(FlMethodChannel*, FlMethodCall* call, gpointer data) {
  auto* self = MY_APPLICATION(data);
  if (g_strcmp0(fl_method_call_get_name(call), "hideWindow") == 0) {
    gtk_widget_hide(GTK_WIDGET(self->window));
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else if (g_strcmp0(fl_method_call_get_name(call), "releasePreviews") == 0) {
    g_autoptr(FlValue) ok = fl_value_new_bool(TRUE);
    fl_method_call_respond_success(call, ok, nullptr);
  } else if (g_strcmp0(fl_method_call_get_name(call), "setUiScale") == 0) {
    FlValue* args = fl_method_call_get_args(call);
    FlValue* v = args != nullptr && fl_value_get_type(args) == FL_VALUE_TYPE_MAP
                     ? fl_value_lookup_string(args, "scale")
                     : nullptr;
    apply_ui_scale(self, v != nullptr && fl_value_get_type(v) == FL_VALUE_TYPE_FLOAT ? fl_value_get_float(v) : 1.0);
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else {
    fl_method_call_respond_not_implemented(call, nullptr);
  }
}

// Implements GApplication::activate.
static void my_application_activate(GApplication* application) {
  MyApplication* self = MY_APPLICATION(application);
  if (self->window != nullptr) {
    gtk_window_present(self->window);
    return;
  }
  GtkWindow* window =
      GTK_WINDOW(gtk_application_window_new(GTK_APPLICATION(application)));
  self->window = window;
  g_object_add_weak_pointer(G_OBJECT(window), reinterpret_cast<gpointer*>(&self->window));

  // Use a header bar when running in GNOME as this is the common style used
  // by applications and is the setup most users will be using (e.g. Ubuntu
  // desktop).
  // If running on X and not using GNOME then just use a traditional title bar
  // in case the window manager does more exotic layout, e.g. tiling.
  // If running on Wayland assume the header bar will work (may need changing
  // if future cases occur).
  gboolean use_header_bar = TRUE;
#ifdef GDK_WINDOWING_X11
  GdkScreen* screen = gtk_window_get_screen(window);
  if (GDK_IS_X11_SCREEN(screen)) {
    const gchar* wm_name = gdk_x11_screen_get_window_manager_name(screen);
    if (g_strcmp0(wm_name, "GNOME Shell") != 0) {
      use_header_bar = FALSE;
    }
  }
#endif
  if (use_header_bar) {
    GtkHeaderBar* header_bar = GTK_HEADER_BAR(gtk_header_bar_new());
    gtk_widget_show(GTK_WIDGET(header_bar));
    gtk_header_bar_set_title(header_bar, "PasteFerry");
    gtk_header_bar_set_show_close_button(header_bar, TRUE);
    gtk_window_set_titlebar(window, GTK_WIDGET(header_bar));
  } else {
    gtk_window_set_title(window, "PasteFerry");
  }
  gtk_window_set_title(window, "PasteFerry");
  set_window_icon(window);

  gtk_window_set_default_size(window, kDefaultWidth, kDefaultHeight);
  gtk_window_set_position(window, GTK_WIN_POS_CENTER);

  g_autoptr(FlDartProject) project = fl_dart_project_new();
  fl_dart_project_set_dart_entrypoint_arguments(
      project, self->dart_entrypoint_arguments);

  FlView* view = fl_view_new(project);
  gtk_widget_set_size_request(GTK_WIDGET(view), kMinWidth, kMinHeight);
  GdkRGBA background_color;
  // Background defaults to black, override it here if necessary, e.g. #00000000
  // for transparent.
  gdk_rgba_parse(&background_color, "#000000");
  fl_view_set_background_color(view, &background_color);
  gtk_widget_show(GTK_WIDGET(view));
  gtk_container_add(GTK_CONTAINER(window), GTK_WIDGET(view));

  // Show the window when Flutter renders.
  // Requires the view to be realized so we can start rendering.
  g_signal_connect_swapped(view, "first-frame", G_CALLBACK(first_frame_cb),
                           self);
  gtk_widget_realize(GTK_WIDGET(view));

  fl_register_plugins(FL_PLUGIN_REGISTRY(view));
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  self->lifecycle_channel = fl_method_channel_new(
      fl_engine_get_binary_messenger(fl_view_get_engine(view)),
      "com.pasteferry.app/lifecycle", FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(self->lifecycle_channel, lifecycle_method, self, nullptr);
  g_signal_connect(window, "delete-event", G_CALLBACK(close_window), self);

  gtk_widget_grab_focus(GTK_WIDGET(view));
}

// Implements GApplication::local_command_line.
static gboolean my_application_local_command_line(GApplication* application,
                                                  gchar*** arguments,
                                                  int* exit_status) {
  MyApplication* self = MY_APPLICATION(application);
  // Strip out the first argument as it is the binary name.
  self->dart_entrypoint_arguments = g_strdupv(*arguments + 1);

  g_autoptr(GError) error = nullptr;
  if (!g_application_register(application, nullptr, &error)) {
    g_warning("Failed to register: %s", error->message);
    *exit_status = 1;
    return TRUE;
  }

  g_application_activate(application);
  *exit_status = 0;

  return TRUE;
}

// Implements GApplication::startup.
static void my_application_startup(GApplication* application) {
  // MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application startup.

  G_APPLICATION_CLASS(my_application_parent_class)->startup(application);
}

// Implements GApplication::shutdown.
static void my_application_shutdown(GApplication* application) {
  // MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application shutdown.

  G_APPLICATION_CLASS(my_application_parent_class)->shutdown(application);
}

// Implements GObject::dispose.
static void my_application_dispose(GObject* object) {
  MyApplication* self = MY_APPLICATION(object);
  g_clear_object(&self->lifecycle_channel);
  g_clear_pointer(&self->dart_entrypoint_arguments, g_strfreev);
  G_OBJECT_CLASS(my_application_parent_class)->dispose(object);
}

static void my_application_class_init(MyApplicationClass* klass) {
  G_APPLICATION_CLASS(klass)->activate = my_application_activate;
  G_APPLICATION_CLASS(klass)->local_command_line =
      my_application_local_command_line;
  G_APPLICATION_CLASS(klass)->startup = my_application_startup;
  G_APPLICATION_CLASS(klass)->shutdown = my_application_shutdown;
  G_OBJECT_CLASS(klass)->dispose = my_application_dispose;
}

static void my_application_init(MyApplication* self) {}

MyApplication* my_application_new() {
  // Set the program name to the application ID, which helps various systems
  // like GTK and desktop environments map this running application to its
  // corresponding .desktop file. This ensures better integration by allowing
  // the application to be recognized beyond its binary name.
  g_set_prgname(APPLICATION_ID);

  // 不加 G_APPLICATION_NON_UNIQUE：同一个用户只运行一个界面，再次启动只会激活已有的窗口
  return MY_APPLICATION(g_object_new(my_application_get_type(),
                                     "application-id", APPLICATION_ID, "flags",
                                     static_cast<GApplicationFlags>(0), nullptr));
}
