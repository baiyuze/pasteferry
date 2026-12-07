import AVFoundation
import Cocoa
import CryptoKit
import FlutterMacOS
import PDFKit
import Quartz
import WebKit

class MainFlutterWindow: NSWindow, NSWindowDelegate, QLPreviewPanelDataSource, QLPreviewPanelDelegate {
  private var lifecycleChannel: FlutterMethodChannel?
  private var quickLookURLs: [URL] = []
  private var mediaManager: MacMediaManager?
  private weak var previewRegistry: MacInlinePreviewRegistry?

  /// 100% 时的最小尺寸，界面缩放时乘以倍数（Dart 那边按 mainContentMinSize 判断装不装得下）
  private static let baseMinSize = NSSize(width: 760, height: 520)

  func windowShouldClose(_ sender: NSWindow) -> Bool {
    lifecycleChannel?.invokeMethod("closeRequested", arguments: nil)
    return false
  }

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController

    // 标题栏透明、内容铺到窗口顶部：侧边栏一直延伸到红绿灯下面，
    // 与「系统设置」「备忘录」等自带应用的窗口形态一致
    self.titlebarAppearsTransparent = true
    self.titleVisibility = .hidden
    self.styleMask.insert(.fullSizeContentView)

    self.minSize = Self.baseMinSize
    self.setContentSize(NSSize(width: 960, height: 640))
    self.center()
    // 记住用户调整过的窗口大小与位置
    self.setFrameAutosaveName("PasteFerryMainWindow")

    RegisterGeneratedPlugins(registry: flutterViewController)

    // 注册第一方原生内联预览视图与纹理播放器（0 额外动态库，签名链路完全兼容）
    let registrar = flutterViewController.registrar(forPlugin: "PasteFerryInlinePreview")
    let registry = MacInlinePreviewRegistry()
    self.previewRegistry = registry
    self.mediaManager = MacMediaManager(textures: registrar.textures)
    registrar.register(
      MacWebPreviewViewFactory(registry: registry),
      withId: "com.pasteferry.app/web_preview_view"
    )
    registrar.register(
      MacQLPreviewViewFactory(registry: registry),
      withId: "com.pasteferry.app/ql_preview_view"
    )

    let channel = FlutterMethodChannel(name: "com.pasteferry.app/lifecycle",
                                       binaryMessenger: flutterViewController.engine.binaryMessenger)
    lifecycleChannel = channel
    (NSApp.delegate as? AppDelegate)?.lifecycleChannel = channel
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else {
        result(nil)
        return
      }
      let args = call.arguments as? [String: Any]
      switch call.method {
      case "hideWindow":
        self.releaseInlinePreviews()
        self.orderOut(nil)
        result(nil)
      case "releasePreviews":
        self.releaseInlinePreviews()
        result(true)
      case "setUiScale":
        let scale = args?["scale"] as? Double ?? 1
        self.applyUiScale(CGFloat(scale))
        result(nil)
      case "quickLook":
        let paths = args?["paths"] as? [String] ?? []
        let index = args?["index"] as? Int ?? 0
        self.showQuickLook(paths: paths, index: index)
        result(true)
      case "pdfPage":
        let path = args?["path"] as? String ?? ""
        let page = args?["page"] as? Int ?? 0
        let maxSize = args?["maxSize"] as? Int ?? 1440
        MacPdfRenderer.renderPage(path: path, pageIndex: page, maxSize: maxSize) { payload in
          result(payload)
        }
      case "mediaOpen":
        let path = args?["path"] as? String ?? ""
        self.mediaManager?.open(path: path, completion: result)
      case "mediaPlay":
        let id = args?["playerId"] as? Int ?? 0
        self.mediaManager?.play(playerId: id)
        result(true)
      case "mediaPause":
        let id = args?["playerId"] as? Int ?? 0
        self.mediaManager?.pause(playerId: id)
        result(true)
      case "mediaSeek":
        let id = args?["playerId"] as? Int ?? 0
        let posMs = args?["positionMs"] as? Int ?? 0
        self.mediaManager?.seek(playerId: id, positionMs: posMs) {
          result(true)
        }
      case "mediaSetVolume":
        let id = args?["playerId"] as? Int ?? 0
        let vol = Float(args?["volume"] as? Double ?? 1.0)
        self.mediaManager?.setVolume(playerId: id, volume: vol)
        result(true)
      case "mediaStatus":
        let id = args?["playerId"] as? Int ?? 0
        result(self.mediaManager?.status(playerId: id))
      case "mediaDispose":
        let id = args?["playerId"] as? Int ?? 0
        self.mediaManager?.dispose(playerId: id)
        result(true)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    super.awakeFromNib()
    self.delegate = self
  }

