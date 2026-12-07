# 隔空贴：全端内容查看与预览方案

> 已定稿 · 2026-12-07 · 单期按序实施（基于客户端 2.15.x）
>
> 目标：让 **macOS / Windows / Linux 主窗口、快捷粘贴窗口、Android 客户端、手机网页传输（`web/phone`）** 全部具备完整、顺滑、一致的内容查看与预览能力。
>
> 包体红线：**绝不为了预览牺牲安装包体积**。核心预览全部依托 Go 标准库 + Flutter 引擎自带能力 + 各平台系统原生 API 完成，**零重型第三方依赖**，各端安装包增量严格控制在百 KB 以内。
>
> 协议兼容：**不改动设备间同步协议 `wire.proto`**，仅对本机 UI ↔ Go 核心的 `daemon.proto`（及 `webshare` 本地接口）做向后兼容增量扩展，按 MINOR 版本演进。

---

## 1. 概览

目前隔空贴在“传输与同步”上已经打通了桌面与安卓全端，但在“点开看内容”上明显滞后：

- 桌面主窗口（「复制记录」「收藏」）只有图片记录可点击预览，文字、链接、HTML、普通文件、文件夹全部不可点击，只能靠鼠标悬停 0.5 秒看一个不能滚动、不能划词、最多 15 行/10 个文件的悬浮框。
- 桌面快捷粘贴窗口纯键盘操作时看不到任何预览。
- Android 客户端点开记录只有简陋底部抽屉：图片复用列表里的 160px 缩略图、限高 224px、不能点开全屏缩放与多图翻看；长文本截断在 4000 字；文件只能看名字列表，无法预览文本文件内容或调用系统应用打开；「隔空传送」收到的文件不支持直接查看。

本方案参考 UniClipboard 的内容工作台预览体验，并贴合隔空贴**离线隐私、轻量零重依赖、多主题（含像素主题）、全端统一架构**的约束，**全部纳入同一期，按以下 7 个步骤依次落地**：

1. **后端与协议**：扩展 `daemon.proto`（`GetClipDetail` + `PreviewFile`），在 Go 核心实现分页文本、HTML、图片头信息、目录与压缩包清单、零依赖 `docpreview`（`.docx / .xlsx / .pptx / .pages / .numbers / .key / .rtf / .csv / .tsv`）以及隔空传送文件预览。
2. **原生平台能力**：补齐 macOS `QLPreviewPanel`（Quick Look）、Windows `ShellExecuteExW` / `IShellItemImageFactory` / `WIC`、Linux `xdg-open`、Android `openFile` / `PdfRenderer` / 视频封面，以及三端快捷窗口 `setPreviewExpanded`。
3. **跨端共享预览组件与文案**：抽出 `ui/lib/widgets/record_viewer/`（棋盘格图片/多图缩放、全文分页/HTML/链接/颜色/JSON/代码、文件/目录/压缩包/表格/文档、元信息卡、状态占位），同步补齐 18 种语言文案。
4. **桌面主窗口与隔空传送**：`HistoryPage` / `FavoritesPage` 升级为响应式分栏（宽屏右栏 + 窄屏弹窗）+ 缩略图 + 键盘导航；`SendPage` 接入已完成传输文件查看。
5. **Android 客户端**：`RecordsTab` 升级为独立 `RecordDetailPage` + `FullScreenImageViewer`；`TransfersTab` 接入同一套文件查看流。
6. **快捷粘贴窗口 & 手机网页端**：`PickerView` 支持按需展开侧边预览栏；`webshare` & `web/phone` 复用 Go 核心预览接口补齐多图/长文/文件/压缩包/文档查看。
7. **全端测试与包体验收**：运行 Go 单元测试、Flutter 分析与测试、网页端构建，并核对各端零重型依赖。

---

## 2. 现状与痛点定位

| 模块 / 文件 | 当前实现 | 具体缺口 |
| --- | --- | --- |
| 桌面历史与收藏<br>`ui/lib/pages/history_page.dart`<br>`ui/lib/pages/favorites_page.dart` | 仅 `r.imageCount > 0` 可 `onTap` 打开 `ImagePreviewDialog`；其余 `onTap: null` | 点击文字/链接/文件无响应；列表无图片缩略图；无选中态与常驻预览区 |
| 桌面图片弹窗<br>`ui/lib/widgets/image_preview_dialog.dart` | 纯色底 `InteractiveViewer`，支持多图翻页与下载 | 透明 PNG 无棋盘格底；不展示分辨率/格式/来源/大小；不能直接在预览里复制、收藏、系统打开或快速查看 |
| 桌面悬停浮层<br>`ui/lib/widgets/record_hover.dart` | 鼠标悬停 0.5s 显示 `IgnorePointer` 卡片，文字限 15 行，文件限 10 条 | 不可滚动、不可局部选字复制、不可点击链接、纯键盘无法触发 |
| 桌面快捷窗口<br>`ui/lib/picker/picker_view.dart` | 固定 `560×460` 列表 + 鼠标悬停浮层 | 方向键切换条目时无法看全文或大图 |
| Android 记录与传送<br>`ui/lib/mobile/records_tab.dart`<br>`ui/lib/mobile/transfers_tab.dart` | `_RecordSheet` 底部抽屉；图片复用列表 `_Preview(cacheWidth: 160)`；`TransfersTab` 只有保存/分享 | 图片发糊、无法全屏与双指缩放、多图只能看第 1 张；文本截断 4000 字；文件无法预览或用其他 App 打开；隔空传送文件不能查看 |
| Go 核心接口<br>`client-core/internal/sync/favorite.go`<br>`client-core/internal/sync/engine.go` | `ClipDetail` 写死 `maxRunes = 4000`，仅返回纯文本、`source_paths`、`local_paths`；`GetImagePreview` 只按图片序号返回 | 无全文分段读取、无 HTML 原文、无图片尺寸/格式元信息、无法映射单个文件条目与本地路径、无文本文件片段/目录子项读取 |

---

## 3. 设计原则

1. **所有记录皆可查看**：不论状态（`READY` / `REMOTE_ONLY` / `FETCHING` / `FAILED` / `EXPIRED`）与类型（文字 / 链接 / HTML / 图片 / 多图 / 文件 / 文件夹），点击条目总有明确且一致的查看界面。
2. **查看不污染剪贴板**：浏览、缩放、阅读、下载大文件用于预览时，一律走 `Fetch(preserve_clipboard: true)`，绝不静默覆盖用户当前剪贴板；只有明确点击「放入剪贴板 / 复制」时才写入。
3. **严格离线与隐私边界**：
   - 所有子类型识别（URL 拆解、颜色值、JSON、代码）100% 在本地完成，**默认绝不发起任何外部 HTTP 请求去抓取网页标题或缩略图**。
   - 任何文件内预览接口必须经 Go 核心做路径归属与符号链接逃逸校验，只能读取该条 `clip_id`（或 `transfer_id`）绑定的本地目录内的文件。
4. **严格守住包体红线（零重型依赖）**：
   - **绝不引入** Chromium WebView、LibreOffice、PDFium、FFmpeg/VLC 等重型三方引擎（避免把安装包撑大几十至数百 MB 并拖慢跨平台构建）。
   - **能用 Go 标准库 + Flutter 引擎自带能力解决的，绝不引外部重包**：纯文本、代码、JSON、CSV、HTML、链接、颜色、位图、文件夹、ZIP/TAR 压缩包、以及现代 Office（`.docx/.xlsx/.pptx`）和苹果三件套（`.pages/.numbers/.key`）的轻量内容/封面提取，全部靠标准库与内置能力实现，**包体增量几乎为 0（< 50 KB）**，且一次写在 Go 核心里，**macOS / Windows / Linux / Android / 网页端全部共享**。
   - **复杂排版与重型媒体交给系统原生能力（同样 0 KB 包体增量）**：macOS 叠加原生 `QLPreviewPanel`（Quick Look），Windows / Linux / Android 一键调系统默认应用打开（Android 可额外调用系统 SDK 自带的 `PdfRenderer` / `ImageDecoder` / `MediaMetadataRetriever`）。
5. **跨端共享渲染内核，分端定制交互壳**：
   - 把内容舞台、元信息卡片、棋盘格画布、状态占位封装在 `ui/lib/widgets/record_viewer/` 中，桌面分栏、桌面弹窗、快捷窗口侧栏、Android 详情页共用同一套数据加载与内容渲染逻辑。
   - 视觉完整接入现有 `context.palette`、`context.shape`（含像素主题的硬边与字体）以及 `AppLocalizations`（18 种语言）。

---

## 4. 全类型内容预览规格

### 4.1 统一信息架构（三段式）

无论桌面右栏、桌面弹窗还是 Android 详情页，单条记录的查看视图都由以下三部分组成：

