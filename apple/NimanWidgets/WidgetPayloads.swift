import SwiftUI

// What the widgets read from the payloads: the readers of the Android
// providers (TodoWidgetItems.kt, StudyWidgetProvider.kt, NoteWidgetService.kt)
// over the same JSON, so a widget shows the same rows on both. They read
// leniently: a missing key, a null or a kind this build has never heard of
// is skipped, never an error (a payload from a newer app must not blank a
// widget).

/// The app theme a payload wears (`theme` in the payload): colours as
/// `#AARRGGBB` strings.
struct WidgetTheme {
  let dark: Bool
  let background: Color
  let primary: Color
  let secondary: Color
  let accent: Color
  let error: Color?

  init?(_ map: [String: Any]?) {
    guard let map = map,
      let background = Color(argb: map["background"] as? String),
      let primary = Color(argb: map["primary"] as? String),
      let secondary = Color(argb: map["secondary"] as? String),
      let accent = Color(argb: map["accent"] as? String)
    else { return nil }
    self.dark = map["dark"] as? Bool ?? false
    self.background = background
    self.primary = primary
    self.secondary = secondary
    self.accent = accent
    self.error = Color(argb: map["error"] as? String)
  }
}

extension Color {
  /// A colour from `#AARRGGBB` (or `#RRGGBB`), or nil for anything else.
  init?(argb text: String?) {
    guard var hex = text?.trimmingCharacters(in: .whitespaces), hex.hasPrefix("#") else {
      return nil
    }
    hex.removeFirst()
    guard hex.count == 8 || hex.count == 6, let value = UInt64(hex, radix: 16) else { return nil }
    let alpha: Double
    let rgb: UInt64
    if hex.count == 8 {
      alpha = Double((value >> 24) & 0xFF) / 255
      rgb = value & 0xFF_FFFF
    } else {
      alpha = 1
      rgb = value
    }
    self.init(
      .sRGB,
      red: Double((rgb >> 16) & 0xFF) / 255,
      green: Double((rgb >> 8) & 0xFF) / 255,
      blue: Double(rgb & 0xFF) / 255,
      opacity: alpha)
  }
}

/// What a widget whose feature is off shows (#1109): the sentence and the
/// label of the button that opens Settings → Features.
struct WidgetOffNotice {
  let text: String
  let action: String

  init?(_ payload: [String: Any]) {
    guard let off = payload["off"] as? [String: Any] else { return nil }
    self.text = off["text"] as? String ?? ""
    self.action = off["action"] as? String ?? ""
  }
}

/// A string of [item], empty when absent or JSON null.
private func string(_ item: [String: Any], _ key: String) -> String {
  guard let value = item[key], !(value is NSNull) else { return "" }
  return "\(value)"
}

/// A list of strings of [item], without the empty ones.
private func strings(_ item: [String: Any], _ key: String) -> [String] {
  (item[key] as? [Any] ?? []).compactMap { value in
    value is NSNull ? nil : "\(value)"
  }.filter { !$0.isEmpty }
}

/// The library's own name, from its path.
func libraryTitle(_ path: String, fallback: String) -> String {
  let base = path.split(whereSeparator: { $0 == "/" || $0 == "\\" }).last.map(String.init) ?? ""
  return base.isEmpty ? fallback : base
}

/// One item of the todo widget's list: a section header or a task row.
struct TodoItem: Identifiable {
  let id: Int
  let isSection: Bool
  /// A header's heading, a row's text.
  let text: String
  /// A header's count, recounted over the rows that follow it.
  let count: Int
  /// Whether a header is drawn in the error tone (Overdue).
  let isError: Bool
  /// A row's meta line: priority, due date, repeat, markers.
  let meta: String
}

/// The todo payload (`todo.json`): `{library, rows, total, theme, off}`.
struct TodoPayload {
  let library: String
  let total: Int
  let items: [TodoItem]
  let theme: WidgetTheme?
  let off: WidgetOffNotice?

