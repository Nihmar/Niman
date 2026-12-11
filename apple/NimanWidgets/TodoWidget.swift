import SwiftUI
import WidgetKit

/// The open-todos widget (#1495): as Android's `TodoWidgetProvider`, it draws
/// the payload the app pushed — the header names the library and the true
/// open count, the rows show the sections the app sorted them into.
///
/// A tap opens the app on that library's Todo tab. Completing a task from
/// the widget, as Android's rows do, is not here: the toggle edits `todo.txt`
/// with the app's own Dart code, and whether a widget's button can run it
/// (the app's process, or the extension's, where Dart cannot run) is the
/// first thing a device answers (docs/records/apple-platforms.md, *Widgets*).
/// Until then a row opens the app, as that record's fallback says.
struct TodoEntry: TimelineEntry {
  let date: Date
  let library: WidgetLibrary?
  let payload: TodoPayload?
}

struct TodoProvider: AppIntentTimelineProvider {
  typealias Entry = TodoEntry
  typealias Intent = LibraryIntent

  func placeholder(in context: Context) -> TodoEntry {
    TodoEntry(date: Date(), library: nil, payload: nil)
  }

  func snapshot(for configuration: LibraryIntent, in context: Context) async -> TodoEntry {
    entry(for: configuration)
  }

  func timeline(for configuration: LibraryIntent, in context: Context) async -> Timeline<TodoEntry> {
    // The app reloads the timelines when it pushes: nothing to poll for.
    Timeline(entries: [entry(for: configuration)], policy: .never)
  }

  private func entry(for configuration: LibraryIntent) -> TodoEntry {
    let library =
      configuration.library.flatMap { WidgetIndex.library(dir: $0.id) } ?? WidgetIndex.defaultLibrary
    let payload = library.flatMap { WidgetFiles.object("\($0.dir)/todo.json") }.map(TodoPayload.init)
    return TodoEntry(date: Date(), library: library, payload: payload)
  }
}

struct TodoWidgetView: View {
  let entry: TodoEntry
  @Environment(\.widgetFamily) private var family

  var body: some View {
    let palette = WidgetPalette(theme: entry.payload?.theme)
    content(palette)
      .widgetBackground(palette)
      .widgetURL(entry.library.flatMap { WidgetLink.url(kind: "todo", library: $0.path) })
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
        WidgetHeader(title: WidgetText.todoTitleFallback, count: "", palette: palette)
        WidgetEmpty(
          text: entry.library == nil ? WidgetText.noLibraries : WidgetText.todoEmptyLoading,
          palette: palette)
      }
    }
  }

  private func list(library: WidgetLibrary, payload: TodoPayload, palette: WidgetPalette)
    -> some View
  {
    let items = Array(payload.items.prefix(widgetRowLimit(family)))
    return VStack(alignment: .leading, spacing: 4) {
      WidgetHeader(
        title: libraryTitle(payload.library, fallback: library.name),
        count: WidgetText.todoCount(payload.total), palette: palette)
      if items.isEmpty {
        WidgetEmpty(text: WidgetText.todoEmptyNone, palette: palette)
      } else {
        ForEach(items) { item in
          if item.isSection {
            HStack {
              Text(item.text)
                .font(.caption.weight(.semibold))
                .foregroundColor(item.isError ? palette.error : palette.secondary)
                .lineLimit(1)
              Spacer(minLength: 4)
              Text("\(item.count)")
                .font(.caption2)
                .foregroundColor(item.isError ? palette.error : palette.secondary)
            }
            .padding(.top, 2)
          } else {
            VStack(alignment: .leading, spacing: 0) {
              Text(item.text)
                .font(.footnote)
                .foregroundColor(palette.primary)
                .lineLimit(1)
              if !item.meta.isEmpty {
                Text(item.meta)
                  .font(.caption2)
                  .foregroundColor(palette.secondary)
                  .lineLimit(1)
              }
            }
          }
        }
        Spacer(minLength: 0)
      }
    }
  }
}

struct TodoWidget: Widget {
  let kind = "NimanTodoWidget"

  var body: some WidgetConfiguration {
    AppIntentConfiguration(kind: kind, intent: LibraryIntent.self, provider: TodoProvider()) {
      entry in
      TodoWidgetView(entry: entry)
    }
    .configurationDisplayName(WidgetText.todoLabel)
    .description(WidgetText.todoDescription)
    .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
  }
}