1. **顶部上下文条（Header）**
   - 内容类型徽章（文字 / 链接 / 富文本 / 图片 / 多图 / 文件 / 文件夹）
   - 来源与精确时间（如 `来自 iPad · 今天 09:38` 或 `本机 · 2026-12-07 09:38`）
   - 收藏状态与别名（已收藏显示星标；起了别名时主标题显示别名、副标题保留原内容摘要）
2. **主内容舞台（Preview Stage）**：按内容类型自适应（见 4.2）
3. **元信息卡片区（Metadata Grid）+ 底部动作栏（Action Bar）**
   - 元信息按 2~3 列紧凑卡片排布，仅展示有值的项：内容类型、大小与格式（如 `PNG · 286 KB`）、分辨率（`1600 × 1000`）、字符数与行数、来源设备、本机原路径（仅本机复制的文件）、保留期（`已收藏 · 永久保留` 或 `剩余 XX 小时`）。
   - 底部动作栏按平台与状态动态显示主操作与次操作（见第 5 节）。

### 4.2 各内容类型渲染规则

| 内容类型 | 判定条件 | 主内容舞台行为 | 专属操作 / 增强 |
| --- | --- | --- | --- |
| **纯文本** | `TEXT` 且 `!is_link` | `SelectableText` 可滚动、支持局部划词复制；支持搜索词高亮；首屏拉取最多 64K 字符，超长文本底部提供「加载剩余内容（共 N 字）」分页加载，避免百万字文本卡死 UI。 | 工具条提供「自动换行」开关与「等宽字体」开关；元信息显示字数、行数、大小。 |
| **链接** | `is_link == true` | 顶部展示结构化 URL 卡片（高亮 Host、清晰列出 Path 与拆分后的 Query 键值对），下方仍保留完整可选中原始链接文本。 | 一键「在浏览器打开」（桌面 `openUrl` / Android `Host.openUrl`）、「复制链接」。 |
| **颜色值（二期）** | 纯文本去空白后匹配单一 `#RGB` / `#RGBA` / `#RRGGBB` / `#RRGGBBAA` / `rgb()` / `rgba()` / `hsl()` | 顶部渲染大色块（带透明通道时叠透明棋盘格对比），下方列出 HEX / RGB / HSL 三种格式并各带一键复制按钮。 | 仍保留原始内容块与常规复制。 |
| **JSON / 代码（二期）** | 纯文本以 `{` / `[` 开头且可被 `jsonDecode` 解析，或命中常见多行代码特征 | 默认等宽字体、保留缩进、支持横向滚动；合法 JSON 提供 `[原始 | 格式化]` 切换与缩进排版。 | 一键「复制格式化结果」。 |
| **HTML 富文本** | `CLIP_KIND_HTML` | 提供分段切换 `[纯文本 | HTML 源码]`：默认展示清晰可读的纯文本（与当前一致），切到源码时等宽展示并支持划词复制。 | 底部同时支持「复制原格式」与「复制纯文本」。 |
| **剪贴板图片 / 单张图片文件** | `CLIP_KIND_IMAGE` 或 `CLIP_KIND_FILE` 且 `items.length == 1 && image_count == 1` | **透明棋盘格背景**画布 + 高清解码渲染；桌面面板支持点击放大/进入全屏弹窗与滚轮缩放，Android 详情页点击图片进入沉浸式全屏看图页（双指缩放、双击 1x/2.5x 切换）。 | 显示分辨率与格式；桌面提供「快速查看（macOS）/ 系统打开」与「适配窗口 / 1:1」；Android 提供「保存」「分享」「用其他应用打开」。 |
| **多图文件记录** | `CLIP_KIND_FILE` 且 `image_count > 1` | 上方大图舞台 + 左右翻页按钮/手势 + `1 / N` 计数与当前文件名 + 底部缩略图切换条；若混有非图片文件，下方紧接完整文件清单。 | 支持键盘 `←/→`（桌面）或左右滑动 `PageView`（Android）连续翻看。 |
| **普通文件 / 混合多文件 / 文件夹** | `CLIP_KIND_FILE` | 完整文件清单（不截断在 10 条），每项显示类型图标（图片项带小缩略图）、文件名、大小与类型标签。**点击任意单项可进入单文件内联预览**：<br>• 图片 → 直接展示高清图/进全屏看图<br>• 纯文本/代码/日志/JSON/Markdown/配置文件（≤ 1 MB 且非二进制）→ 调 `PreviewFile` 直接内联阅读<br>• 文件夹 → 调 `PreviewFile` 展开目录内文件清单（支持逐层进入与面包屑返回，每层限前 200 项）<br>• 其他格式（PDF/视频/音频/Office/压缩包）→ 展示文件卡片并引导「用系统应用打开 / 快速查看」 | 桌面每项和整条记录支持「打开」「快速查看（macOS）」「在访达/资源管理器显示」；Android 每项和整条支持「打开」「保存」「分享」。 |
| **未下载大文件 (`REMOTE_ONLY`) / 下载中 (`FETCHING`) / 失败 (`FAILED`)** | 按 `ClipStatus` 判断 | 顶部与元信息照常展示文件名、数量、总大小、来源；主舞台居中显示状态说明与「下载并查看」按钮（点击走 `Fetch(preserve_clipboard: true)`）；下载中原地显示真实进度条，变为 `READY` 后自动加载内容舞台。 | 失败态显示具体 `record.error` 与「重试下载」。 |
| **已过期 (`EXPIRED`)** | `CLIP_STATUS_EXPIRED` | 显示元数据、文件名/摘要（如有）与「内容已过期清理」提示，禁用复制/打开/保存，保留删除。 | 不产生错误弹窗。 |

### 4.3 支持格式分层清单与推荐选型（4 端 + 网页端，严格控制包体）

所有格式均以**“不牺牲安装包体积”**为前提，优先在 Go 核心用标准库统一实现（一次开发，macOS / Windows / Linux / Android / 手机网页 5 端同步支持）：

