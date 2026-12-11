import SwiftUI
import WidgetKit

#if canImport(UIKit)
  import UIKit
#elseif canImport(AppKit)
  import AppKit
#endif

/// What a tap on a widget asks the app to open (lib/src/widget/widget_target.dart):
/// a `niman://open` URL — in the app's own scheme, the beta's differs —
/// carrying the `kind` (`todo`, `note`, `study`, `features`), the library
/// and, for a note, its library-relative path. The app's scene turns it into
/// the same target the Android widgets send.
enum WidgetLink {
  static func url(kind: String, library: String, note: String? = nil) -> URL? {
    var parts = URLComponents()
    parts.scheme = WidgetFiles.urlScheme
    parts.host = "open"
    var items = [
      URLQueryItem(name: "kind", value: kind),
      URLQueryItem(name: "library", value: library),
    ]
    if let note = note, !note.isEmpty {
      items.append(URLQueryItem(name: "note", value: note))
    }
    parts.queryItems = items
    return parts.url
  }
}

/// The colours a widget draws with: the app's theme when the payload wears
/// one, the system's otherwise.
struct WidgetPalette {
  let theme: WidgetTheme?

  var background: Color { theme?.background ?? WidgetPalette.systemBackground }
  var primary: Color { theme?.primary ?? Color.primary }
  var secondary: Color { theme?.secondary ?? Color.secondary }
  var accent: Color { theme?.accent ?? Color.accentColor }
  var error: Color { theme?.error ?? Color.red }

  private static var systemBackground: Color {
    #if os(iOS)
      return Color(uiColor: .systemBackground)
    #else
      return Color(nsColor: .windowBackgroundColor)
    #endif
  }
}

extension View {
  /// The widget's background, which the system draws behind the whole of it.
  func widgetBackground(_ palette: WidgetPalette) -> some View {
    containerBackground(for: .widget) { palette.background }
  }
}

/// The title row of a widget: what it shows, and a count at its end.
struct WidgetHeader: View {
  let title: String
  let count: String
  let palette: WidgetPalette

  var body: some View {
    HStack(alignment: .firstTextBaseline) {
      Text(title)
        .font(.headline)
        .foregroundColor(palette.primary)
        .lineLimit(1)
      Spacer(minLength: 4)
      Text(count)
        .font(.caption)
        .foregroundColor(palette.secondary)
        .lineLimit(1)
    }
  }
}

/// A line of text where a widget has nothing to list.
struct WidgetEmpty: View {
  let text: String
  let palette: WidgetPalette

  var body: some View {
    Text(text)
      .font(.footnote)
      .foregroundColor(palette.secondary)
      .multilineTextAlignment(.center)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}

/// A widget whose feature is off (#1109): the sentence, and the button that
/// opens Settings → Features in the app.
struct WidgetOffView: View {
  let notice: WidgetOffNotice
  let library: String
  let palette: WidgetPalette

  var body: some View {
    VStack(spacing: 8) {
      Text(notice.text)
        .font(.footnote)
        .foregroundColor(palette.primary)
        .multilineTextAlignment(.center)
      if let url = WidgetLink.url(kind: "features", library: library), !notice.action.isEmpty {
        Link(destination: url) {
          Text(notice.action)
            .font(.footnote.weight(.semibold))
            .foregroundColor(palette.accent)
        }
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}

/// How many rows a widget of [family] has room for.
func widgetRowLimit(_ family: WidgetFamily, header: Bool = true) -> Int {
  switch family {
  case .systemSmall: return header ? 3 : 4
  case .systemMedium: return header ? 3 : 4
  case .systemLarge: return header ? 9 : 10
  default: return 3
  }
}
