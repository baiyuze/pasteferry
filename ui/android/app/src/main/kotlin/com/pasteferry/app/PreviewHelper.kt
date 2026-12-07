package com.pasteferry.app

import android.annotation.SuppressLint
import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.pdf.PdfRenderer
import android.media.MediaMetadataRetriever
import android.media.MediaPlayer
import android.os.Build
import android.os.ParcelFileDescriptor
import android.view.Gravity
import android.view.Surface
import android.view.View
import android.webkit.RenderProcessGoneDetail
import android.webkit.WebResourceRequest
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.FrameLayout
import android.widget.ProgressBar
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory
import io.flutter.view.TextureRegistry
import java.io.File
import java.io.FileOutputStream
import java.security.MessageDigest

/**
 * 零第三方依赖的 Android 原生文件缩略图、PDF 多页渲染、沙箱 WebView 与硬件解码音视频播放：
 * - PDF 使用系统内置 PdfRenderer
 * - 视频/音频使用系统内置 MediaPlayer + SurfaceTexture
 * - HTML 使用系统内置沙箱 WebView（禁外网与本地文件访问）
 */
internal class PreviewHelper(private val context: Context) {

    fun fileThumbnail(path: String, maxSize: Int = 512): Map<String, Any>? {
        val file = File(path)
        if (!file.isFile || !file.canRead()) return null
        val ext = file.extension.lowercase()
        val limit = maxSize.coerceIn(128, 1600)
        return when (ext) {
            "pdf" -> renderPdfPage(file, 0, limit)
            "mp4", "mov", "mkv", "webm", "avi", "3gp", "m4v" -> renderVideoThumb(file, limit)
            else -> null
        }
    }

    fun renderPdfPage(file: File, pageIndex: Int, maxSize: Int): Map<String, Any>? {
        if (!file.isFile || !file.canRead()) return null
        val limit = maxSize.coerceIn(128, 2048)
        val out = cacheFile("pdf", file, "p${pageIndex}_$limit")
        val pfd = ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_ONLY)
        pfd.use { fd ->
            PdfRenderer(fd).use { renderer ->
                val count = renderer.pageCount
                if (count <= 0) return null
                val idx = pageIndex.coerceIn(0, count - 1)
                if (out.isFile && out.length() > 0) {
                    return mapOf("path" to out.path, "pageCount" to count, "page" to idx)
                }
                renderer.openPage(idx).use { page ->
                    val scale = minOf(
                        limit.toFloat() / page.width.coerceAtLeast(1),
                        limit.toFloat() / page.height.coerceAtLeast(1),
                    ).coerceAtMost(3f)
                    val w = (page.width * scale).toInt().coerceAtLeast(1)
                    val h = (page.height * scale).toInt().coerceAtLeast(1)
                    val bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
                    try {
                        val canvas = Canvas(bmp)
                        canvas.drawColor(Color.WHITE)
                        page.render(bmp, null, null, PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY)
                        savePng(bmp, out)
                    } finally {
                        bmp.recycle()
                    }
                    return mapOf("path" to out.path, "pageCount" to count, "page" to idx, "width" to w, "height" to h)
                }
            }
        }
    }

    private fun renderVideoThumb(file: File, maxSize: Int): Map<String, Any>? {
        val out = cacheFile("vid", file, "$maxSize")
        if (out.isFile && out.length() > 0) {
            return mapOf("path" to out.path)
        }
        val retriever = MediaMetadataRetriever()
        try {
            retriever.setDataSource(file.path)
            val raw = retriever.getFrameAtTime(0, MediaMetadataRetriever.OPTION_CLOSEST_SYNC) ?: return null
            val bmp = scaleDown(raw, maxSize)
            try {
                savePng(bmp, out)
            } finally {
                if (bmp !== raw) bmp.recycle()
                raw.recycle()
            }
            return mapOf("path" to out.path)
        } catch (_: Exception) {
            return null
        } finally {
            try {
                retriever.release()
            } catch (_: Exception) {
            }
        }
    }

    private fun scaleDown(src: Bitmap, maxSize: Int): Bitmap {
        val longest = maxOf(src.width, src.height)
        if (longest <= maxSize || longest <= 0) return src
        val ratio = maxSize.toFloat() / longest
        val w = (src.width * ratio).toInt().coerceAtLeast(1)
        val h = (src.height * ratio).toInt().coerceAtLeast(1)
        return Bitmap.createScaledBitmap(src, w, h, true)
    }

    private fun cacheFile(prefix: String, file: File, tag: String): File {
        val dir = File(context.cacheDir, "preview-thumbs").apply { mkdirs() }
        val key = "${file.path}|${file.length()}|${file.lastModified()}|$tag"
        val digest = MessageDigest.getInstance("SHA-256").digest(key.toByteArray())
            .take(10).joinToString("") { "%02x".format(it) }
        return File(dir, "${prefix}_$digest.png")
    }

    private fun savePng(bmp: Bitmap, out: File) {
        val tmp = File(out.path + ".partial")
        FileOutputStream(tmp).use { fos ->
            bmp.compress(Bitmap.CompressFormat.PNG, 92, fos)
        }
        if (!tmp.renameTo(out)) {
            tmp.copyTo(out, overwrite = true)
            tmp.delete()
        }
        trimCache(out.parentFile)
    }

    private fun trimCache(dir: File?) {
        val files = dir?.listFiles()?.filter { it.isFile } ?: return
        var total = files.sumOf { it.length() }
        val maxBytes = 50L * 1024 * 1024
        val keepBytes = 35L * 1024 * 1024
        if (total <= maxBytes) return
        for (f in files.sortedBy { it.lastModified() }) {
            if (total <= keepBytes) break
            val sz = f.length()
            if (f.delete()) total -= sz
        }
    }
}