| 档位 | 格式 / 内容 | macOS | Windows | Linux | Android | 网页端 (`web/phone`) | 实现方式与包体成本 | 推荐排期 |
| --- | --- | :---: | :---: | :---: | :---: | :---: | --- | --- |
| **一档：零依赖内置**<br>（包体增量 ≈ 0） | **纯文本 / 日志 / 配置**<br>（`.txt .log .ini .conf .env`） | 内置 | 内置 | 内置 | 内置 | 内置 | Go `PreviewFile` 分段读取 + Flutter/Web 渲染 | **一期必做** |
| | **代码与标记语言**<br>（`.go .dart .py .js .ts .java .kt .swift .rs .c .cpp .css .sql .sh .yaml .toml .xml .proto .md`，`Dockerfile/Makefile`） | 内置 | 内置 | 内置 | 内置 | 内置 | 同上，等宽字体 + 换行/行号；`.json` 用内置库美化/压缩 | **一期必做** |
| | **HTML 富文本 / 链接 URL** | 内置 | 内置 | 内置 | 内置 | 内置 | HTML 提供 `[纯文本 \| 源码]`；URL 纯本地拆解 Host / Path / Query | **一期必做** |
| | **常用位图（含动图）**<br>（`PNG / JPEG / GIF / WebP / BMP`） | 内置 | 内置 | 内置 | 内置 | 内置 | Flutter / 浏览器原生解码 + 透明棋盘格 + 缩放/多图翻页 | **一期必做** |
| | **苹果照片（`HEIC / HEIF`）与 `TIFF`** | 内置 | TIFF 内置 / HEIC 系统扩展* | 系统打开 | 内置* | 经桌面转 PNG | macOS 已有 `ImageIO`；Windows 调系统自带 `WIC`（0 增量，原生解 TIFF，装了系统 HEIF 扩展自动解 HEIC）；Android 9+ 用系统 `ImageDecoder`（0 增量） | **一期必做** |
| | **文件夹** | 内置 | 内置 | 内置 | 内置 | 内置 | Go `os.ReadDir` 零依赖，逐层展开 + 点单文件继续预览 | **一期必做** |
| | **压缩包清单**<br>（`.zip / .tar / .tar.gz / .tgz`） | 内置 | 内置 | 内置 | 内置 | 内置 | Go 标准库 `archive/zip` / `archive/tar` / `compress/gzip` 只读列目录（防 zip bomb） | **一期必做** |
| **二档：零依赖文档提取**<br>（Go 标准库，增量 < 30 KB） | **Word（`.docx`）** | 提取 + Quick Look | 正文提取 + 打开 | 正文提取 + 打开 | 正文提取 + 打开 | 正文提取 + 下载 | Go 标准库 `archive/zip` + `encoding/xml` 读 `word/document.xml` 提取段落文本，**4 端 + 网页直接阅读与划词复制** | **二期强烈推荐** |
| | **Excel（`.xlsx`）与 `CSV / TSV`** | 表格 + Quick Look | 表格 + 打开 | 表格 + 打开 | 表格 + 打开 | 表格 + 下载 | Go 标准库解析 `sharedStrings.xml` + `sheet*.xml`（前 100 行 × 20 列），**4 端 + 网页内置轻量表格预览** | **二期强烈推荐** |
| | **PPT（`.pptx`）** | 提纲 + Quick Look | 提纲/封面 + 打开 | 提纲/封面 + 打开 | 提纲/封面 + 打开 | 提纲/封面 + 下载 | Go 标准库按页提取 `ppt/slides/slide*.xml` 文本 + 读取 `docProps/thumbnail.jpeg` 封面图 | **二期强烈推荐** |
| | **苹果三件套**<br>（`.pages / .numbers / .key`） | **Quick Look 原版** + 封面 | 封面图 + 打开 | 封面图 + 打开 | 封面图 + 打开 | 封面图 + 下载 | Go 标准库 `archive/zip` 提取包内自带 `preview.jpg` / `QuickLook/Preview.jpg`，**Win / Linux / Android / 网页也能看封面图**；macOS 空格 Quick Look 看完整排版 | **二期强烈推荐** |
| | **富文本（`.rtf`） & 颜色值** | 内置 + Quick Look | 内置 | 内置 | 内置 | 内置 | `.rtf` 轻量去控制字提纯文本；颜色值纯本地正则色块 + HEX/RGB/HSL 换算 | **二期推荐** |
| **三档：平台原生能力**<br>（0 KB 三方依赖） | **PDF 文档（`.pdf`）** | **Quick Look 原版** | 系统封面 + 打开 | 系统打开 | 系统 `PdfRenderer` / 打开 | 浏览器原生预览 | macOS 用原生 `QLPreviewPanel`；Windows 用系统 `IShellItemImageFactory`（0 增量）出首页封面 + `ShellExecuteExW` 打开；Android 用系统自带 `PdfRenderer`（0 增量）或 `ACTION_VIEW`；浏览器原生支持 PDF | **一期系统打开，二期补原生预览/封面** |
| | **视频 / 音频**<br>（`.mp4 .mov .mkv .mp3 .wav .m4a .flac`） | **Quick Look 秒播** | 系统封面 + 打开 | 系统打开 | 封面 + 系统打开 | 浏览器原生播放 | 展示媒体信息卡；Windows 用 `IShellItemImageFactory`（0 增量）出视频封面、Android 用 `MediaMetadataRetriever`（0 增量）出封面；网页端直接 `<video>` / `<audio>` 播放 | **一期系统打开，二期补 Quick Look / 封面** |
| | **SVG 矢量图（`.svg`）** | Quick Look / 源码 | 源码 + 打开 | 源码 + 打开 | 源码 + 打开 | 浏览器原生渲染 | 不强制引入额外渲染包（保包体），默认源码查看 + 系统打开；若后续评估确认增量极小（< 300 KB）再按需加纯 Dart 渲染 | **一期源码+打开** |
| **四档：信息卡 + 系统打开**<br>（0 KB 增量） | **老版 Office（`.doc / .xls / .ppt`）、设计稿（`.psd / .ai / .sketch`）、安装包（`.dmg / .exe / .apk / .deb`）、未知二进制** | **Quick Look** / 打开 | 系统打开 | 系统打开 | 系统打开 | 信息卡 + 下载 | 展示文件名、大小、类型、来源、路径与动作按钮；macOS 走 Quick Look 可直接预览老版 Office 与 PSD | **一期系统打开，二期 macOS 补 Quick Look** |

#### 包体红线总结

- **所有四端客户端（macOS / Windows / Linux / Android）**：**不引入任何新的二进制/原生第三方库**，纯 Dart 与 Go 标准库代码编译后的增量控制在 **几十 KB 级别**，安装包大小几乎无感变化。
- **高覆盖率**：靠「Go 标准库统一轻量提取（一次写，5 端全支持）+ 平台原生查看（macOS Quick Look / Android SDK 原生能力 / 全端系统打开）」，即可覆盖日常 95%+ 的文档、图片、代码、压缩包与苹果文件场景。

---

## 5. 各客户端交互与界面

### 5.1 桌面主窗口（macOS / Windows / Linux）

作用于「复制记录」（`HistoryPage`）与「收藏」（`FavoritesPage`）。

#### 响应式布局断点

主窗口最小尺寸为 `mainContentMinSize = Size(740, 480)`（去掉侧边栏约 200px 后内容区最小 ~540px）：

- **宽窗口（页面内容区宽 ≥ 720px）**：默认启用**左右分栏（Master-Detail）**，类似 UniClipboard：
  - 左侧列表占 `44%`（最小 `300px`，最大 `440px`），右侧预览面板占剩余宽度，中间用 `1px` 分隔线隔开（可选支持拖动调整宽度，记住在本地偏好）。
  - 页面顶栏右侧增加一个「切换预览面板」图标按钮（类似 macOS Finder / UniClipboard 右上角面板开关），允许习惯单列的用户手动收起右侧栏；收起后行为与窄窗口一致。
- **窄窗口（页面内容区宽 < 720px）或用户手动收起分栏**：
  - 列表占满全宽；点击任意一行弹出统一的居中的 `RecordViewerDialog`（宽高按窗口 `82%` 计算，复用同一套 `RecordPreviewPane`），替代原仅支持图片的 `ImagePreviewDialog`。

```text
【图 1】桌面宽窗口 — 图片 / 多图预览态（内容区 ≥ 720px）：
┌────────────────────────────┬─────────────────────────────────────────┐
│ ⌕ 搜索...    [全|文|链|图|件]│ [▣ 图片] 来自 iPad · 今天 09:38   ★  ⤢ │
├────────────────────────────┼─────────────────────────────────────────┤
│ ▌ ▣ 截图 14.32.png         │ ┌─────────────────────────────────────┐ │
│     来自 iPad · 286 KB     │ │      ░░▒▒░░ 透明棋盘格画布 ░░▒▒░░    │ │
│   ¶ func main() { ...      │ │             [高清图片]               │ │
│     本机 · 2 分钟前         │ │  [快速查看]                 < 1/3 > │ │
│   ↗ https://github.com/…   │ └─────────────────────────────────────┘ │
│     来自 Pixel · 5 分钟前   │ ┌──────────┬──────────┬───────────────┐ │
│   ▤ 设计稿 等 3 个          │ │ 类型: 图片│ 大小:286KB│ 尺寸:1600×1000│ │
│     本机 · 1 小时前         │ │ 格式: PNG │ 来源: iPad│ 保留: 23 小时 │ │
│                            │ └──────────┴──────────┴───────────────┘ │
│                            ├─────────────────────────────────────────┤
│                            │ [ 放入剪贴板 ⌘↩ ]  [打开]  [在访达显示] 🗑│
└────────────────────────────┴─────────────────────────────────────────┘
```

```text
【图 2】桌面右栏 — 文本 / JSON / 代码预览态：
┌─────────────────────────────────────────┐
│ [¶ 文字 · JSON] 本机 · 今天 10:15   ☆ ⤢ │
├─────────────────────────────────────────┤
│  [原始 | 格式化]     [等宽 ✓] [自动换行] │
│ ┌─────────────────────────────────────┐ │
│ │  1  {                               │ │
│ │  2    "service": "pasteferry",      │ │
│ │  3    "direct": true,               │ │
│ │  4    "peers": ["MacBook", "Pixel"] │ │
│ │  5  }                               │ │
│ │       (支持局部划词复制与滚动)        │ │
│ └─────────────────────────────────────┘ │
│ ┌───────────┬───────────┬─────────────┐ │
│ │ 字数: 128 │ 行数: 5   │ 大小: 132 B │ │
│ │ 来源: 本机│ 类型: JSON│ 保留: 24小时│ │
│ └───────────┴───────────┴─────────────┘ │
├─────────────────────────────────────────┤
│ [ 放入剪贴板 ⌘↩ ]  [复制格式化结果]   🗑 │
└─────────────────────────────────────────┘
```

```text
【图 3】桌面右栏 — 链接 & 颜色值（二期）预览态：
┌─────────────────────────────────────────┐  ┌─────────────────────────────────────────┐
│ [↗ 链接] 来自 Pixel · 5 分钟前      ☆ ⤢ │  │ [¶ 颜色] 本机 · 10 分钟前           ☆ ⤢ │
├─────────────────────────────────────────┤  ├─────────────────────────────────────────┤
│ ┌─────────────────────────────────────┐ │  │ ┌─────────────────────────────────────┐ │
│ │ 🌐 github.com                       │ │  │ │ ███████████████████████████████████ │ │
│ │ 路径  /baiyuze/pasteferry/releases  │ │  │ │ ███████████  #2563EB  █████████████ │ │
│ │ 参数  tag = v2.15.0                 │ │  │ │ ███████████████████████████████████ │ │
│ └─────────────────────────────────────┘ │  │ └─────────────────────────────────────┘ │
│ 原文：                                  │  │ HEX   #2563EB                   [复制] │
│ https://github.com/baiyuze/pasteferry/  │  │ RGB   rgb(37, 99, 235)          [复制] │
│ releases?tag=v2.15.0                    │  │ HSL   hsl(221, 83%, 53%)        [复制] │
├─────────────────────────────────────────┤  ├─────────────────────────────────────────┤
│ [ 在浏览器打开 ]  [ 放入剪贴板 ⌘↩ ]   🗑 │  │ [ 放入剪贴板 ⌘↩ ]                     🗑 │
└─────────────────────────────────────────┘  └─────────────────────────────────────────┘
```

