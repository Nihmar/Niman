import Foundation

/// Where the app publishes what the widgets draw (#1495).
///
/// The widgets are drawn with no Dart engine, so, as on Android, the app
/// pushes them finished payloads — the same JSON the Android providers read
/// (lib/src/widget/widget_payload.dart) — and they only render. On Apple the
/// payloads are files in the App Group's container, under `widgets/`:
///
/// - `index.json`: `{"libraries": [{"path", "name", "dir", "current"}],
///   "language"}`, the libraries the app has published and the app's
///   language;
/// - `<dir>/todo.json` and `<dir>/study.json`: a library's todo and Study
///   payloads;
/// - `<dir>/notes.json`: `{"notes": [{"path", "title", "file"}]}`, the notes
///   the Note widget can show, and `<dir>/<file>`: one note's payload.
///
/// (docs/records/apple-platforms.md, *Widgets*.)
enum WidgetFiles {
  /// The App Group the app and the widgets share, named by the build
  /// (`NimanAppGroup` in Info.plist: the beta has its own).
  static var groupIdentifier: String {
    Bundle.main.object(forInfoDictionaryKey: "NimanAppGroup") as? String
      ?? "group.dev.niman.niman"
  }

  /// The URL scheme a tap on a widget opens the app with (`NimanURLScheme`:
  /// the beta has its own, so a tap reaches the app it came from).
  static var urlScheme: String {
    Bundle.main.object(forInfoDictionaryKey: "NimanURLScheme") as? String ?? "niman"
  }

  /// The folder the app writes to, or nil when the group is not available.
  static var directory: URL? {
    FileManager.default
      .containerURL(forSecurityApplicationGroupIdentifier: groupIdentifier)?
      .appendingPathComponent("widgets", isDirectory: true)
  }

  /// The JSON object in [relativePath], or nil when it is not there or does
  /// not parse.
  static func object(_ relativePath: String) -> [String: Any]? {
    guard let url = directory?.appendingPathComponent(relativePath),
      let data = try? Data(contentsOf: url)
    else { return nil }
    return (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
  }
}

/// One library the app has published widget data for.
struct WidgetLibrary: Hashable {
  /// The library's absolute path: what a tap hands back to the app.
  let path: String

  /// Its name, for the picker and the header.
  let name: String

  /// The folder under `widgets/` holding its files.
  let dir: String

  /// Whether it is the library the app has open (or had open last).
  let current: Bool
}

/// A note the Note widget can show, with the library it is in.
struct WidgetNote: Hashable {
  /// The library's folder under `widgets/`, and its path.
  let library: WidgetLibrary

  /// The note's library-relative path.
  let path: String

  /// What it is called.
  let title: String

  /// The file of its payload under the library's folder.
  let file: String

  /// The identifier the picker keeps: unique across libraries.
  var id: String { "\(library.dir)/\(file)" }
}

/// The index and what hangs off it.
enum WidgetIndex {
  /// The published libraries, the current one first.
  static func libraries() -> [WidgetLibrary] {
    let entries = WidgetFiles.object("index.json")?["libraries"] as? [[String: Any]] ?? []
    let all = entries.compactMap { entry -> WidgetLibrary? in
      guard let path = entry["path"] as? String, !path.isEmpty,
        let dir = entry["dir"] as? String, !dir.isEmpty
      else { return nil }
      let name = (entry["name"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? path
      return WidgetLibrary(
        path: path, name: name, dir: dir, current: entry["current"] as? Bool ?? false)
    }
    return all.filter(\.current) + all.filter { !$0.current }
  }

  /// The library with the folder [dir], if the app has published it.
  static func library(dir: String) -> WidgetLibrary? {
    libraries().first { $0.dir == dir }
  }

  /// The library a widget with no choice shows: the current one.
  static var defaultLibrary: WidgetLibrary? { libraries().first }

  /// The app's language, as it published it (`it`, `de`…), or nil.
  static var language: String? {
    WidgetFiles.object("index.json")?["language"] as? String
  }

  /// The notes the Note widget can show, across the libraries.
  static func notes() -> [WidgetNote] {
    libraries().flatMap { library -> [WidgetNote] in
      let entries = WidgetFiles.object("\(library.dir)/notes.json")?["notes"] as? [[String: Any]] ?? []
      return entries.compactMap { entry in
        guard let path = entry["path"] as? String, let file = entry["file"] as? String
        else { return nil }
        let title = (entry["title"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? path
        return WidgetNote(library: library, path: path, title: title, file: file)
      }
    }
  }

  /// The note published as [id] (see `WidgetNote.id`).
  static func note(id: String) -> WidgetNote? {
    notes().first { $0.id == id }
  }
}
