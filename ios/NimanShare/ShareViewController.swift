import UIKit
import UniformTypeIdentifiers

/// Share → Niman on iOS (#1496), the counterpart of Android's share intents
/// (`ShareBridge.kt`).
///
/// An extension is a process of its own with a tight memory limit and none of
/// the app's engine, so it captures nothing: it writes what was shared — text,
/// a page's address and title, a file — into the App Group's inbox and
/// finishes. The app reads the inbox when it next runs and hands each item to
/// Dart over `niman/share` (`ShareInbox.swift` in packages/niman_apple), the
/// contract `lib/src/core/share_in.dart` already reads: a text, with its
/// subject, goes to the quick note or the web capture; a file is imported
/// into the library. The inbox is
/// `share-inbox/<uuid>/item.json` (`{"type": "text", "text", "subject"}` or
/// `{"type": "file", "name", "file"}`) beside the file it names, and
/// `item.json` is written last, so the app never reads an item half made.
final class ShareViewController: UIViewController {
  /// What was handed over, until it is all written.
  private var pending = 0

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .clear
    guard let items = extensionContext?.inputItems as? [NSExtensionItem], !items.isEmpty else {
      finish()
      return
    }
    for item in items {
      // A browser puts the page's title here, as Android's subject.
      let subject = Self.title(of: item)
      for provider in Self.best(of: item.attachments ?? []) {
        pending += 1
        take(provider, subject: subject)
      }
    }
    if pending == 0 { finish() }
  }

  /// The attachments of one item worth keeping: one thing shared is one
  /// thing saved. A browser offers a page as its address and as its text,
  /// both, so only the best kind is taken — files, else an address, else a
  /// text, else any data — and of the last two only the first.
  private static func best(of providers: [NSItemProvider]) -> [NSItemProvider] {
    let kinds: [(type: UTType, all: Bool)] = [
      (.fileURL, true), (.url, false), (.plainText, false), (.data, true),
    ]
    for kind in kinds {
      let found = providers.filter { $0.hasItemConformingToTypeIdentifier(kind.type.identifier) }
      if !found.isEmpty { return kind.all ? found : [found[0]] }
    }
    return []
  }

  /// One attachment: a file, a page or a text. A file wins over what else
  /// the provider offers for the same thing (a web page is also its address).
  private func take(_ provider: NSItemProvider, subject: String?) {
    if provider.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) {
      provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { value, _ in
        if let url = Self.url(of: value) {
          Self.storeFile(at: url, named: url.lastPathComponent)
        }
        self.done()
      }
    } else if provider.hasItemConformingToTypeIdentifier(UTType.url.identifier) {
      provider.loadItem(forTypeIdentifier: UTType.url.identifier, options: nil) { value, _ in
        if let url = Self.url(of: value) {
          if url.isFileURL {
            Self.storeFile(at: url, named: url.lastPathComponent)
          } else {
            Self.storeText(url.absoluteString, subject: subject)
          }
        }
        self.done()
      }
    } else if provider.hasItemConformingToTypeIdentifier(UTType.plainText.identifier) {
      provider.loadItem(forTypeIdentifier: UTType.plainText.identifier, options: nil) { value, _ in
        if let text = value as? String {
          Self.storeText(text, subject: subject)
        } else if let url = Self.url(of: value), url.isFileURL {
          Self.storeFile(at: url, named: url.lastPathComponent)
        }
        self.done()
      }
    } else if provider.hasItemConformingToTypeIdentifier(UTType.data.identifier) {
      // A file with no file URL, handed over as its data: a copy is made.
      provider.loadFileRepresentation(forTypeIdentifier: UTType.data.identifier) { url, _ in
        if let url = url {
          Self.storeFile(at: url, named: provider.suggestedName ?? url.lastPathComponent)
        }
        self.done()
      }
    } else {
      done()
    }
  }

  /// One attachment is written (or given up): the request ends with the last.
  private func done() {
    DispatchQueue.main.async {
      self.pending -= 1
      if self.pending <= 0 { self.finish() }
    }
  }

  private func finish() {
    extensionContext?.completeRequest(returningItems: nil)
  }

  // MARK: - What the sender gave

  private static func title(of item: NSExtensionItem) -> String? {
    let text = item.attributedTitle?.string ?? item.attributedContentText?.string
    guard let title = text?.trimmingCharacters(in: .whitespacesAndNewlines), !title.isEmpty
    else { return nil }
    return title
  }

  /// A URL out of what a provider loaded: a `URL`, or its text or data.
  private static func url(of value: NSSecureCoding?) -> URL? {
    if let url = value as? URL { return url }
    if let text = value as? String { return URL(string: text) }
    if let data = value as? Data { return URL(dataRepresentation: data, relativeTo: nil) }
    return nil
  }

  // MARK: - The inbox

  /// The inbox in the App Group's container, or nil without the group.
  private static var inbox: URL? {
    let group = Bundle.main.object(forInfoDictionaryKey: "NimanAppGroup") as? String
    return FileManager.default
      .containerURL(forSecurityApplicationGroupIdentifier: group ?? "group.dev.niman.niman")?
      .appendingPathComponent("share-inbox", isDirectory: true)
  }

  /// A new item's folder.
  private static func makeFolder() -> URL? {
    guard let folder = inbox?.appendingPathComponent(UUID().uuidString, isDirectory: true)
    else { return nil }
    do {
      try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
      return folder
    } catch {
      return nil
    }
  }

  /// Writes `item.json`, last: only an item that has it is the app's to read.
  private static func commit(_ item: [String: String], in folder: URL) {
    guard let data = try? JSONSerialization.data(withJSONObject: item) else { return }
    try? data.write(to: folder.appendingPathComponent("item.json"), options: .atomic)
  }

  private static func storeText(_ text: String, subject: String?) {
    guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
      let folder = makeFolder()
    else { return }
    var item = ["type": "text", "text": text]
    if let subject = subject { item["subject"] = subject }
    commit(item, in: folder)
  }

  /// Copies [url] into a folder of its own, under [name] (the sender's, with
  /// no path in it).
  private static func storeFile(at url: URL, named name: String) {
    let clean = (name as NSString).lastPathComponent
    guard !clean.isEmpty, let folder = makeFolder() else { return }
    let scoped = url.startAccessingSecurityScopedResource()
    defer { if scoped { url.stopAccessingSecurityScopedResource() } }
    let copy = folder.appendingPathComponent(clean)
    do {
      try FileManager.default.copyItem(at: url, to: copy)
    } catch {
      try? FileManager.default.removeItem(at: folder)
      return
    }
    commit(["type": "file", "name": clean, "file": clean], in: folder)
  }
}