```text
【图 4】桌面右栏 — 多文件清单 & 点开单个文件 / 展开文件夹：
┌─────────────────────────────────────────┐  ┌─────────────────────────────────────────┐
│ [▤ 文件 · 3 项] 本机 · 1 小时前     ☆ ⤢ │  │ ← 返回清单  design-v2 / README.md       │
├─────────────────────────────────────────┤  ├─────────────────────────────────────────┤
│ ┌─────────────────────────────────────┐ │  │ ┌─────────────────────────────────────┐ │
│ │ ▣ cover.png              286 KB   › │ │  │ │ # PasteFerry Design v2              │ │
│ │ ▤ design-v2/             文件夹   › │ │  │ │                                     │ │
│ │ ▤ contract.pdf           1.8 MB   › │ │  │ │ 本目录包含新版预览切图与标注说明……   │ │
│ └─────────────────────────────────────┘ │  │ │ ...                                 │ │
│  (点击图片看图，点文件夹展开，点文本读)   │  │ └─────────────────────────────────────┘ │
│ ┌────────────────────┬────────────────┐ │  │ 大小: 4.2 KB · UTF-8 · 前 64 KB         │
│ │ 总大小: 2.1 MB     │ 数量: 3 项     │ │  │                                         │
│ │ 原路径: ~/Downloads│ 保留: 23 小时  │ │  │                                         │
│ └────────────────────┴────────────────┘ │  │                                         │
├─────────────────────────────────────────┤  ├─────────────────────────────────────────┤
│ [ 放入剪贴板 ⌘↩ ] [打开] [在访达显示] 🗑 │  │ [复制文件内容] [快速查看] [在访达显示]  │
└─────────────────────────────────────────┘  └─────────────────────────────────────────┘
```

```text
【图 5】桌面右栏 — 未下载大文件（REMOTE_ONLY）与下载中（FETCHING）：
┌─────────────────────────────────────────┐  ┌─────────────────────────────────────────┐
│ [⇣ 文件 · 未下载] 来自 Win台式机    ☆   │  │ [⇣ 文件 · 下载中] 来自 Win台式机    ☆   │
├─────────────────────────────────────────┤  ├─────────────────────────────────────────┤
│       ┌─────────────────────────┐       │  │       ┌─────────────────────────┐       │
│       │  demo-recording.mp4     │       │  │       │  demo-recording.mp4     │       │
│       │       184.6 MB          │       │  │       │       184.6 MB          │       │
│       │                         │       │  │       │   ██████████░░░░  62%   │       │
│       │   超过自动同步上限，     │       │  │       │   正在下载，不影响当前   │       │
│       │   仅同步了记录信息       │       │  │       │   剪贴板 · 18.4 MB/s    │       │
│       │                         │       │  │       │                         │       │
│       │    [  下载并查看  ]     │       │  │       │       (完成后自动展示)   │       │
│       └─────────────────────────┘       │  │       └─────────────────────────┘       │
├─────────────────────────────────────────┤  ├─────────────────────────────────────────┤
│ 下载并查看不会覆盖当前剪贴板            │  │ 下载并查看不会覆盖当前剪贴板            │
└─────────────────────────────────────────┘  └─────────────────────────────────────────┘
```

```text
【图 6】桌面窄窗口（< 720px）或收起右栏 — 点击行弹出居中查看窗（RecordViewerDialog）：
┌────────────────────────────────────────────────────────┐
│ 复制记录                                   [◫ 展开分栏] │
│  ┌──────────────────────────────────────────────────┐  │
│  │ [▤ 文件] contract.pdf · 来自 MacBook         [✕] │  │
│  ├──────────────────────────────────────────────────┤  │
│  │                                                  │  │
│  │          复用同一套 RecordPreviewPane             │  │
│  │       （宽占窗口 82%，高占窗口 82%，居中）         │  │
│  │                                                  │  │
│  ├──────────────────────────────────────────────────┤  │
│  │ [ 放入剪贴板 ⌘↩ ]  [快速查看]  [在访达显示]  [关闭]│  │
│  └──────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────┘
```

#### 列表与快捷键交互

- **列表行升级**：
  - 剪贴板图片与单张图片文件在就绪状态下，行首图标替换为 `32×32` 圆角缩略图（复用缩略图缓存，滚动不重复解码）。
  - 选中态：分栏模式下高亮当前查看的行（遵循各主题风格，像素主题用左侧竖条）。列表刷新/新增记录时尽量保持当前选中的 `clipId` 不跳变；若当前选中项被删除，自动切到相邻下一条。
- **鼠标操作**：
  - **单击一行**：分栏模式切换右侧预览；单列/窄窗模式打开 `RecordViewerDialog`。
  - **双击一行**：直接放入剪贴板并弹 toast。
  - **悬停 `RecordHover`**：分栏已打开时，为了避免浮层遮挡视线且右侧已能看到详情，默认**关闭**悬停浮层；单列/窄窗模式时保留悬停浮层。
- **键盘操作**（焦点不在搜索框时，或通过修饰键）：
  - `↑` / `↓`：在列表里上下移动选中项，右侧实时刷新预览。
  - `Space`：对当前选中项打开全屏查看窗（图片/文件支持 macOS 原生 Quick Look 切换）。
  - `⌘↩` / `Ctrl+↩`（或 `⌘C` / `Ctrl+C`，未划选局部文字时）：将整条记录放入剪贴板。
  - `⇧↩`：纯文本放入剪贴板（HTML/文字记录）。
  - `⌘D` / `Ctrl+D`：收藏 / 取消收藏。
  - `⌘⌫` / `Delete`：删除（仅复制记录页）。
  - `Esc`：关闭全屏查看弹窗（若打开）。

#### 桌面底部动作栏清单

- 主按钮：**放入剪贴板**（HTML 记录旁提供纯文本次按钮；已划选文本时，右键/系统快捷键正常复制选区）。
- 媒体/文件扩展按钮：
  - 图片：全屏放大 / 快速查看（macOS）、另存为、用系统打开
  - 文件/文件夹：打开、快速查看（macOS）、在访达 / 资源管理器 / 文件管理器中显示（复用 `revealFile`）
  - 链接：在浏览器打开（复用 `openUrl`）
- 通用辅助：收藏/取消收藏、重命名（收藏页）、删除（记录页）。

---

### 5.2 Android 客户端

作用于「复制记录」（`RecordsTab`）与「隔空传送」（`TransfersTab`）。

#### 5.2.1 记录详情页（`RecordDetailPage`）

将当前受限的底部抽屉 `_RecordSheet` 替换为标准推送页面 `Navigator.push` → `RecordDetailPage`（原因：长文本划词选择、多文件滚动、子目录展开、全屏看图返回在独立页面下比嵌套 `SingleChildScrollView` 的 `BottomSheet` 稳定得多，手势也不冲突）：

```text
【图 7】Android 详情页 — 图片 / 多图态：      【图 8】Android 全屏沉浸看图（点击图片进入）：
┌─────────────────────────────────────┐      ┌─────────────────────────────────────┐
│ ←  图片                      ★  🗑 │      │ ←  截图 14.32.png    1 / 3   [▦底纹]│
├─────────────────────────────────────┤      │                                     │
│ 来自 MacBook Pro · 今天 09:38        │      │                                     │
│                                     │      │         ┌─────────────────┐         │
│ ┌─────────────────────────────────┐ │      │         │                 │         │
│ │   ░░▒▒ 高清图（点击全屏）░░▒▒    │ │      │         │   全屏高清原图   │         │
│ │                         1 / 3   │ │      │         │  双指缩放 1~6x   │         │
│ └─────────────────────────────────┘ │      │         │  双击放大 / 还原 │         │
│  [▣1] [▣2] [▣3]  ← 多图缩略图条      │      │         │  左右滑切换多图  │         │
│                                     │      │         └─────────────────┘         │
│ ┌───────────────┬─────────────────┐ │      │                                     │
│ │ 大小: 286 KB  │ 尺寸: 1600×1000 │ │      │         (单击屏幕隐藏上下栏)         │
│ │ 格式: PNG     │ 保留: 23 小时    │ │      │                                     │
│ └───────────────┴─────────────────┘ │      ├─────────────────────────────────────┤
├─────────────────────────────────────┤      │ [复制]  [保存]  [分享]  [用其他打开] │
│ [           复制            ]       │      └─────────────────────────────────────┘
│ [   打开   ] [ 保存 ] [ 分享 ]      │
└─────────────────────────────────────┘
```