  private func releaseInlinePreviews() {
    mediaManager?.disposeAll()
    previewRegistry?.releaseAll()
  }

  /// 界面缩放（设置 →「外观」）：最小尺寸跟着放大，窗口比它小时放大窗口，左上角不动。
  /// 都不超出屏幕；屏幕放不下时 Flutter 那边自己降倍数
  private func applyUiScale(_ scale: CGFloat) {
    let area = (self.screen ?? NSScreen.main)?.visibleFrame ?? .infinite
    let min = NSSize(width: Swift.min((Self.baseMinSize.width * scale).rounded(), area.width),
                     height: Swift.min((Self.baseMinSize.height * scale).rounded(), area.height))
    self.minSize = min
    let size = self.frame.size
    guard size.width < min.width || size.height < min.height else { return }
    var f = NSRect(x: self.frame.minX, y: self.frame.maxY, width: Swift.max(size.width, min.width),
                   height: Swift.max(size.height, min.height))
    f.origin.y -= f.height
    // 放大以后超出屏幕的话往回挪
    if f.maxX > area.maxX { f.origin.x = area.maxX - f.width }
    if f.minY < area.minY { f.origin.y = area.minY }
    f.origin.x = Swift.max(f.origin.x, area.minX)
    if f.maxY > area.maxY { f.origin.y = area.maxY - f.height }
    self.setFrame(f, display: true, animate: true)
  }

  // ── 原生 Quick Look（空格快速查看） ──

  private func showQuickLook(paths: [String], index: Int) {
    let urls = paths
      .filter { !$0.isEmpty && FileManager.default.fileExists(atPath: $0) }
      .map { URL(fileURLWithPath: $0) }
    guard !urls.isEmpty, let panel = QLPreviewPanel.shared() else { return }
    quickLookURLs = urls
    let clamped = max(0, min(index, urls.count - 1))
    if QLPreviewPanel.sharedPreviewPanelExists() && panel.isVisible {
      panel.reloadData()
      panel.currentPreviewItemIndex = clamped
    } else {
      panel.dataSource = self
      panel.delegate = self
      panel.reloadData()
      panel.currentPreviewItemIndex = clamped
      panel.makeKeyAndOrderFront(nil)
    }
  }

  override func acceptsPreviewPanelControl(_ panel: QLPreviewPanel!) -> Bool {
    return !quickLookURLs.isEmpty
  }

  override func beginPreviewPanelControl(_ panel: QLPreviewPanel!) {
    panel.dataSource = self
    panel.delegate = self
  }

  override func endPreviewPanelControl(_ panel: QLPreviewPanel!) {
    panel.dataSource = nil
    panel.delegate = nil
  }

  func numberOfPreviewItems(in panel: QLPreviewPanel!) -> Int {
    return quickLookURLs.count
  }

  func previewPanel(_ panel: QLPreviewPanel!, previewItemAt index: Int) -> (any QLPreviewItem)! {
    return quickLookURLs[index] as NSURL
  }
}

// ─────────────────────────── 原生 PDFKit 多页渲染（0 增量） ───────────────────────────

private enum MacPdfRenderer {
  private static let queue = DispatchQueue(label: "com.pasteferry.pdf", qos: .userInitiated)
  private static let maxCacheBytes: Int64 = 50 * 1024 * 1024
  private static let keepCacheBytes: Int64 = 35 * 1024 * 1024

  static func renderPage(
    path: String,
    pageIndex: Int,
    maxSize: Int,
    completion: @escaping ([String: Any]?) -> Void
  ) {
    guard !path.isEmpty else {
      completion(nil)
      return
    }
    queue.async {
      let result = renderSync(path: path, pageIndex: pageIndex, maxSize: maxSize)
      DispatchQueue.main.async {
        completion(result)
      }
    }
  }

