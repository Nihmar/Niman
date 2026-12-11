import SwiftUI
import WidgetKit

/// The Study widget (#1495, #533): the flashcard decks with cards to study
/// today, grouped by category, as Android's `StudyWidgetProvider` draws
/// them. A deck opens its note in the app, the rest of the widget opens
/// Study.
struct StudyEntry: TimelineEntry {
  let date: Date
  let library: WidgetLibrary?
  let payload: StudyPayload?
}

struct StudyProvider: AppIntentTimelineProvider {
  typealias Entry = StudyEntry
  typealias Intent = LibraryIntent

  func placeholder(in context: Context) -> StudyEntry {
    StudyEntry(date: Date(), library: nil, payload: nil)
  }

  func snapshot(for configuration: LibraryIntent, in context: Context) async -> StudyEntry {
    entry(for: configuration)
  }

  func timeline(for configuration: LibraryIntent, in context: Context) async -> Timeline<StudyEntry> {
    Timeline(entries: [entry(for: configuration)], policy: .never)
  }

  private func entry(for configuration: LibraryIntent) -> StudyEntry {
    let library =
      configuration.library.flatMap { WidgetIndex.library(dir: $0.id) } ?? WidgetIndex.defaultLibrary
    let payload = library.flatMap { WidgetFiles.object("\($0.dir)/study.json") }.map(StudyPayload.init)
    return StudyEntry(date: Date(), library: library, payload: payload)
  }
}

struct StudyWidgetView: View {
  let entry: StudyEntry
  @Environment(\.widgetFamily) private var family

  var body: some View {
    let palette = WidgetPalette(theme: entry.payload?.theme)
    content(palette)
      .widgetBackground(palette)
      .widgetURL(entry.library.flatMap { WidgetLink.url(kind: "study", library: $0.path) })
  }

  @ViewBuilder
  private func content(_ palette: WidgetPalette) -> some View {
    if let library = entry.library, let payload = entry.payload {
      if let off = payload.off {
        WidgetOffView(notice: off, library: library.path, palette: palette)
      } else {
        list(library: library, payload: payload, palette: palette)
      }
    } else {
      VStack(alignment: .leading, spacing: 6) {
        WidgetHeader(title: WidgetText.studyTitleFallback, count: "", palette: palette)
        WidgetEmpty(
          text: entry.library == nil ? WidgetText.noLibraries : WidgetText.studyEmptyLoading,
          palette: palette)
      }
    }
  }

  private func list(library: WidgetLibrary, payload: StudyPayload, palette: WidgetPalette)
    -> some View
  {
    let items = Array(payload.items.prefix(widgetRowLimit(family)))
    return VStack(alignment: .leading, spacing: 4) {
      WidgetHeader(
        title: libraryTitle(payload.library, fallback: library.name),
        count: WidgetText.studyCount(payload.total), palette: palette)
      if items.isEmpty {
        WidgetEmpty(text: WidgetText.studyEmptyNone, palette: palette)
      } else {
        ForEach(items) { item in
          if item.isGroup {
            Text(item.text.isEmpty ? WidgetText.studyNoCategory : item.text)
              .font(.caption.weight(.semibold))
              .foregroundColor(palette.secondary)
              .lineLimit(1)
              .padding(.top, 2)
          } else {
            deck(item, library: library, palette: palette)
          }
        }
        Spacer(minLength: 0)
      }
    }
  }

  @ViewBuilder
  private func deck(_ item: StudyItem, library: WidgetLibrary, palette: WidgetPalette)
    -> some View
  {
    let row = VStack(alignment: .leading, spacing: 0) {
      Text(item.text)
        .font(.footnote)
        .foregroundColor(palette.primary)
        .lineLimit(1)
      Text(WidgetText.studyRow(due: item.due, new: item.new))
        .font(.caption2)
        .foregroundColor(palette.secondary)
        .lineLimit(1)
    }
    if let url = WidgetLink.url(kind: "note", library: library.path, note: item.path),
      !item.path.isEmpty
    {
      Link(destination: url) { row }
    } else {
      row
    }
  }
}

struct StudyWidget: Widget {
  let kind = "NimanStudyWidget"

  var body: some WidgetConfiguration {
    AppIntentConfiguration(kind: kind, intent: LibraryIntent.self, provider: StudyProvider()) {
      entry in
      StudyWidgetView(entry: entry)
    }
    .configurationDisplayName(WidgetText.studyLabel)
    .description(WidgetText.studyDescription)
    .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
  }
}