```text
【图 9】Android 详情页 — 长文本 / 链接态：     【图 10】Android 详情页 — 文件与压缩包清单：
┌─────────────────────────────────────┐      ┌─────────────────────────────────────┐
│ ←  文字                      ★  🗑 │      │ ←  文件（3 项）               ★  🗑 │
├─────────────────────────────────────┤      ├─────────────────────────────────────┤
│ 来自 MacBook Pro · 今天 10:15        │      │ 来自 MacBook Pro · 1 小时前          │
│ [纯文本 | 源码]    [等宽] [自动换行] │      │ 面包屑：全部 > release-v2.15.zip      │
│ ┌─────────────────────────────────┐ │      │ ┌─────────────────────────────────┐ │
│ │ 这是完整的长文本内容，支持手指   │ │      │ │ ▣ banner.png        286 KB   › │ │
│ │ 长按自由划词选择片段复制，不再   │ │      │ │ ¶ notes.md          4.2 KB   › │ │
│ │ 像之前一样在 4000 字截断……       │ │      │ │ ▤ manual.pdf        3.1 MB   › │ │
│ │                                 │ │      │ │   (点图全屏 / 点文阅读 / 点PDF打开)│
│ │    [ 加载剩余内容（共 2.4万字）] │ │      │ └─────────────────────────────────┘ │
│ └─────────────────────────────────┘ │      │ ┌───────────────┬─────────────────┐ │
│ ┌───────────────┬─────────────────┐ │      │ │ 总大小: 3.4 MB│ 数量: 3 项      │ │
│ │ 字数: 24,108  │ 行数: 412       │ │      │ │ 来源: MacBook │ 保留: 23 小时   │ │
│ └───────────────┴─────────────────┘ │      │ └───────────────┴─────────────────┘ │
├─────────────────────────────────────┤      ├─────────────────────────────────────┤
│ [           复制            ]       │      │ [           复制            ]       │
│ (链接记录多一行：[ 在浏览器打开 ])   │      │ [   保存   ]       [   分享   ]     │
└─────────────────────────────────────┘      └─────────────────────────────────────┘
```

#### 5.2.2 沉浸式全屏看图器（`FullScreenImageViewer`）

- 从 `RecordDetailPage` 的图片舞台、或文件清单里点击任意图片文件进入。
- 特性：
  - 深色背景（可切换透明棋盘格，方便看白字透明 PNG）。
  - `PageView.builder` 支持多图记录左右滑动切换，顶部显示文件名与 `1 / N`。
  - 每页内嵌 `InteractiveViewer`（`minScale: 1.0`, `maxScale: 6.0`），支持**双击在 1x / 2.5x 间平滑缩放**；缩放态放大时自动禁用 `PageView` 横滑，避免手势打架；单击切换顶/底栏显隐。
  - 底部提供：复制（图片）、保存到相册、系统分享、用其他应用打开。

#### 5.2.3 文件项点击与系统打开

- 在 `RecordDetailPage` 的文件列表点击某一行：
  - 若为可预览图片 → 直接进 `FullScreenImageViewer` 并定位到对应索引；
  - 若为纯文本/代码/日志类文件（≤ 1 MB）→ 进入 `TextFilePreviewPage`（调 `PreviewFile` 展示内容，支持划词复制与右上角「用其他应用打开」）；
  - 若为文件夹 → 进入同页或子路由展开目录内容（面包屑导航）；
  - 其他格式（PDF、视频、音频、Office、压缩包等）→ 直接调用 `Host.openFile(localPath)` 拉起 Android 系统打开方式选择器。

#### 5.2.4 隔空传送（`TransfersTab`）查看支持（二期）

- 已完成（`status == 'done'`）且本地路径仍存在的收/发传输卡片支持点击进入「传输文件查看页」（复用同一套文件列表、全屏看图、文本文件内联阅读和 `Host.openFile` 能力），同时保留保存/分享操作。
- 桌面端「隔空传送」列表（`send_page.dart`）同理：已完成传输支持点开查看文件列表与单文件预览/快速查看。

---

### 5.3 桌面快捷粘贴窗口（Quick Picker，三期）

保持快捷窗口“呼出即选、0.1 秒响应”的原则，默认仍为 `560×460` 单列，**按需展开预览**：

- **触发方式**：
  - 搜索框为空时按 `Space`，或任意时刻按 `⌘Y`（macOS）/ `Alt+P`（Windows / Linux），或点击底栏新增的「预览」切换图标。
- **展开效果**：
  - 经现有 `pasteferry/picker` 原生通道调用 `setPreviewExpanded(bool)`，原生窗口平滑向右扩宽 `360px`（`560×460` → `920×460`，靠屏幕右边缘时向左偏移确保不超出显示器边界）。
  - 右侧渲染精简版 `RecordPreviewPane`（去掉会抢走搜索框焦点的交互，专注只读预览：完整文字、高清图片+棋盘格、完整文件列表、元信息摘要）。
  - 键盘 `↑/↓` 移动选中行时，右侧以 `60ms` 防抖实时刷新；焦点始终留在搜索框，随时可直接打字过滤或回车粘贴。
  - 再次按快捷键收起，状态持久化在本地 UI 偏好里。
- **不改原生外壳时的降级策略**：若某个平台外壳尚未实现 `setPreviewExpanded`（如旧版 Picker 进程），在现有 `560×460` 窗口内以覆盖层展示只读预览，按 `Esc` / `Space` 返回列表。

```text
【图 11】桌面快捷粘贴窗口 — 展开侧边预览态（560×460 → 920×460）：
╭──────────────────────────────────────┬─────────────────────────────╮
│ ⌕ 搜索                               │ [▣ 图片] Windows · 5 分钟前  │
│   [全部] 文字 链接 图片 文件 收藏      ├─────────────────────────────┤
├──────────────────────────────────────┤ ┌─────────────────────────┐ │
│  ⌥1 ¶ 会议改到周四下午 3 点 · 刚刚    │ │   ░░▒▒ 透明棋盘格 ▒▒░░  │ │
│  ⌥2 ↗ https://github.com/… · 2分前   │ │        [高清预览]        │ │
│▌ ⌥3 ▣ 截图 14.32.png ★ · 5分前       │ └─────────────────────────┘ │
│  ⌥4 ▤ 合同扫描件.pdf 等 3 个 · 1小时  │ 截图 14.32.png              │
│  ⌥5 ¶ docker compose up -d · 1小时   │ 1920 × 1080 · PNG · 412 KB  │
│  ⌥6 ⇣ PasteFerry.dmg · 812 MB · 昨天 │ 收藏于 12-06 · 永久保留      │
├──────────────────────────────────────┴─────────────────────────────┤
│ ↩ 粘贴  ⇧↩ 纯文本  ⌘↩ 只复制  ⌘D 收藏  ⌘Y 收起预览  esc 关闭       │
╰────────────────────────────────────────────────────────────────────╯
```

---

### 5.4 手机网页传输（`web/phone`）

由于文本分段、目录/压缩包清单、Office（`.docx/.xlsx/.pptx`）与苹果三件套（`.pages/.numbers/.key`）轻量提取全部下沉在 Go 核心（`client-core`），手机网页端**不需要引入任何前端重型解析库**，只需在 `client-core/internal/webshare/` 暴露对应轻量 RPC 即可与 4 端原生客户端共享同一套预览能力：

- **图片与多图**：`webshare` 的缩略图/原图接口支持 `index` 参数，网页端图片弹窗增加棋盘格背景与多图左右切换。
- **长文本与代码**：支持分页加载完整文本（突破 4000 字截断），链接一键打开。
- **文件、压缩包与文档**：直接复用 Go 核心返回的目录清单、`TablePreview`（Excel/CSV 表格）、`DocumentPreview`（Word/PPT 提纲与苹果三件套封面图）；PDF 与音视频还可直接利用手机浏览器原生能力预览/播放，前端打包体积几乎零增长。

---

## 6. 后端与协议设计

所有改动均在 `proto/pasteferry/v1/daemon.proto` 和 `client-core/` 内完成，**完全不改动 `wire.proto`**，与旧版客户端/旧版 daemon 向后兼容（新增字段均为 optional/proto3 默认值，旧版 UI 忽略新字段，新版 UI 对 `UNIMPLEMENTED` 优雅降级）。

### 6.1 `daemon.proto` 增量设计

#### 1) 扩展 `GetClipDetail`