  private static func renderSync(path: String, pageIndex: Int, maxSize: Int) -> [String: Any]? {
    let url = URL(fileURLWithPath: path)
    guard let doc = PDFDocument(url: url), doc.pageCount > 0 else { return nil }
    let count = doc.pageCount
    let idx = max(0, min(pageIndex, count - 1))
    guard let page = doc.page(at: idx) else { return nil }

    let limit = max(256, min(maxSize, 2048))
    let bounds = page.bounds(for: .mediaBox)
    guard bounds.width > 0 && bounds.height > 0 else { return nil }
    let scale = min(CGFloat(limit) / max(bounds.width, bounds.height), 3.0)
    let w = max(1, Int((bounds.width * scale).rounded()))
    let h = max(1, Int((bounds.height * scale).rounded()))

    let fm = FileManager.default
    let attrs = try? fm.attributesOfItem(atPath: path)
    let fileSize = (attrs?[.size] as? NSNumber)?.int64Value ?? 0
    let mtime = (attrs?[.modificationDate] as? Date)?.timeIntervalSince1970 ?? 0

    let dir = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
      .appendingPathComponent("PasteFerry-preview", isDirectory: true)
    try? fm.createDirectory(at: dir, withIntermediateDirectories: true)

    let key = "pdf|\(path)|\(fileSize)|\(Int64(mtime))|\(idx)|\(limit)"
    let digest = SHA256.hash(data: Data(key.utf8)).prefix(10).map { String(format: "%02x", $0) }.joined()
    let outURL = dir.appendingPathComponent("macpdf_\(digest).png")

    if fm.fileExists(atPath: outURL.path) {
      return ["path": outURL.path, "pageCount": count, "page": idx, "width": w, "height": h]
    }

    guard let rep = NSBitmapImageRep(
      bitmapDataPlanes: nil,
      pixelsWide: w,
      pixelsHigh: h,
      bitsPerSample: 8,
      samplesPerPixel: 4,
      hasAlpha: true,
      isPlanar: false,
      colorSpaceName: .deviceRGB,
      bytesPerRow: 0,
      bitsPerPixel: 0
    ), let ctx = NSGraphicsContext(bitmapImageRep: rep) else {
      return nil
    }

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = ctx
    let cg = ctx.cgContext
    cg.setFillColor(NSColor.white.cgColor)
    cg.fill(CGRect(x: 0, y: 0, width: w, height: h))
    cg.scaleBy(x: CGFloat(w) / bounds.width, y: CGFloat(h) / bounds.height)
    cg.translateBy(x: -bounds.origin.x, y: -bounds.origin.y)
    page.draw(with: .mediaBox, to: cg)
    NSGraphicsContext.restoreGraphicsState()

    guard let png = rep.representation(using: .png, properties: [:]) else { return nil }
    let tmpURL = dir.appendingPathComponent("macpdf_\(digest).png.partial")
    do {
      try png.write(to: tmpURL, options: .atomic)
      if fm.fileExists(atPath: outURL.path) {
        try? fm.removeItem(at: outURL)
      }
      try fm.moveItem(at: tmpURL, to: outURL)
      trimCacheIfNeeded(dir: dir)
    } catch {
      try? fm.removeItem(at: tmpURL)
      return nil
    }
    return ["path": outURL.path, "pageCount": count, "page": idx, "width": w, "height": h]
  }

  private static func trimCacheIfNeeded(dir: URL) {
    let fm = FileManager.default
    guard let urls = try? fm.contentsOfDirectory(
      at: dir,
      includingPropertiesForKeys: [.fileSizeKey, .contentModificationDateKey],
      options: .skipsHiddenFiles
    ) else { return }
    var items: [(url: URL, size: Int64, mod: Date)] = []
    var total: Int64 = 0
    for u in urls {
      let vals = try? u.resourceValues(forKeys: [.fileSizeKey, .contentModificationDateKey, .isRegularFileKey])
      guard vals?.isRegularFile == true else { continue }
      let sz = Int64(vals?.fileSize ?? 0)
      total += sz
      items.append((u, sz, vals?.contentModificationDate ?? .distantPast))
    }
    guard total > maxCacheBytes else { return }
    items.sort { $0.mod < $1.mod }
    for it in items {
      if total <= keepCacheBytes { break }
      if (try? fm.removeItem(at: it.url)) != nil {
        total -= it.size
      }
    }
  }
}

// ─────────────────────────── 原生 AVPlayer + FlutterTexture 音视频播放 ───────────────────────────

private final class MacMediaManager {
  private let textures: FlutterTextureRegistry
  private var nextId = 1
  private var activeId = 0
  private var activePlayer: MacMediaPlayer?

  init(textures: FlutterTextureRegistry) {
    self.textures = textures
  }