/** 单实例排他硬件解码音视频播放器（MediaPlayer + SurfaceTexture），严格释放内存。 */
internal class AndroidMediaController(private val textures: TextureRegistry) {
    private var nextId = 1
    private var activeId = 0
    private var player: MediaPlayer? = null
    private var surfaceEntry: TextureRegistry.SurfaceTextureEntry? = null
    private var surface: Surface? = null
    private var completed = false

    @Synchronized
    fun open(path: String): Map<String, Any>? {
        disposeAll()
        val file = File(path)
        if (!file.isFile || !file.canRead()) return null
        val entry = textures.createSurfaceTexture()
        val surf = Surface(entry.surfaceTexture())
        val mp = MediaPlayer()
        try {
            mp.setDataSource(file.path)
            mp.setSurface(surf)
            mp.prepare()
            // 默认静音播放，由用户手动开启声音
            mp.setVolume(0f, 0f)
            val w = mp.videoWidth
            val h = mp.videoHeight
            val hasVideo = w > 0 && h > 0
            if (hasVideo) {
                entry.surfaceTexture().setDefaultBufferSize(w, h)
                mp.seekTo(0)
            }
            var quarterTurns = 0
            if (hasVideo) {
                val retriever = MediaMetadataRetriever()
                try {
                    retriever.setDataSource(file.path)
                    val rot = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_ROTATION)?.toIntOrNull() ?: 0
                    quarterTurns = ((rot / 90) % 4 + 4) % 4
                } catch (_: Exception) {
                } finally {
                    try { retriever.release() } catch (_: Exception) {}
                }
            }
            val id = nextId++
            completed = false
            mp.setOnCompletionListener { completed = true }
            activeId = id
            player = mp
            surfaceEntry = entry
            surface = surf
            val out = mutableMapOf<String, Any>(
                "playerId" to id,
                "durationMs" to mp.duration.coerceAtLeast(0),
                "width" to w,
                "height" to h,
                "hasVideo" to hasVideo,
                "hasAudio" to true,
                "rotationQuarterTurns" to quarterTurns,
            )
            if (hasVideo) out["textureId"] = entry.id()
            return out
        } catch (_: Exception) {
            try { mp.release() } catch (_: Exception) {}
            try { surf.release() } catch (_: Exception) {}
            try { entry.release() } catch (_: Exception) {}
            return null
        }
    }

    @Synchronized
    fun play(playerId: Int) {
        if (activeId != playerId) return
        val mp = player ?: return
        if (completed) {
            completed = false
            mp.seekTo(0)
        }
        mp.start()
    }

    @Synchronized
    fun pause(playerId: Int) {
        if (activeId != playerId) return
        val mp = player ?: return
        if (mp.isPlaying) mp.pause()
    }

    @Synchronized
    fun seek(playerId: Int, positionMs: Int) {
        if (activeId != playerId) return
        completed = false
        player?.seekTo(positionMs.coerceAtLeast(0))
    }

    @Synchronized
    fun setVolume(playerId: Int, volume: Float) {
        if (activeId != playerId) return
        val v = volume.coerceIn(0f, 1f)
        player?.setVolume(v, v)
    }

    @Synchronized
    fun status(playerId: Int): Map<String, Any>? {
        if (activeId != playerId) return null
        val mp = player ?: return null
        return mapOf(
            "positionMs" to mp.currentPosition.coerceAtLeast(0),
            "durationMs" to mp.duration.coerceAtLeast(0),
            "playing" to mp.isPlaying,
            "completed" to completed,
        )
    }

    @Synchronized
    fun dispose(playerId: Int) {
        if (activeId != playerId) return
        disposeAll()
    }

    @Synchronized
    fun disposeAll() {
        try { player?.stop() } catch (_: Exception) {}
        try { player?.release() } catch (_: Exception) {}
        try { surface?.release() } catch (_: Exception) {}
        try { surfaceEntry?.release() } catch (_: Exception) {}
        player = null
        surface = null
        surfaceEntry = null
        activeId = 0
        completed = false
    }
}