```protobuf
message GetClipDetailRequest {
  string clip_id = 1;
  // 文本分页读取（按 rune 计数）：0 表示使用默认上限（兼容旧版 4000）。
  // 查看器首次传 text_limit = 65536，超长文本点「加载更多」时传 text_offset。
  int32 text_offset = 2;
  int32 text_limit = 3;
  // 为 true 且记录为 CLIP_KIND_HTML 时，一并返回 html 原文（同样受 text_limit 保护）
  bool include_html = 4;
}

message ImageMeta {
  int32 width = 1;
  int32 height = 2;
  string format = 3; // "png" / "jpeg" / "gif" / "webp" / "bmp" / "heic" / "tiff"
}

enum FilePreviewKind {
  FILE_PREVIEW_KIND_UNSPECIFIED = 0;
  FILE_PREVIEW_KIND_NONE = 1;     // 只能调用系统应用打开
  FILE_PREVIEW_KIND_IMAGE = 2;    // 可内联图片预览
  FILE_PREVIEW_KIND_TEXT = 3;     // 可内联文本阅读（按扩展名与大小判定）
  FILE_PREVIEW_KIND_DIR = 4;      // 文件夹，可展开目录清单
  FILE_PREVIEW_KIND_ARCHIVE = 5;  // 压缩包（.zip/.tar/.tar.gz/.tgz），只读展开内部文件清单
  FILE_PREVIEW_KIND_DOCUMENT = 6; // Word (.docx) / PPT (.pptx) / RTF / 苹果三件套 (.pages/.numbers/.key) 轻量预览
  FILE_PREVIEW_KIND_TABLE = 7;    // Excel (.xlsx) / CSV / TSV 轻量表格预览
}

message LocalFileEntry {
  string name = 1;
  string relative_path = 2;        // 相对记录根目录的路径，供 PreviewFile 使用
  string local_path = 3;           // 本机真实绝对路径（未就绪或不存在时为空）
  int64 size = 4;
  bool is_dir = 5;
  FilePreviewKind preview_kind = 6;
  int32 image_index = 7;           // preview_kind=IMAGE 时对应 GetImagePreview 的 index，否则 -1
  string mime_type = 8;
}

message ClipDetail {
  string text = 1;                 // 保持兼容：当前分段的纯文本，保留换行
  int32 text_length = 2;           // 全文总字符数（runes）
  repeated string source_paths = 3;
  repeated string local_paths = 4;

  // 新增字段（全部向后兼容）
  string html = 5;                 // include_html=true 且为 HTML 记录时的 HTML 片段
  int32 html_length = 6;           // HTML 总字符数
  bool text_truncated = 7;         // 本次返回之后是否还有剩余文本
  int32 line_count = 8;            // 纯文本总行数
  ImageMeta image_meta = 9;        // 单图/剪贴板图片的分辨率与格式
  repeated LocalFileEntry files = 10; // 文件记录的完整本地条目映射
}
```

#### 2) 新增 `PreviewFile` RPC（单文件内联预览 & 文件夹展开）

同时支持剪贴板记录（`clip_id`）和隔空传送记录（`transfer_id`，二期）：

```protobuf
service DaemonService {
  // 读取记录或传输中某一个本地文件的预览内容（文本片段、转换后的图片路径或目录子项）。
  // 所有路径由 daemon 校验必须在对应记录的本地路径集合内，拒绝越权访问。
  rpc PreviewFile(PreviewFileRequest) returns (PreviewFileResponse);
}

message PreviewFileRequest {
  oneof owner {
    string clip_id = 1;
    string transfer_id = 2;
  }
  // 相对路径（来自 LocalFileEntry.relative_path）；传 "" 表示列出记录顶层条目
  string relative_path = 3;
  // 文本读取的字节偏移与上限（默认 65536，硬上限 262144）
  int64 offset = 4;
  int32 limit = 5;
}

message TextPreview {
  string content = 1;
  int64 total_bytes = 2;
  int64 next_offset = 3;
  bool truncated = 4;
  bool is_binary = 5;              // 前 8KB 嗅探含 NUL 或高比例不可打印字节时置 true
  string encoding = 6;             // "utf-8" 等
}

message ImageFilePreview {
  string path = 1;                 // 经 imagepreview.Prepare 处理后的可直接解码路径
  ImageMeta meta = 2;
}

message DirPreview {
  repeated LocalFileEntry entries = 1;
  int32 total_count = 2;
  bool truncated = 3;              // 目录项超过上限（默认 200）时为 true
}

message TableRow {
  repeated string cells = 1;
}

message TableSheet {
  string name = 1;
  repeated TableRow rows = 2;      // 默认最多前 100 行 × 20 列
  int32 total_rows = 3;
  int32 total_cols = 4;
  bool truncated = 5;
}

message TablePreview {
  repeated TableSheet sheets = 1;  // .xlsx 支持多工作表切换；.csv/.tsv 为单表
}

message DocumentSection {
  string heading = 1;              // PPT 为 "Slide 1" 等，Word 可为空
  string text = 2;
}

message DocumentPreview {
  string format = 1;               // "docx" / "pptx" / "rtf" / "pages" / "numbers" / "key"
  string title = 2;                // 文档标题（若有）
  string cover_image_path = 3;     // 提取到临时预览目录的封面图路径（如 .pages/.key/.pptx 自带缩略图）
  repeated DocumentSection sections = 4;
  bool truncated = 5;
}

message PreviewFileResponse {
  string name = 1;
  string local_path = 2;
  int64 size = 3;
  string mime_type = 4;
  oneof content {
    TextPreview text = 10;
    ImageFilePreview image = 11;
    DirPreview dir = 12;
    TablePreview table = 13;       // 二期：.xlsx / .csv / .tsv
    DocumentPreview document = 14; // 二期：.docx / .pptx / .rtf / .pages / .numbers / .key
  }
}
```

### 6.2 `client-core` 关键实现要点

1. **图片头读取（`ImageMeta`）**：
   - 使用 Go 标准库 `image.DecodeConfig`（注册 `png`/`jpeg`/`gif`，按需补充 `webp`/`bmp` 头解析）只读文件头几十字节，不整图解码，单次耗时 < 0.2ms。
   - HEIC/TIFF（macOS 经 `imagepreview.Prepare` 转 PNG 后）可从转换后的缓存图或原始元信息取宽高，`format` 保留原始扩展名以便用户知道原图是 HEIC。
2. **Android HEIF/HEIC 图片支持**（`client-core/internal/imagepreview/`）：
   - 目前 `convert_other.go` 对非 macOS 平台一律把 `.heic`/`.heif` 判为不可预览。
   - Android 9+（PasteFerry 的最低支持版本就是 Android 9）的 Flutter/Skia/BitmapFactory 体系对 HEIF 支持较好，但需真机验证 `Image.file` 直接解码 `.heic`；若真机有兼容性差异，可在 Android 侧通过 `imagepreview` 钩子或 Kotlin 通道用 `ImageDecoder` 转一份临时 PNG。一期先实测确认再决定是否加 `convert_android.go`。
3. **文本文件安全判定**：
   - 白名单扩展名（`.txt`, `.md`, `.json`, `.yaml`, `.yml`, `.toml`, `.xml`, `.csv`, `.log`, `.ini`, `.conf`, `.env`, `.sh`, `.bat`, `.ps1`, `.go`, `.dart`, `.py`, `.js`, `.ts`, `.tsx`, `.jsx`, `.java`, `.kt`, `.swift`, `.rs`, `.c`, `.cpp`, `.h`, `.css`, `.html`, `.sql`, `.proto`, `.dockerfile` 等）+ 无扩展名常见文件（`Makefile`, `README`, `LICENSE`, `Dockerfile`）。
   - 同时限制内联文本嗅探上限（如单文件 ≤ 2 MB 标为 `FILE_PREVIEW_KIND_TEXT`，读取按 `64 KB` 分段；超大日志文件也只读前 64 KB 并允许翻页，绝不 OOM）。
   - 读取前 8 KB 用 `utf8.Valid` + NUL 字节检测，若实际是二进制文件则设 `is_binary = true`，前端引导系统打开，不乱码。
4. **路径安全边界（防路径穿越）**：
   - `PreviewFile` 必须先取出 `clip_id` / `transfer_id` 允许的本地根路径列表 `roots`；
   - 解析目标路径后调用 `filepath.EvalSymlinks`（或校验 `filepath.Clean` 与 `filepath.Rel(root, target)` 不以 `..` 开头），彻底阻止 `../` 或恶意符号链接读取记录外的文件。
5. **零依赖 Office & 苹果格式解析器（`client-core/internal/docpreview/`，二期）**：
   - 纯 Go 标准库（`archive/zip`、`encoding/xml`、`encoding/csv`），**零第三方依赖**。
   - **Zip Bomb 防护**：打开任何 `.zip / .docx / .xlsx / .pptx / .pages / .numbers / .key` 时，限制单次读取条目数 ≤ 500、单 XML 解压读入使用 `io.LimitReader` ≤ 4 MB、总解压读取 ≤ 8 MB，封面图提取同样限 ≤ 4 MB 且写入 `os.TempDir()/PasteFerry-preview`（按内容哈希缓存）。
   - 解析失败或遇加密文档时，不报错崩溃，优雅降级返回 `FILE_PREVIEW_KIND_NONE` 提示用户点击「系统打开」。