  func open(path: String, completion: @escaping FlutterResult) {
    // 单实例排他：打开新媒体前立即释放上一个播放器，严控内存
    disposeAll()
    guard !path.isEmpty, FileManager.default.fileExists(atPath: path) else {
      completion(FlutterError(code: "not_found", message: "Media file missing", details: nil))
      return
    }
    let id = nextId
    nextId += 1
    let player = MacMediaPlayer(path: path, textures: textures)
    activeId = id
    activePlayer = player
    player.prepare { [weak self] info in
      guard let self, self.activeId == id, self.activePlayer === player else {
        player.dispose()
        completion(nil)
        return
      }
      if var payload = info {
        payload["playerId"] = id
        completion(payload)
      } else {
        self.disposeAll()
        completion(FlutterError(code: "unsupported", message: "Cannot decode media", details: nil))
      }
    }
  }

  func play(playerId: Int) {
    guard activeId == playerId else { return }
    activePlayer?.play()
  }

  func pause(playerId: Int) {
    guard activeId == playerId else { return }
    activePlayer?.pause()
  }

  func seek(playerId: Int, positionMs: Int, completion: @escaping () -> Void) {
    guard activeId == playerId, let p = activePlayer else {
      completion()
      return
    }
    p.seek(positionMs: positionMs, completion: completion)
  }

  func setVolume(playerId: Int, volume: Float) {
    guard activeId == playerId else { return }
    activePlayer?.setVolume(volume)
  }

  func status(playerId: Int) -> [String: Any]? {
    guard activeId == playerId else { return nil }
    return activePlayer?.status()
  }

  func dispose(playerId: Int) {
    guard activeId == playerId else { return }
    disposeAll()
  }

  func disposeAll() {
    activePlayer?.dispose()
    activePlayer = nil
    activeId = 0
  }
}

private final class MacMediaPlayer: NSObject, FlutterTexture {
  private let url: URL
  private let textures: FlutterTextureRegistry
  private var player: AVPlayer?
  private var videoOutput: AVPlayerItemVideoOutput?
  private var imageGenerator: AVAssetImageGenerator?
  private var textureId: Int64 = -1
  private var frameTimer: Timer?
  private var endObserver: NSObjectProtocol?
  private let bufferLock = NSLock()
  private var latestBuffer: CVPixelBuffer?
  private var durationMs: Int = 0
  private var completed = false
  private var disposed = false

  init(path: String, textures: FlutterTextureRegistry) {
    self.url = URL(fileURLWithPath: path)
    self.textures = textures
    super.init()
  }

