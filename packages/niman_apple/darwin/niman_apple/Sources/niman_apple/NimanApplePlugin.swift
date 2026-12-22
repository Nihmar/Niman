import AVFoundation

#if os(iOS)
  import Flutter
  import UIKit
#else
  import FlutterMacOS
#endif

/// Niman's native code for macOS and iOS (README.md lists the channels).
public class NimanApplePlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    #if os(iOS)
      let messenger = registrar.messenger()
    #else
      let messenger = registrar.messenger
    #endif
    let audio = FlutterMethodChannel(name: "niman/audio", binaryMessenger: messenger)
    registrar.addMethodCallDelegate(NimanApplePlugin(), channel: audio)
    #if os(macOS)
      // WebKit prints the PDF export and reads script-built pages, as
      // Android's WebView does (README.md).
      let pdf = FlutterMethodChannel(name: "niman/pdf", binaryMessenger: messenger)
      pdf.setMethodCallHandler(pdfBridge.handle)
    #else
      // WebKit prints the PDF export through a page renderer on iOS.
      let pdf = FlutterMethodChannel(name: "niman/pdf", binaryMessenger: messenger)
      pdf.setMethodCallHandler(pdfBridge.handle)
    #endif
    // What the home-screen widgets draw, and the taps on them (#1495).
    let widgets = FlutterMethodChannel(name: "niman/widgets", binaryMessenger: messenger)
    widgets.setMethodCallHandler(widgetBridge.handle)
    widgetBridge.channel = widgets
    #if os(macOS)
      widgetBridge.listenForURLs()
    #endif
    // Script-built pages are run in WebKit, on both (README.md).
    let pageReader = FlutterMethodChannel(name: "niman/page_reader", binaryMessenger: messenger)
    pageReader.setMethodCallHandler(pageReaderBridge.handle)
    // The clipboard's HTML, for Paste as Markdown, as Linux's runner reads it.
    let clipboard = FlutterMethodChannel(name: "niman/clipboard", binaryMessenger: messenger)
    clipboard.setMethodCallHandler(ClipboardBridge.handle)
    #if os(iOS)
      // The screen kept on while slides are presented, as Android's
      // keep-screen-on flag (a Mac takes a power assertion from Dart).
      let screen = FlutterMethodChannel(name: "niman/screen", binaryMessenger: messenger)
      screen.setMethodCallHandler { call, result in
        guard call.method == "keepOn", let on = call.arguments as? Bool else {
          result(FlutterMethodNotImplemented)
          return
        }
        UIApplication.shared.isIdleTimerDisabled = on
        result(nil)
      }
      // The home screen's quick actions and the notes Files opens.
      let shortcuts = FlutterMethodChannel(name: "niman/shortcuts", binaryMessenger: messenger)
      shortcuts.setMethodCallHandler(sceneBridge.handleShortcuts)
      let app = FlutterMethodChannel(name: "niman/apple_app", binaryMessenger: messenger)
      app.setMethodCallHandler(sceneBridge.handleApp)
      sceneBridge.shortcutChannel = shortcuts
      sceneBridge.appChannel = app
      sceneBridge.widgets = widgetBridge
      registrar.addSceneDelegate(sceneBridge)
      // What the share extension left (#1496): Share → Niman, as Android's
      // share intents are read over the same channel.
      let share = FlutterMethodChannel(name: "niman/share", binaryMessenger: messenger)
      share.setMethodCallHandler(shareInbox.handle)
      shareInbox.channel = share
      // A passage of a book handed to the share sheet.
      let textShare = FlutterMethodChannel(name: "niman/text_share", binaryMessenger: messenger)
      textShare.setMethodCallHandler(TextShareIOS.handle)
      // A sync or a capture under way finishes once the app is left.
      let background = FlutterMethodChannel(name: "niman/background", binaryMessenger: messenger)
      background.setMethodCallHandler(backgroundBridge.handle)
      registrar.addSceneDelegate(backgroundBridge)
      // Files dragged in from another app on an iPad (#1250); a Mac's window
      // takes its drops in the runner (macos/Runner/MainFlutterWindow.swift).
      let drop = FlutterMethodChannel(name: "niman/drop", binaryMessenger: messenger)
      dropBridge.channel = drop
      registrar.addSceneDelegate(dropBridge)
    #endif
  }

  /// The bridges, alive for the app's life as their channels are.
  #if os(macOS)
    private static let pdfBridge = PdfBridge()
  #else
    private static let pdfBridge = PdfBridgeIOS()
  #endif
  private static let pageReaderBridge = PageReaderBridge()
  private static let widgetBridge = WidgetBridge()
  #if os(iOS)
    private static let sceneBridge = SceneBridge()
    private static let backgroundBridge = BackgroundBridge()
    private static let shareInbox = ShareInbox()
    private static let dropBridge = DropBridgeIOS()
  #endif

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "decodeToWav":
      guard let args = call.arguments as? [String: Any],
        let source = args["source"] as? String,
        let target = args["target"] as? String
      else {
        result(FlutterError(code: "bad-args", message: "source and target", details: nil))
        return
      }
      // Off the main thread: a long clip takes a while, and the UI must not.
      DispatchQueue.global(qos: .userInitiated).async {
        do {
          try AudioDecoder.decodeToWav(
            source: URL(fileURLWithPath: source), target: URL(fileURLWithPath: target))
          DispatchQueue.main.async { result(nil) }
        } catch {
          DispatchQueue.main.async {
            result(
              FlutterError(
                code: "decode-failed", message: error.localizedDescription, details: nil))
          }
        }
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