---

## 7. 原生平台能力补齐（全部 0 第三方库、0 包体膨胀）

| 平台 | 所需能力 | 实现位置与方案 |
| --- | --- | --- |
| **macOS** | 用系统打开文件 & Quick Look | • 一期：`ui/lib/platform.dart` 新增 `openFile(path)`（`open <path>`），复用已有 `revealFile`（`open -R`）。<br>• 二期：在 `ui/macos/Runner/MainFlutterWindow.swift` 已有 `com.pasteferry.app/lifecycle` 通道新增 `quickLook(paths, index)`，调用系统原生 `QLPreviewPanel`（支持空格秒开 PDF / 视频 / Office / Pages / Keynote / Numbers / PSD 等）。 |
| **Windows（10 / 11，安装版 & 便携版通用）** | 安全打开文件、原生缩略图与 WIC 解码 | • **一期（打开文件不用 `explorer.exe`）**：`explorer.exe <path>` 在带逗号/空格/长路径或未关联扩展名时容易行为异常。改为在 `ui/windows/runner/flutter_window.cpp` 的 `com.pasteferry.app/lifecycle` 通道新增 `openFile(path)`，调用 Win32 原生 **`ShellExecuteExW(..., L"open", ...)`**；若返回 `SE_ERR_NOASSOC`（无默认关联程序），自动回退 `L"openas"` 弹出系统「选择打开方式」对话框。继续复用 `revealFile`（`explorer.exe /select,`）。<br>• **二期（零增量系统封面图）**：利用 Windows 系统自带的 **`IShellItemImageFactory::GetImage`**（`shell32.dll`），可 0 包体增量为 PDF、MP4/MOV 视频、Word/Excel/PPT 生成高清封面缩略图，避免 Windows 上非图片文件只剩单调图标。<br>• **二期（TIFF / HEIC 系统解码）**：`client-core/internal/imagepreview/convert_windows.go` 调 Windows 原生 `WIC`（`windowscodecs.dll`）转 PNG——自带支持 TIFF，用户机器装了系统 HEIF 扩展时自动支持 HEIC，没装时静默退回系统打开。<br>• **便携版兼容**：全部调用 Windows 10+ 内置系统 DLL（`shell32.dll`、`windowscodecs.dll`），不新增任何第三方 DLL 或注册表写入。 |
| **Linux（X11 & Wayland）** | 用系统打开文件 | 一期：`ui/lib/platform.dart` 的 `openFile(path)` 调用 `xdg-open <path>`；复用已有 `revealFile`（打开所在文件夹）。 |
| **Android（9+）** | 用其他 App 打开、原生 HEIC / PDF / 视频封面 | • 一期：`ui/android/app/src/main/kotlin/com/pasteferry/app/MainActivity.kt` 的 `pasteferry/host` 通道新增 `"openFile"`，复用 `MediaSharing(this).uriFor(path)`（`FileProvider`）和 `FileSaver.mimeOf(file)` 发起 `Intent(Intent.ACTION_VIEW)`；无对应 App 时返回 `no_app` 给前端弹友好 toast。同步在 `ui/lib/mobile/host.dart` 封装 `Host.openFile(path)`。<br>• 二期：按需使用 Android SDK 自带的 `ImageDecoder`（HEIC）、`PdfRenderer`（PDF 翻页）和 `MediaMetadataRetriever`（视频封面），零三方包体增量。 |
| **桌面快捷窗口（三期）** | 三端动态扩宽/收起窗口 | 现有 `pasteferry/picker` 通道新增 `setPreviewExpanded(bool expanded)`，分别在 `ui/macos/Picker/main.swift`、`ui/windows/runner/picker_window.cpp`（注意按当前显示器 DPI 与工作区矩形防越界）、`ui/linux/runner/picker_application.cc` 调整窗口宽度。 |

---

## 8. 主题、无障碍与国际化

1. **多主题兼容（含像素主题与自定义背景图）**：
   - 预览面板容器使用 `context.panel(p.surface)` 与 `context.shape.md`，像素主题下自动呈硬边斜切风格。
   - **透明棋盘格底纹**：用纯 Flutter `CustomPainter` 绘制（不加图片资源），浅色主题用极浅灰白交替，深色主题用深灰交替，保证暗色与亮色透明图都能清晰辨认轮廓。
   - 代码/JSON 等宽字体在像素主题下沿用已内置的 `FusionPixelMono`，普通主题用系统等宽族（`ui-monospace` / `SF Mono` / `Cascadia Mono` / `monospace`）。
2. **国际化（18 种语言）**：
   - 新增文案（如“快速查看”“用其他应用打开”“自动换行”“格式化”“加载更多”“暂无可预览内容”“未找到可打开此文件的应用”等）写入 `ui/lib/l10n/app_en.arb` 与 `app_zh.arb` 及全部其余 16 种语言 ARB 文件，运行 `flutter gen-l10n` 生成。
3. **无障碍与 RTL**：
   - 翻页箭头继续使用 `DirectionalIcon`，左右键在 RTL 布局下反转（沿用现有 `ImagePreviewDialog` 逻辑）。
   - 所有图标按钮带 `tooltip` 与 `semanticLabel`。

---

## 9. 性能、缓存与边界情况

1. **内存控制**：
   - 列表缩略图：`cacheWidth: 96`（桌面）/ `160`（Android），LRU 控制缓存条目上限（如最多缓存 120 个路径映射），避免无限增长。
   - 预览舞台大图：桌面 `ResizeImage` 限长边 `2048`，Android 详情页 `1440`，全屏看图页 `2560`，切换条目时自动释放旧图解码引用。
   - 超长文本：每次最多拉 `64K` runes，超过 `256K` 时提示用户可直接复制或保存查看，避免 `SelectableText` 排版掉帧。
2. **竞态与异步安全**：
   - 快速按 `↑/↓` 连续切换条目时，用递增请求序号（generation counter）丢弃过期异步回调，防止慢回来的旧记录覆盖当前预览。
3. **本机源文件变动**：
   - 本机复制的文件在原位置被移动/删除且缓存不在时，`LocalFileEntry.local_path` 为空，界面明确显示「原文件已移动或删除」，不抛未捕获异常。
4. **旧版 Daemon 降级**：
   - 若新版 UI 连到旧版 `pasteferryd`（例如升级切换瞬间），`PreviewFile` 返回 `UNIMPLEMENTED` 时自动回退只展示文件列表与「打开/在访达显示」，不影响核心查看。