  func prepare(completion: @escaping ([String: Any]?) -> Void) {
    let asset = AVURLAsset(url: url)
    Task { [weak self] in
      guard let self else { return }
      do {
        let duration = try await asset.load(.duration)
        let videoTracks = try await asset.loadTracks(withMediaType: .video)
        let audioTracks = try await asset.loadTracks(withMediaType: .audio)
        let hasVideo = !videoTracks.isEmpty
        let hasAudio = !audioTracks.isEmpty
        if !hasVideo && !hasAudio {
          await MainActor.run { completion(nil) }
          return
        }
        var width = 0
        var height = 0
        var quarterTurns = 0
        if let vTrack = videoTracks.first {
          let nat = try await vTrack.load(.naturalSize)
          let tf = try await vTrack.load(.preferredTransform)
          let angle = atan2(tf.b, tf.a) * 180.0 / .pi
          let norm = ((Int(angle.rounded()) % 360) + 360) % 360
          switch norm {
          case 90: quarterTurns = 1
          case 180: quarterTurns = 2
          case 270: quarterTurns = 3
          default: quarterTurns = 0
          }
          width = Int(abs(nat.width).rounded())
          height = Int(abs(nat.height).rounded())
        }
        let durSec = CMTimeGetSeconds(duration)
        let durMs = durSec.isFinite && durSec > 0 ? Int((durSec * 1000.0).rounded()) : 0

        await MainActor.run {
          guard !self.disposed else {
            completion(nil)
            return
          }
          self.durationMs = durMs
          let item = AVPlayerItem(asset: asset)
          if hasVideo {
            let attrs: [String: Any] = [
              kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
              kCVPixelBufferMetalCompatibilityKey as String: true,
              kCVPixelBufferIOSurfacePropertiesKey as String: [:],
            ]
            let output = AVPlayerItemVideoOutput(pixelBufferAttributes: attrs)
            item.add(output)
            self.videoOutput = output
            self.textureId = self.textures.register(self)
          }
          let av = AVPlayer(playerItem: item)
          av.actionAtItemEnd = .pause
          // 视频/音频预览默认静音，避免点击记录时突兀外放声音
          av.volume = 0.0
          av.isMuted = true
          self.player = av
          self.endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
          ) { [weak self] _ in
            guard let self else { return }
            self.completed = true
            self.stopFrameTimer()
          }
          // 抓取首帧海报（静音暂停态，不自动外放声音）
          if hasVideo {
            self.capturePosterFrame(asset: asset)
          }
          var payload: [String: Any] = [
            "durationMs": durMs,
            "width": width,
            "height": height,
            "hasVideo": hasVideo,
            "hasAudio": hasAudio,
            "rotationQuarterTurns": quarterTurns,
          ]
          if self.textureId >= 0 {
            payload["textureId"] = self.textureId
          }
          completion(payload)
        }
      } catch {
        await MainActor.run { completion(nil) }
      }
    }
  }

  private func capturePosterFrame(asset: AVAsset) {
    let gen = AVAssetImageGenerator(asset: asset)
    gen.appliesPreferredTrackTransform = false
    gen.maximumSize = CGSize(width: 1280, height: 1280)
    self.imageGenerator = gen
    gen.generateCGImageAsynchronously(for: .zero) { [weak self] cgImg, _, _ in
      guard let self, !self.disposed, let cgImg else { return }
      if let pb = Self.pixelBuffer(from: cgImg) {
        self.bufferLock.lock()
        let hadFrame = self.latestBuffer != nil
        if !hadFrame && !self.disposed {
          self.latestBuffer = pb
        }
        self.bufferLock.unlock()
        if !hadFrame && !self.disposed && self.textureId >= 0 {
          DispatchQueue.main.async {
            if !self.disposed && self.textureId >= 0 {
              self.textures.textureFrameAvailable(self.textureId)
            }
          }
        }
      }
    }
  }

  private static func pixelBuffer(from image: CGImage) -> CVPixelBuffer? {
    let w = image.width
    let h = image.height
    var pb: CVPixelBuffer?
    let attrs: [String: Any] = [
      kCVPixelBufferCGImageCompatibilityKey as String: true,
      kCVPixelBufferCGBitmapContextCompatibilityKey as String: true,
      kCVPixelBufferMetalCompatibilityKey as String: true,
      kCVPixelBufferIOSurfacePropertiesKey as String: [:],
    ]
    let status = CVPixelBufferCreate(
      kCFAllocatorDefault,
      w,
      h,
      kCVPixelFormatType_32BGRA,
      attrs as CFDictionary,
      &pb
    )
    guard status == kCVReturnSuccess, let buf = pb else { return nil }
    CVPixelBufferLockBaseAddress(buf, [])
    defer { CVPixelBufferUnlockBaseAddress(buf, []) }
    guard let base = CVPixelBufferGetBaseAddress(buf) else { return nil }
    let bpr = CVPixelBufferGetBytesPerRow(buf)
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let bitmapInfo = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue
    guard let ctx = CGContext(
      data: base,
      width: w,
      height: h,
      bitsPerComponent: 8,
      bytesPerRow: bpr,
      space: colorSpace,
      bitmapInfo: bitmapInfo
    ) else { return nil }
    ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
    return buf
  }

  func play() {
    guard !disposed, let p = player else { return }
    if completed {
      completed = false
      p.seek(to: .zero)
    }
    p.play()
    startFrameTimer()
  }

  func pause() {
    player?.pause()
    stopFrameTimer()
  }

  func seek(positionMs: Int, completion: @escaping () -> Void) {
    guard !disposed, let p = player else {
      completion()
      return
    }
    completed = false
    let target = CMTime(value: Int64(max(0, positionMs)), timescale: 1000)
    p.seek(to: target, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] _ in
      self?.pumpFrame(force: true)
      completion()
    }
  }

  func setVolume(_ vol: Float) {
    let clamped = max(0, min(1, vol))
    player?.isMuted = clamped <= 0.001
    player?.volume = clamped
  }

  func status() -> [String: Any] {
    let curSec = player.map { CMTimeGetSeconds($0.currentTime()) } ?? 0
    let posMs = curSec.isFinite && curSec >= 0 ? Int((curSec * 1000.0).rounded()) : 0
    let playing = (player?.rate ?? 0) > 0.01
    return [
      "positionMs": posMs,
      "durationMs": durationMs,
      "playing": playing,
      "completed": completed,
    ]
  }

  private func startFrameTimer() {
    guard videoOutput != nil, frameTimer == nil else { return }
    frameTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
      self?.pumpFrame(force: false)
    }
    if let t = frameTimer {
      RunLoop.main.add(t, forMode: .common)
    }
  }

  private func stopFrameTimer() {
    frameTimer?.invalidate()
    frameTimer = nil
  }

  private func pumpFrame(force: Bool) {
    guard !disposed, textureId >= 0, let out = videoOutput, let p = player else { return }
    let t = p.currentTime()
    if !force && !out.hasNewPixelBuffer(forItemTime: t) { return }
    if let buf = out.copyPixelBuffer(forItemTime: t, itemTimeForDisplay: nil) {
      bufferLock.lock()
      latestBuffer = buf
      bufferLock.unlock()
      textures.textureFrameAvailable(textureId)
    }
  }

  func copyPixelBuffer() -> Unmanaged<CVPixelBuffer>? {
    bufferLock.lock()
    defer { bufferLock.unlock() }
    guard let buf = latestBuffer else { return nil }
    // CoreFoundation copy 语义：必须 passRetained，由 Flutter 光栅线程负责释放
    return Unmanaged.passRetained(buf)
  }

  func dispose() {
    guard !disposed else { return }
    disposed = true
    stopFrameTimer()
    imageGenerator?.cancelAllCGImageGeneration()
    imageGenerator = nil
    if let obs = endObserver {
      NotificationCenter.default.removeObserver(obs)
      endObserver = nil
    }
    player?.pause()
    if let out = videoOutput {
      player?.currentItem?.remove(out)
    }
    player?.replaceCurrentItem(with: nil)
    player = nil
    videoOutput = nil
    bufferLock.lock()
    latestBuffer = nil
    bufferLock.unlock()
    if textureId >= 0 {
      textures.unregisterTexture(textureId)
      textureId = -1
    }
  }
}

