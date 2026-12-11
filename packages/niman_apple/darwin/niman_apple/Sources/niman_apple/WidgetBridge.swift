import Foundation
import WidgetKit

#if os(iOS)
  import Flutter
#else
  import AppKit
  import FlutterMacOS
#endif

/// The home-screen widgets' side of the app, on `niman/widgets`
/// (lib/src/widget/apple_widgets.dart, lib/src/widget/widget_target.dart):
///
/// - `publish` `{files: {relative path: text}}` writes what the widgets draw
///   into the App Group's container, under `widgets/`, and asks WidgetKit to
///   draw it again; `read` `{path}` answers one such file's text, or null;
///   `placed` answers the kinds of the widgets on a screen;
/// - a tap on a widget arrives as a `niman://open?kind=&library=&note=` URL
///   (apple/NimanWidgets/WidgetViews.swift): it is the widget target Android's
///   taps send. `consumeLaunchTarget` answers the one the app was started
///   with, `target` reports one chosen while it runs.
///
/// The App Group is the build's (`NimanAppGroup` in Info.plist: the beta's
/// differs). An iPhone's app is a member of it; the Mac's is not sandboxed and
/// writes into the group's folder by its path.
final class WidgetBridge: NSObject {
  var channel: FlutterMethodChannel?

  /// The tap the app was started with, until Dart asks for it.
  private var launchTarget: [String: String]?
  private var dartListens = false

  /// The App Group this build shares with its widgets.
  private static var groupIdentifier: String {
    Bundle.main.object(forInfoDictionaryKey: "NimanAppGroup") as? String ?? "group.dev.niman.niman"
  }

  /// The URL scheme this build's widgets open it with.
  static var urlScheme: String {
    Bundle.main.object(forInfoDictionaryKey: "NimanURLScheme") as? String ?? "niman"
  }

  /// The folders the widgets read, the first one the App Group's container.
  ///
  /// On a Mac the app is not sandboxed and writes by path. That folder is
  /// the extension's group container only when its signature allows the
  /// group — a provisioning profile that names it, which an ad hoc build has
  /// not — so the same files are also written under the app's Application
  /// Support folder, which the extension has a read exception for
  /// (apple/NimanWidgets/WidgetFiles.swift picks the one that has them).
  private static var directories: [URL] {
    #if os(iOS)
      guard
        let group = FileManager.default
          .containerURL(forSecurityApplicationGroupIdentifier: groupIdentifier)
      else { return [] }
      return [group.appendingPathComponent("widgets", isDirectory: true)]
    #else
      let home = FileManager.default.homeDirectoryForCurrentUser
      return [
        home.appendingPathComponent("Library/Group Containers", isDirectory: true)
          .appendingPathComponent(groupIdentifier, isDirectory: true)
          .appendingPathComponent("widgets", isDirectory: true),
        home.appendingPathComponent("Library/Application Support", isDirectory: true)
          .appendingPathComponent(groupIdentifier, isDirectory: true)
          .appendingPathComponent("widgets", isDirectory: true),
      ]
    #endif
  }

  /// The folder [read] reads, the first of [directories].
  private static var directory: URL? { directories.first }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "publish":
      guard let args = call.arguments as? [String: Any],
        let files = args["files"] as? [String: String]
      else {
        result(FlutterError(code: "bad-args", message: "files", details: nil))
        return
      }
      do {
        try Self.write(files)
        WidgetCenter.shared.reloadAllTimelines()
        result(nil)
      } catch {
        result(FlutterError(code: "publish-failed", message: error.localizedDescription, details: nil))
      }
    case "placed":
      // The kinds of the widgets on a home screen or the desktop: what the
      // app has no reason to draw for when there are none.
      WidgetCenter.shared.getCurrentConfigurations { outcome in
        var kinds: [String] = []
        if case .success(let infos) = outcome {
          kinds = infos.map { $0.kind }
        }
        DispatchQueue.main.async { result(kinds) }
      }
    case "read":
      guard let path = call.arguments as? String, Self.isSafe(path),
        let url = Self.directory?.appendingPathComponent(path),
        let text = try? String(contentsOf: url, encoding: .utf8)
      else {
        result(nil)
        return
      }
      result(text)
    case "consumeLaunchTarget":
      dartListens = true
      result(launchTarget)
      launchTarget = nil
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// Whether [path] stays inside the widgets' folder: relative, with no
  /// `..` and no leading slash.
  private static func isSafe(_ path: String) -> Bool {
    !path.isEmpty && !path.hasPrefix("/") && !path.split(separator: "/").contains("..")
  }

  /// Writes [files] into the folder, each atomically, so a widget that reads
  /// while the app writes sees a whole file (the old or the new one).
  private static func write(_ files: [String: String]) throws {
    guard !directories.isEmpty else {
      throw NSError(
        domain: "niman.widgets", code: 1,
        userInfo: [NSLocalizedDescriptionKey: "no App Group container"])
    }
    for directory in directories {
      for (path, text) in files where isSafe(path) {
        let url = directory.appendingPathComponent(path)
        try FileManager.default.createDirectory(
          at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try text.write(to: url, atomically: true, encoding: .utf8)
      }
    }
  }

  /// A tap on a widget: [url] is `scheme://open?kind=…`. Returns whether it
  /// was one; it goes to Dart, or is kept until Dart asks.
  @discardableResult
  func deliver(_ url: URL) -> Bool {
    guard url.scheme == Self.urlScheme, url.host == "open",
      let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems
    else { return false }
    var target: [String: String] = [:]
    for item in items {
      guard let value = item.value, !value.isEmpty else { continue }
      switch item.name {
      case "kind": target["kind"] = value
      case "library": target["libraryPath"] = value
      case "note": target["notePath"] = value
      default: break
      }
    }
    guard target["kind"] != nil, target["libraryPath"] != nil else { return false }
    if dartListens, let channel = channel {
      channel.invokeMethod("target", arguments: target)
    } else {
      launchTarget = target
    }
    return true
  }

  #if os(macOS)
    /// The Mac's URLs arrive as Apple events, whoever the app delegate is.
    func listenForURLs() {
      NSAppleEventManager.shared().setEventHandler(
        self, andSelector: #selector(handleURLEvent(_:withReplyEvent:)),
        forEventClass: AEEventClass(kInternetEventClass), andEventID: AEEventID(kAEGetURL))
    }

    @objc private func handleURLEvent(
      _ event: NSAppleEventDescriptor, withReplyEvent reply: NSAppleEventDescriptor
    ) {
      guard let text = event.paramDescriptor(forKeyword: AEKeyword(keyDirectObject))?.stringValue,
        let url = URL(string: text)
      else { return }
      deliver(url)
    }
  #endif
}
