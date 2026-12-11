#if os(iOS)
  import Flutter
  import UIKit

  /// What the share extension left for the app (#1496), on `niman/share`
  /// (lib/src/core/share_in.dart), the channel Android's share intents use.
  ///
  /// The extension (ios/NimanShare) captures nothing: it writes each thing
  /// shared as a folder of the App Group's `share-inbox/`, `item.json` last
  /// (`{"type": "text", "text", "subject"}` or `{"type": "file", "name",
  /// "file"}`) beside the file it names. The app takes the items when it runs:
  /// `consumeLaunchRequest` answers the first and sends the rest as `share`,
  /// and whenever the app comes to the front the new ones are sent. Nothing
  /// is sent before Dart has asked once (`consumeLaunchRequest`), so a
  /// share that started the app is not lost to a listener that is not there
  /// yet.
  ///
  /// An item stays in the inbox, `item.json` and all, until Dart says it has
  /// it (`ack` with the item's `id`): one whose hand-off failed — Dart not
  /// listening, a crash — is sent again at the next run. Until then it is
  /// not sent twice in a run. The file it names is the importer's, which
  /// deletes it as it does the copy Android's bridge makes. A folder left
  /// empty is swept later.
  final class ShareInbox: NSObject {
    var channel: FlutterMethodChannel?

    private var dartListens = false

    /// The items sent and not acknowledged yet: not sent again this run.
    private var inFlight: Set<String> = []

    /// How old an empty folder is before it is swept: one the extension has
    /// just made is about to be filled.
    private static let sweepAfter: TimeInterval = 60 * 60

    override init() {
      super.init()
      NotificationCenter.default.addObserver(
        self, selector: #selector(sceneBecameActive), name: UIScene.didActivateNotification,
        object: nil)
    }

    func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
      switch call.method {
      case "consumeLaunchRequest":
        dartListens = true
        var items = take()
        result(items.isEmpty ? nil : items.removeFirst())
        for item in items {
          DispatchQueue.main.async { self.send(item) }
        }
      case "ack":
        if let id = call.arguments as? String { acknowledge(id) }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    @objc private func sceneBecameActive() {
      guard dartListens else { return }
      for item in take() {
        send(item)
      }
    }

    /// Sends [item] to Dart; one it could not deliver is sent again later.
    private func send(_ item: [String: String]) {
      let id = item["id"]
      channel?.invokeMethod("share", arguments: item) { reply in
        let failed =
          reply is FlutterError
          || (reply as? NSObject) == FlutterMethodNotImplemented
        if failed, let id = id { self.inFlight.remove(id) }
      }
    }

    /// Dart has [id]'s item: its manifest goes, and its folder with it when
    /// nothing is left in it (a file is the importer's until it is imported).
    private func acknowledge(_ id: String) {
      inFlight.remove(id)
      guard !id.contains("/"), let folder = Self.inbox?.appendingPathComponent(id) else { return }
      let fm = FileManager.default
      try? fm.removeItem(at: folder.appendingPathComponent("item.json"))
      if ((try? fm.contentsOfDirectory(atPath: folder.path)) ?? []).isEmpty {
        try? fm.removeItem(at: folder)
      }
    }

    /// The inbox in the App Group's container, or nil without the group.
    private static var inbox: URL? {
      let group = Bundle.main.object(forInfoDictionaryKey: "NimanAppGroup") as? String
      return FileManager.default
        .containerURL(forSecurityApplicationGroupIdentifier: group ?? "group.dev.niman.niman")?
        .appendingPathComponent("share-inbox", isDirectory: true)
    }

    /// The items waiting that are not on their way, oldest first, in the shape
    /// `shareRequestFrom` reads, each with its folder's name as its `id`.
    private func take() -> [[String: String]] {
      guard let inbox = Self.inbox else { return [] }
      let fm = FileManager.default
      let folders =
        (try? fm.contentsOfDirectory(
          at: inbox, includingPropertiesForKeys: [.creationDateKey])) ?? []
      var taken: [(date: Date, payload: [String: String])] = []
      for folder in folders {
        let created =
          (try? folder.resourceValues(forKeys: [.creationDateKey]))?.creationDate ?? Date()
        if inFlight.contains(folder.lastPathComponent) { continue }
        let manifest = folder.appendingPathComponent("item.json")
        guard let data = try? Data(contentsOf: manifest),
          let item = (try? JSONSerialization.jsonObject(with: data)) as? [String: String]
        else {
          // No manifest: being written, or taken and its file imported.
          let left = (try? fm.contentsOfDirectory(atPath: folder.path)) ?? []
          if left.isEmpty, Date().timeIntervalSince(created) > Self.sweepAfter {
            try? fm.removeItem(at: folder)
          }
          continue
        }
        guard var payload = Self.payload(of: item, in: folder) else {
          try? fm.removeItem(at: folder)
          continue
        }
        payload["id"] = folder.lastPathComponent
        inFlight.insert(folder.lastPathComponent)
        taken.append((created, payload))
      }
      return taken.sorted { $0.date < $1.date }.map { $0.payload }
    }

    /// The channel's payload of an inbox [item]: text with its subject, or
    /// the path of the file's copy and the name the sender gave it. Nil for
    /// an item the app cannot read.
    private static func payload(of item: [String: String], in folder: URL) -> [String: String]? {
      switch item["type"] {
      case "text":
        guard let text = item["text"], !text.isEmpty else { return nil }
        var payload = ["type": "text", "text": text]
        if let subject = item["subject"], !subject.isEmpty { payload["subject"] = subject }
        return payload
      case "file":
        guard let file = item["file"], !file.isEmpty, !file.contains("/") else { return nil }
        let copy = folder.appendingPathComponent(file)
        guard FileManager.default.fileExists(atPath: copy.path) else { return nil }
        return ["type": "file", "path": copy.path, "name": item["name"] ?? file]
      default:
        return nil
      }
    }
  }
#endif