// ─────────────────────────── 内嵌视图内存追踪注册表（单实例排他回收） ───────────────────────────

private protocol ReleasableInlineView: AnyObject {
  func releaseResources()
}

private final class WeakViewBox {
  weak var view: (any ReleasableInlineView)?
  init(_ view: any ReleasableInlineView) { self.view = view }
}

private final class MacInlinePreviewRegistry {
  private var views: [WeakViewBox] = []

  func register(_ view: any ReleasableInlineView) {
    // 严格单实例排他：创建新内嵌视图前立即清理并释放所有旧视图，防止连续浏览内存累积
    for box in views {
      if let prev = box.view, prev !== view {
        prev.releaseResources()
      }
    }
    views.removeAll { $0.view == nil || $0.view !== view }
    views.append(WeakViewBox(view))
  }

  func releaseAll() {
    for box in views {
      box.view?.releaseResources()
    }
    views.removeAll()
  }
}

// ─────────────────────────── 原生沙箱 WKWebView（HTML 预览） ───────────────────────────

private final class MacWebPreviewViewFactory: NSObject, FlutterPlatformViewFactory {
  private weak var registry: MacInlinePreviewRegistry?
  init(registry: MacInlinePreviewRegistry) { self.registry = registry }

  func create(withViewIdentifier viewId: Int64, arguments args: Any?) -> NSView {
    let map = args as? [String: Any]
    let html = map?["html"] as? String
    let filePath = map?["filePath"] as? String
    let dark = map?["dark"] as? Bool ?? false
    let radius = CGFloat(map?["cornerRadius"] as? Double ?? 0)
    let view = MacSandboxedWebView(html: html, filePath: filePath, dark: dark, cornerRadius: radius)
    registry?.register(view)
    return view
  }

  func createArgsCodec() -> (any FlutterMessageCodec & NSObjectProtocol)? {
    return FlutterStandardMessageCodec.sharedInstance()
  }
}

private final class MacSandboxedWebView: NSView, WKNavigationDelegate, ReleasableInlineView {
  private var webView: WKWebView?
  private var spinner: NSProgressIndicator?
  private var errorLabel: NSTextField?
  private var watchdog: DispatchWorkItem?
  private var released = false

