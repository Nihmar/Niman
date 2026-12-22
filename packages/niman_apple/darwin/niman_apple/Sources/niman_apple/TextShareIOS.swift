#if os(iOS)
  import Flutter
  import UIKit

  /// The share sheet over a passage selected on a page, on
  /// `niman/text_share` (lib/src/ui/selection_bar/selection_system.dart).
  ///
  /// Flutter's own `Share.invoke` places an iPad's popover by the text
  /// field being written in, and a book has none: here the page says where
  /// the passage is.
  enum TextShareIOS {
    static func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
      guard call.method == "share", let args = call.arguments as? [String: Any],
        let text = args["text"] as? String
      else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let page = presenter() else {
        result(FlutterError(code: "no-window", message: "nothing to present on", details: nil))
        return
      }
      let sheet = UIActivityViewController(activityItems: [text], applicationActivities: nil)
      if let popover = sheet.popoverPresentationController {
        popover.sourceView = page.view
        popover.sourceRect =
          rect(args) ?? CGRect(x: page.view.bounds.midX, y: page.view.bounds.midY, width: 1, height: 1)
      }
      page.present(sheet, animated: true)
      result(nil)
    }

    /// The controller on top of the window in front.
    private static func presenter() -> UIViewController? {
      let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
      let scene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
      var top = scene?.windows.first { $0.isKeyWindow }?.rootViewController
        ?? scene?.windows.first?.rootViewController
      while let presented = top?.presentedViewController { top = presented }
      return top
    }

    /// The passage's place, in points as Flutter's are.
    private static func rect(_ args: [String: Any]) -> CGRect? {
      guard let x = (args["x"] as? NSNumber)?.doubleValue,
        let y = (args["y"] as? NSNumber)?.doubleValue,
        let width = (args["width"] as? NSNumber)?.doubleValue,
        let height = (args["height"] as? NSNumber)?.doubleValue
      else { return nil }
      return CGRect(x: x, y: y, width: max(width, 1), height: max(height, 1))
    }
  }
#endif