internal class AndroidWebPreviewFactory : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        @Suppress("UNCHECKED_CAST")
        val map = args as? Map<String, Any?>
        return AndroidSandboxedWebView(
            context = context,
            html = map?.get("html") as? String,
            filePath = map?.get("filePath") as? String,
            dark = map?.get("dark") as? Boolean ?: false,
        )
    }
}

@SuppressLint("SetJavaScriptEnabled")
private class AndroidSandboxedWebView(
    context: Context,
    html: String?,
    filePath: String?,
    dark: Boolean,
) : PlatformView {
    private val container = FrameLayout(context)
    private val spinner = ProgressBar(context).apply {
        isIndeterminate = true
    }
    private val webView = WebView(context).apply {
        setBackgroundColor(if (dark) Color.parseColor("#18181B") else Color.WHITE)
        settings.javaScriptEnabled = true
        settings.blockNetworkLoads = true
        settings.allowFileAccess = false
        settings.allowContentAccess = false
        settings.domStorageEnabled = false
        webViewClient = object : WebViewClient() {
            override fun shouldOverrideUrlLoading(view: WebView?, request: WebResourceRequest?): Boolean {
                val scheme = request?.url?.scheme?.lowercase() ?: ""
                return scheme != "about" && scheme != "data"
            }

            override fun onPageFinished(view: WebView?, url: String?) {
                spinner.visibility = View.GONE
            }

            override fun onRenderProcessGone(view: WebView?, detail: RenderProcessGoneDetail?): Boolean {
                spinner.visibility = View.GONE
                return true
            }
        }
        var content = html ?: ""
        if (content.isEmpty() && !filePath.isNullOrEmpty()) {
            val f = File(filePath)
            if (f.isFile && f.length() <= 4L * 1024 * 1024) {
                content = runCatching { f.readText(Charsets.UTF_8) }.getOrDefault("")
            }
        }
        if (content.isNotEmpty()) {
            val head = content.take(256).lowercase()
            if (!head.contains("<html") && !head.contains("<!doctype")) {
                val fg = if (dark) "#E5E7EB" else "#1F2937"
                val bg = if (dark) "#18181B" else "#FFFFFF"
                content = "<!doctype html><html><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width,initial-scale=1\"><style>html,body{margin:0;padding:12px;background:$bg;color:$fg;font-family:sans-serif;font-size:14px;line-height:1.6;word-break:break-word;}img,svg,table{max-width:100%;height:auto;}</style></head><body>$content</body></html>"
            }
            loadDataWithBaseURL("about:blank", content, "text/html", "utf-8", null)
        } else {
            spinner.visibility = View.GONE
        }
    }

    init {
        container.addView(
            webView,
            FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT,
            ),
        )
        container.addView(
            spinner,
            FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.WRAP_CONTENT,
                FrameLayout.LayoutParams.WRAP_CONTENT,
                Gravity.CENTER,
            ),
        )
    }

    override fun getView(): View = container

    override fun dispose() {
        spinner.visibility = View.GONE
        webView.stopLoading()
        webView.loadUrl("about:blank")
        webView.destroy()
    }
}