  init(html: String?, filePath: String?, dark: Bool, cornerRadius: CGFloat) {
    super.init(frame: .zero)
    self.wantsLayer = true
    self.layer?.masksToBounds = true
    self.layer?.cornerRadius = max(0, cornerRadius)
    let cfg = WKWebViewConfiguration()
    cfg.websiteDataStore = .nonPersistent()
    cfg.defaultWebpagePreferences.allowsContentJavaScript = true

    let wv = WKWebView(frame: bounds, configuration: cfg)
    wv.autoresizingMask = [.width, .height]
    wv.navigationDelegate = self
    wv.setValue(false, forKey: "drawsBackground")
    self.webView = wv
    addSubview(wv)

    // 原生居中 Loading 指示器：WebKit 拉起独立进程期间给用户清晰反馈
    let ind = NSProgressIndicator()
    ind.style = .spinning
    ind.controlSize = .regular
    ind.isDisplayedWhenStopped = false
    ind.translatesAutoresizingMaskIntoConstraints = false
    addSubview(ind)
    NSLayoutConstraint.activate([
      ind.centerXAnchor.constraint(equalTo: centerXAnchor),
      ind.centerYAnchor.constraint(equalTo: centerYAnchor),
    ])
    ind.startAnimation(nil)
    self.spinner = ind

    let loadWork = DispatchWorkItem { [weak self] in
      guard let self, !self.released else { return }
      self.stopLoadingIndicator()
    }
    self.watchdog = loadWork
    DispatchQueue.main.asyncAfter(deadline: .now() + 8.0, execute: loadWork)

    var content = html ?? ""
    if content.isEmpty, let fp = filePath, !fp.isEmpty,
       let data = try? Data(contentsOf: URL(fileURLWithPath: fp), options: .mappedIfSafe),
       data.count <= 4 * 1024 * 1024 {
      content = String(decoding: data, as: UTF8.self)
    }
    if !content.isEmpty {
      // 仅对片段型剪贴板 HTML 补全最小样式外壳；完整文档原样渲染
      let lower = content.prefix(256).lowercased()
      if !lower.contains("<html") && !lower.contains("<!doctype") {
        let fg = dark ? "#E5E7EB" : "#1F2937"
        let bg = dark ? "#18181B" : "#FFFFFF"
        content = """
        <!doctype html><html><head><meta charset="utf-8"><style>
        html,body{margin:0;padding:12px 14px;background:\(bg);color:\(fg);font:-apple-system-body;font-family:-apple-system,BlinkMacSystemFont,"PingFang SC",sans-serif;font-size:13.5px;line-height:1.6;word-break:break-word;}
        img,svg,table{max-width:100%;height:auto;}
        pre,code{font-family:Menlo,monospace;font-size:12.5px;}
        </style></head><body>\(content)</body></html>
        """
      }
      // baseURL 为 nil：本地 HTML 内联 CSS/SVG/Canvas/JS 正常运行，同时禁止脚本读取磁盘同级文件
      wv.loadHTMLString(content, baseURL: nil)
    } else {
      stopLoadingIndicator()
    }
  }

  required init?(coder: NSCoder) { fatalError("init(coder:) not supported") }

  private func stopLoadingIndicator() {
    watchdog?.cancel()
    watchdog = nil
    spinner?.stopAnimation(nil)
    spinner?.isHidden = true
  }

  private func showFallbackError(_ message: String) {
    stopLoadingIndicator()
    webView?.isHidden = true
    if errorLabel == nil {
      let label = NSTextField(wrappingLabelWithString: message)
      label.alignment = .center
      label.font = NSFont.systemFont(ofSize: 13)
      label.textColor = NSColor.secondaryLabelColor
      label.translatesAutoresizingMaskIntoConstraints = false
      addSubview(label)
      NSLayoutConstraint.activate([
        label.centerXAnchor.constraint(equalTo: centerXAnchor),
        label.centerYAnchor.constraint(equalTo: centerYAnchor),
        label.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 24),
        label.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -24),
      ])
      errorLabel = label
    } else {
      errorLabel?.stringValue = message
      errorLabel?.isHidden = false
    }
  }

  func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
    stopLoadingIndicator()
  }

  func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: any Error) {
    let nsErr = error as NSError
    if nsErr.domain == NSURLErrorDomain && nsErr.code == NSURLErrorCancelled { return }
    showFallbackError("网页预览加载失败，可切到「代码」或点「在浏览器打开」。")
  }

  func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: any Error) {
    let nsErr = error as NSError
    if nsErr.domain == NSURLErrorDomain && nsErr.code == NSURLErrorCancelled { return }
    showFallbackError("网页预览加载失败，可切到「代码」或点「在浏览器打开」。")
  }

  func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
    // WebKit 独立渲染进程异常退出时隔离错误，绝不拖死主界面
    showFallbackError("网页渲染进程异常中断，可切到「代码」或点「在浏览器打开」。")
  }

  func webView(
    _ webView: WKWebView,
    decidePolicyFor navigationAction: WKNavigationAction,
    decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
  ) {
    guard let url = navigationAction.request.url else {
      decisionHandler(.allow)
      return
    }
    let scheme = url.scheme?.lowercased() ?? ""
    if scheme == "about" || scheme == "data" || scheme == "blob" {
      decisionHandler(.allow)
      return
    }
    // 拦截外部跳转，仅当用户明确点击链接时交由默认浏览器打开，保护隐私
    if navigationAction.navigationType == .linkActivated && (scheme == "http" || scheme == "https") {
      NSWorkspace.shared.open(url)
    }
    decisionHandler(.cancel)
  }

  override func viewDidMoveToWindow() {
    super.viewDidMoveToWindow()
    if window == nil {
      releaseResources()
    }
  }

  func releaseResources() {
    guard !released else { return }
    released = true
    stopLoadingIndicator()
    guard let wv = webView else { return }
    wv.stopLoading()
    wv.navigationDelegate = nil
    wv.configuration.userContentController.removeAllUserScripts()
    wv.loadHTMLString("", baseURL: nil)
    wv.removeFromSuperview()
    webView = nil
  }

  deinit {
    releaseResources()
  }
}