  init(_ payload: [String: Any]) {
    library = string(payload, "library")
    theme = WidgetTheme(payload["theme"] as? [String: Any])
    off = WidgetOffNotice(payload)
    var parsed: [(isSection: Bool, text: String, isError: Bool, meta: String)] = []
    for entry in payload["rows"] as? [[String: Any]] ?? [] {
      let kind = string(entry, "kind")
      // A kind this build does not draw would be a dead row: skipped.
      guard kind.isEmpty || kind == "row" || kind == "section" else { continue }
      if kind == "section" {
        parsed.append((true, string(entry, "label"), string(entry, "tone") == "error", ""))
      } else {
        parsed.append((false, string(entry, "text"), false, TodoPayload.meta(entry)))
      }
    }
    // A header never promises more rows than follow it (the payload's cap
    // trims the tail).
    var counts = [Int](repeating: 0, count: parsed.count)
    var header: Int?
    for (index, item) in parsed.enumerated() {
      if item.isSection {
        header = index
      } else if let at = header {
        counts[at] += 1
      }
    }
    let built = parsed.enumerated().map { index, item in
      TodoItem(
        id: index, isSection: item.isSection, text: item.text, count: counts[index],
        isError: item.isError, meta: item.meta)
    }
    items = built
    total = payload["total"] as? Int ?? built.filter { !$0.isSection }.count
  }

  /// The meta line of a task row: priority, due date (unless its section
  /// says it), the rule it repeats by, and the `+project @context #tag`
  /// markers, joined by a middle dot.
  static func meta(_ row: [String: Any]) -> String {
    let markers =
      strings(row, "projects").map { "+\($0)" }
      + strings(row, "contexts").map { "@\($0)" }
      + strings(row, "tags").map { "#\($0)" }
    let showDue = row["showDue"] as? Bool ?? true
    let priority = string(row, "priority")
    let due = showDue ? string(row, "due") : ""
    let repeats = string(row, "repeat")
    return [
      priority.isEmpty ? nil : "(\(priority))",
      due.isEmpty ? nil : due,
      repeats.isEmpty ? nil : "↻ \(repeats)",
      markers.isEmpty ? nil : markers.joined(separator: " "),
    ].compactMap { $0 }.joined(separator: " · ")
  }
}

/// One row of the Study widget: a category header or a deck.
struct StudyItem: Identifiable {
  let id: Int
  let isGroup: Bool
  /// A group's category (empty for *No category*), or a deck's name.
  let text: String
  /// A deck's note, library-relative.
  let path: String
  let due: Int
  let new: Int
}

/// The Study payload (`study.json`): `{library, total, rows, theme, off}`.
struct StudyPayload {
  let library: String
  let total: Int
  let items: [StudyItem]
  let theme: WidgetTheme?
  let off: WidgetOffNotice?

  init(_ payload: [String: Any]) {
    library = string(payload, "library")
    theme = WidgetTheme(payload["theme"] as? [String: Any])
    off = WidgetOffNotice(payload)
    var parsed: [StudyItem] = []
    for entry in payload["rows"] as? [[String: Any]] ?? [] {
      switch string(entry, "kind") {
      case "group":
        parsed.append(
          StudyItem(
            id: parsed.count, isGroup: true, text: string(entry, "text"), path: "", due: 0, new: 0))
      case "deck":
        parsed.append(
          StudyItem(
            id: parsed.count, isGroup: false, text: string(entry, "name"),
            path: string(entry, "path"), due: entry["due"] as? Int ?? 0,
            new: entry["new"] as? Int ?? 0))
      default:
        continue
      }
    }
    items = parsed
    total = payload["total"] as? Int ?? parsed.filter { !$0.isGroup }.reduce(0) { $0 + $1.due + $1.new }
  }
}

/// One checklist row of the Note widget.
struct NoteRow: Identifiable {
  let id: Int
  let text: String
  let checked: Bool
  let depth: Int
}

/// The Note payload: `{library, note, title, kind, rows, body, truncated,
/// total, theme, off}` — `kind` is `note` (prose in `body`), `list`
/// (checklist in `rows`) or `missing`.
struct NotePayload {
  let library: String
  let note: String
  let title: String
  let kind: String
  let body: String
  let rows: [NoteRow]
  let truncated: Bool
  let total: Int
  let theme: WidgetTheme?
  let off: WidgetOffNotice?

  init(_ payload: [String: Any]) {
    library = string(payload, "library")
    note = string(payload, "note")
    title = string(payload, "title")
    kind = string(payload, "kind")
    body = string(payload, "body")
    truncated = payload["truncated"] as? Bool ?? false
    theme = WidgetTheme(payload["theme"] as? [String: Any])
    off = WidgetOffNotice(payload)
    let entries = payload["rows"] as? [[String: Any]] ?? []
    rows = entries.enumerated().map { index, entry in
      NoteRow(
        id: index, text: string(entry, "text"), checked: entry["checked"] as? Bool ?? false,
        depth: entry["depth"] as? Int ?? 0)
    }
    total = payload["total"] as? Int ?? entries.count
  }
}