5. **Windows 专项边界防护**：
   - **文件句柄独占锁**：Windows 上如果文件正被打开读取，删除记录或 GC 清理会触发 `sharing violation`。Go 核心在 `PreviewFile`、`docpreview`、`ImageMeta` 中必须即读即关（`defer f.Close()`），不跨请求持句柄；预览生成的临时图写入 `Temp/PasteFerry-preview` 缓存目录，不长期锁住原始缓存文件。
   - **路径分隔符与越权**：`relative_path` 在协议层统一用 `/`（`filepath.ToSlash`）；Go 核心在 Windows 还原本地路径前明确拒绝包含 `\`、盘符（`C:`）、UNC（`\\`）或 `..` 的非法输入。
   - **高 DPI 与微软拼音输入法**：分栏断点严格使用 Flutter 逻辑宽度（`LayoutBuilder`），兼容 125% / 150% / 200% Windows 缩放屏；代码等宽字体优先 `'Cascadia Mono'`, `'Consolas'`；输入法组词态（`composing`）禁止触发 `Space` 快速预览，修饰键延续现有 Windows `GetAsyncKeyState` 兜底机制避免 `VK_PROCESSKEY` 吞键。

---

## 10. 顺序实施步骤与测试验证

所有能力纳入**同一期**，按依赖关系严格分 7 步顺序推进：

### 步骤 1：协议与 Go 核心预览后端（`proto/` & `client-core/`）

1. 更新 `proto/pasteferry/v1/daemon.proto` 并重新生成 Go / Dart 代码。
2. 升级 `Engine.ClipDetail`（文本分页、HTML、行数、`ImageMeta`、`LocalFileEntry`）。
3. 实现 `Engine.PreviewFile`（同时支持 `clip_id` 与 `transfer_id`）：纯文本分段读取与二进制嗅探、目录展开、ZIP/TAR 压缩包只读列表、严格路径穿越与符号链接校验。
4. 实现零依赖 `client-core/internal/docpreview/`（纯标准库解析 `.docx / .xlsx / .pptx / .pages / .numbers / .key / .rtf / .csv / .tsv`，含 zip bomb 限制）。
5. 补齐 `client-core/internal/imagepreview/convert_windows.go`（WIC）与全部 Go 单元测试。

### 步骤 2：四端原生平台能力（macOS / Windows / Linux / Android）

1. `ui/lib/platform.dart` 新增 `openFile`、`quickLook`、`platformThumbnail` 桥接。
2. macOS：`MainFlutterWindow.swift` 接入原生 `QLPreviewPanel`（Quick Look）；`ui/macos/Picker/main.swift` 增加 `setPreviewExpanded`。
3. Windows：`flutter_window.cpp` 接入 `ShellExecuteExW`（含 `openas` 回退）与 `IShellItemImageFactory` 封面图；`picker_window.cpp` 增加 `setPreviewExpanded`（高 DPI 边界安全）。
4. Linux：`xdg-open` 打开文件；`picker_application.cc` 增加 `setPreviewExpanded`。
5. Android：`MainActivity.kt` + `host.dart` 接入 `openFile`（复用 `FileProvider`）、原生 PDF 首页/翻页渲染（`PdfRenderer`）与视频封面（`MediaMetadataRetriever`）。

### 步骤 3：跨端共享预览组件与 18 语言文案（`ui/lib/widgets/record_viewer/`）

1. 抽出共享组件：`checkerboard.dart`、`meta_grid.dart`、`smart_text.dart`（颜色色块换算、JSON 美化/压缩、代码等宽与行号、URL 拆解）、`text_preview.dart`、`image_preview.dart`、`table_preview.dart`、`document_preview.dart`、`file_preview.dart`、`record_viewer.dart`。
2. 补齐全部 18 种语言的 ARB 文案并运行 `flutter gen-l10n`。

### 步骤 4：桌面主窗口与隔空传送接入（macOS / Windows / Linux）

1. `HistoryPage` & `FavoritesPage` 接入响应式分栏（宽屏默认右栏 + 右上角一键收起，窄屏自动切 `RecordViewerDialog`）+ 列表缩略图 + 键盘导航。
2. `SendPage` 已完成传输记录接入同一套文件列表与单文件查看器。

### 步骤 5：Android 详情页、全屏看图与隔空传送接入

1. 新增 `ui/lib/mobile/record_detail_page.dart` 与 `fullscreen_image_viewer.dart`，替换旧 `_RecordSheet`，彻底解决图片模糊与无法全屏缩放/多图滑动问题。
2. `TransfersTab` 已完成传输记录接入同一套文件查看流。

### 步骤 6：快捷粘贴窗口 & 手机网页端对齐

1. `PickerView` 接入 `⌘Y` / `Alt+P` / `Space` 按需展开侧边预览面板（含旧外壳内嵌覆盖层降级）。
2. `client-core/internal/webshare/` 透出多图与 `PreviewFile` 轻量接口，`web/phone` 同步多图翻页、棋盘格、长文加载、目录/压缩包与文档/表格预览。

### 步骤 7：全端验证与包体核对

- **自动化**：`go test ./...`、`flutter analyze`、`flutter test`、`web/phone` 生产构建全部通过。
- **包体红线核对**：确认未引入任何重型三方库，各端增量仅在几十 KB 级别。
- **手工验收清单（4 端 + 网页端）**：
  - **macOS / Windows / Linux**：宽屏默认分栏 + 键盘 `↑/↓` 实时切换 + 最小窗（`740×480`）自动弹窗；全格式（短/长文本、URL、颜色、JSON、HTML、透明 PNG、多图/HEIC、代码、目录、ZIP、Word/Excel/PPT、Pages/Numbers/Keynote、PDF/视频、`REMOTE_ONLY`、`EXPIRED`）；浅色/深色/像素主题；Windows 125%/150% 缩放与微软拼音输入法；Quick Picker 展开/收起预览。
  - **Android**：高清详情图 → 全屏双指缩放/双击放大/多图左右滑；长文本划词与分页；文件/压缩包/Office/苹果封面内联预览；PDF/视频原生或系统打开；隔空传送查看。
  - **手机网页传输（`web/phone`）**：多图翻页、长文加载、文件/压缩包/文档轻量预览在手机浏览器上流畅可用。

---

## 11. 已确认的产品决策

1. **桌面主窗口默认布局**：已确认 — 宽屏（内容区 ≥ 720px）默认左右分栏 + 右上角一键收起，窄屏自动切居中查看弹窗。
2. **Android 详情形态**：已确认 — 独立详情页（`Navigator.push`）+ 全屏沉浸看图页。
3. **实施节奏**：已确认 — 不分多期，全部纳入同一期按第 10 节顺序推进。
4. **链接预览策略**：已确认 — 100% 纯本地结构化解析，零额外外网请求，严守隐私边界。

---

## 12. v2 体验重塑：右侧面板直看万物与内存治理（2026-12-07 实测升级）

基于 macOS 真机首轮实测的 12 项反馈，将设计重心从“点快速查看跳出外部面板”全面升级为**“选中即在右侧面板内联直看真实效果，同时严控包体积（增量 < 1 MB）与内存生命周期”**：

1. **消除重渲染抖动与 Excel 日期序列化还原**：
   - 右侧预览面板对单文件 `PreviewFile` 结果按 `(recordId, relativePath, status)` 在 `State` 层记忆化缓存，剥离对全局 `AppScope` 的无差别监听，彻底根除后台状态刷新引发的加载器闪烁与高度跳变。
   - Go `docpreview` 解析 `.xlsx` 的 `xl/styles.xml`（内置与自定义日期时间 `numFmtId`），将 Excel 浮点序列值（如 `46356.458125`）准确格式化为可读日期时间（`2026-11-30 10:59:42`）。
2. **底栏固定删除按钮与全屏红绿灯避让**：
   - 桌面预览底栏改为严格单行 `Row`：左侧操作自适应收拢，**删除按钮 `🗑` 永久固定在底栏最右侧**绝不折行；左侧记录列表选中行与悬停行均固定露出删除入口。
   - macOS 全屏看图顶栏预留 `80px` 左侧红绿灯安全间距与右侧关闭入口，彻底消除透明标题栏重叠。
3. **统一主题内嵌工具栏 + 编辑器级代码高亮（`re_highlight`）**：
   - 全面替换突兀的原生 Material `FilterChip` / `ChoiceChip`，采用贴合 `AppPalette`（含浅色、深色与像素主题）的 `PreviewToolbar` 与 `PreviewPillToggle`，补齐标准间距。
   - 引入纯 Dart 词法高亮库 `re_highlight`（零原生二进制），构建带固定行号栏（复制代码时不混入行号）、语言自动识别、自动换行切换与一键复制的只读代码编辑器视图。
4. **Markdown 与 HTML 双模式（`[预览 | 代码]`，默认预览模式）**：
   - Markdown（`.md` 文件及剪贴板 Markdown 文本）：基于纯 Dart `flutter_markdown_plus` + `markdown` 默认渲染排版视图，代码块联动 `re_highlight` 着色，顶栏一键切源码。
   - HTML（`.html/.htm` 文件及 `CLIP_KIND_HTML`）：默认进入渲染预览模式（macOS 原生 `WKWebView`、Android 原生 `WebView`、Web `<iframe sandbox>` 本地沙箱隔离渲染，Windows/Linux 富文本结构化渲染 + 一键浏览器打开），顶栏一键切高亮源码。
5. **PDF、音视频、PPT/PPTX 与办公文档右侧内联直看**：
   - **PDF（`FILE_PREVIEW_KIND_PDF`）**：macOS `PDFKit`、Windows 系统渲染、Android `PdfRenderer`、Linux `pdftoppm`、Web 原生内嵌，直接在右侧面板内连续翻页、缩放与全屏查看。
   - **视频/音频（`FILE_PREVIEW_KIND_MEDIA`）**：macOS `AVPlayer` + `FlutterTexture`、Android `MediaPlayer` + `SurfaceTexture`、Web `<video>/<audio>` 原生硬件解码内联播放（支持播放/暂停、拖拽进度条、时间码、静音/音量）。
   - **PPT/PPTX 与 Office/iWork**：macOS 通过 `AppKitView` 直接在右侧面板内嵌系统 `QLPreviewView` 原版呈现幻灯片与文档（并提供 `[视觉预览 | 文本大纲]` 切换方便划词复制）；跨端升级 Go `readPPTX` 提取 `ppt/media/*` 幻灯片内嵌配图与标题层级，前端以 **16:9 幻灯片画布 + 页码胶片条** 翻页展示。
6. **四重内存生命周期铁律**：
   - 同一时刻仅存活单一重型预览实例（切换记录或关闭弹窗立即同步销毁视频解码器、WebView 与内嵌原生预览视图）；
   - 主窗口隐藏到托盘/后台（`hideWindow` / `AppLifecycleState.hidden`）立即释放活动播放器、WebView 及活跃解码纹理；
   - PDF 仅保留当前可见页邻近位图并限制面板渲染分辨率上限（`≤ 1600px`）；
   - 临时预览目录（`PasteFerry-preview`）强制执行 `50 MB` LRU 自动淘汰。