// ─────────────────────────── 原生内嵌 QLPreviewView（PPT/Office/iWork 视觉直看） ───────────────────────────

private final class MacQLPreviewViewFactory: NSObject, FlutterPlatformViewFactory {
  private weak var registry: MacInlinePreviewRegistry?
  init(registry: MacInlinePreviewRegistry) { self.registry = registry }

  func create(withViewIdentifier viewId: Int64, arguments args: Any?) -> NSView {
    let map = args as? [String: Any]
    let path = map?["path"] as? String ?? ""
    let radius = CGFloat(map?["cornerRadius"] as? Double ?? 0)
    let view = MacInlineQLView(path: path, cornerRadius: radius)
    registry?.register(view)
    return view
  }

  func createArgsCodec() -> (any FlutterMessageCodec & NSObjectProtocol)? {
    return FlutterStandardMessageCodec.sharedInstance()
  }
}

private final class MacInlineQLView: NSView, ReleasableInlineView {
  private var qlView: QLPreviewView?
  private var released = false

  init(path: String, cornerRadius: CGFloat) {
    super.init(frame: .zero)
    self.wantsLayer = true
    self.layer?.masksToBounds = true
    self.layer?.cornerRadius = max(0, cornerRadius)
    guard !path.isEmpty, FileManager.default.fileExists(atPath: path) else { return }
    if let ql = QLPreviewView(frame: bounds, style: .normal) {
      ql.autoresizingMask = [.width, .height]
      ql.autostarts = true
      // 必须设为 false：AppKit 拆卸 NSView 时内部会自动 deactivate，
      // 避免与手动清理双重 deactivate 触发 QuickLookUI 内部 _QLRaiseAssert (SIGABRT)
      ql.shouldCloseWithWindow = false
      ql.previewItem = URL(fileURLWithPath: path) as NSURL
      self.qlView = ql
      addSubview(ql)
      scheduleScrollerFix()
    }
  }

  required init?(coder: NSCoder) { fatalError("init(coder:) not supported") }

  override func layout() {
    super.layout()
    if let ql = qlView {
      Self.applyPersistentScrollers(in: ql)
    }
  }

  private func scheduleScrollerFix() {
    for delay in [0.25, 0.7] {
      DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
        guard let self, !self.released, let ql = self.qlView else { return }
        Self.applyPersistentScrollers(in: ql)
      }
    }
  }

  /// 将同进程子视图中的 NSScrollView 切为常显可拖动的经典滚动条，避免遮挡内容或自动隐藏。
  private static func applyPersistentScrollers(in view: NSView) {
    if let sv = view as? NSScrollView {
      if sv.scrollerStyle != .legacy {
        sv.scrollerStyle = .legacy
      }
      sv.autohidesScrollers = false
    }
    for sub in view.subviews {
      applyPersistentScrollers(in: sub)
    }
  }

  override func viewDidMoveToWindow() {
    super.viewDidMoveToWindow()
    if window == nil {
      // 仅置空 previewItem 让 QuickLook 安全卸载文档与辅助进程，绝不在此调用 ql.close()
      qlView?.previewItem = nil
    }
  }

  func releaseResources() {
    guard !released else { return }
    released = true
    guard let ql = qlView else { return }
    ql.previewItem = nil
    ql.removeFromSuperview()
    qlView = nil
  }

  deinit {
    qlView?.previewItem = nil
    qlView = nil
  }
}
