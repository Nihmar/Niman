import SwiftUI
import WidgetKit

/// The Note widget (#1495): a note the person chose, as Android's
/// `NoteWidgetProvider` draws it — its text for a plain note, its checklist
/// for a list note, a sentence for a note that has gone. The checklist's rows
/// are not interactive here, as the Todos widget's are not (see
/// `TodoWidget.swift`); a tap opens the note in the app.
struct NoteEntry: TimelineEntry {
  let date: Date
  let note: WidgetNote?
  let payload: NotePayload?
}

struct NoteProvider: AppIntentTimelineProvider {
  typealias Entry = NoteEntry
  typealias Intent = NoteIntent

  func placeholder(in context: Context) -> NoteEntry {
    NoteEntry(date: Date(), note: nil, payload: nil)
  }

  func snapshot(for configuration: NoteIntent, in context: Context) async -> NoteEntry {
    entry(for: configuration)
  }

  func timeline(for configuration: NoteIntent, in context: Context) async -> Timeline<NoteEntry> {
    // Said whenever a widget is set or drawn again: the app keeps the notes
    // the widgets are set to published (ConfiguredNotes).
    await ConfiguredNotes.record()
    return Timeline(entries: [entry(for: configuration)], policy: .never)
  }

  private func entry(for configuration: NoteIntent) -> NoteEntry {
    let note =
      configuration.note.flatMap { WidgetIndex.note(id: $0.id) } ?? WidgetIndex.notes().first
    let payload = note.flatMap { WidgetFiles.object("\($0.library.dir)/\($0.file)") }
      .map(NotePayload.init)
    return NoteEntry(date: Date(), note: note, payload: payload)
  }
}

/// The notes the Note widgets on a screen are set to.
///
/// The app publishes the pinned and the recent notes for the picker; a widget
/// set to a note that has since dropped out of them would go blank. Only this
/// extension can read its widgets' configurations (the app cannot decode an
/// intent that is not its own), so it writes the notes down
/// (`configured-notes.json`) and the app publishes them too.
enum ConfiguredNotes {
  static func record() async {
    // The completion-handler form: the async `currentConfigurations()` is
    // iOS 18 / macOS 15, past the deployment targets (iOS 17, macOS 14).
    let infos: [WidgetInfo] = await withCheckedContinuation { done in
      WidgetCenter.shared.getCurrentConfigurations { result in
        done.resume(returning: (try? result.get()) ?? [])
      }
    }
    var ids: [String] = []
    for info in infos where info.kind == "NimanNoteWidget" {
      if let id = info.widgetConfigurationIntent(of: NoteIntent.self)?.note?.id {
        ids.append(id)
      }
    }
    WidgetFiles.write(["notes": ids], to: "configured-notes.json")
  }
}

struct NoteWidgetView: View {
  let entry: NoteEntry
  @Environment(\.widgetFamily) private var family

  var body: some View {
    let palette = WidgetPalette(theme: entry.payload?.theme)
    content(palette)
      .widgetBackground(palette)
      .widgetURL(
        entry.note.flatMap {
          WidgetLink.url(kind: "note", library: $0.library.path, note: $0.path)
        })
  }

  @ViewBuilder
  private func content(_ palette: WidgetPalette) -> some View {
    if let note = entry.note, let payload = entry.payload {
      if let off = payload.off {
        WidgetOffView(notice: off, library: note.library.path, palette: palette)
      } else {
        VStack(alignment: .leading, spacing: 4) {
          WidgetHeader(
            title: payload.title.isEmpty ? WidgetText.noteTitleFallback : payload.title,
            count: payload.kind == "list" ? "\(payload.total)" : "", palette: palette)
          noteBody(payload, palette: palette)
        }
      }
    } else {
      VStack(alignment: .leading, spacing: 6) {
        WidgetHeader(title: WidgetText.noteTitleFallback, count: "", palette: palette)
        WidgetEmpty(
          text: WidgetText.noteEmptyLoading, palette: palette)
      }
    }
  }

  @ViewBuilder
  private func noteBody(_ payload: NotePayload, palette: WidgetPalette) -> some View {
    switch payload.kind {
    case "missing":
      WidgetEmpty(text: WidgetText.noteMissing, palette: palette)
    case "list":
      let rows = Array(payload.rows.prefix(widgetRowLimit(family, header: true)))
      if rows.isEmpty {
        WidgetEmpty(text: WidgetText.noteEmptyNone, palette: palette)
      } else {
        ForEach(rows) { row in
          HStack(alignment: .firstTextBaseline, spacing: 6) {
            Image(systemName: row.checked ? "checkmark.circle" : "circle")
              .font(.caption)
              .foregroundColor(row.checked ? palette.secondary : palette.accent)
            Text(row.text)
              .font(.footnote)
              .foregroundColor(row.checked ? palette.secondary : palette.primary)
              .strikethrough(row.checked)
              .lineLimit(1)
          }
          .padding(.leading, CGFloat(min(row.depth, 3)) * 12)
        }
        Spacer(minLength: 0)
      }
    default:
      if payload.body.isEmpty {
        WidgetEmpty(text: WidgetText.noteEmpty, palette: palette)
      } else {
        Text(payload.body)
          .font(.footnote)
          .foregroundColor(palette.primary)
          .lineLimit(family == .systemLarge ? 20 : 6)
        Spacer(minLength: 0)
      }
    }
  }
}

struct NoteWidget: Widget {
  let kind = "NimanNoteWidget"

  var body: some WidgetConfiguration {
    AppIntentConfiguration(kind: kind, intent: NoteIntent.self, provider: NoteProvider()) {
      entry in
      NoteWidgetView(entry: entry)
    }
    .configurationDisplayName(WidgetText.noteLabel)
    .description(WidgetText.noteDescription)
    .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
  }
}
