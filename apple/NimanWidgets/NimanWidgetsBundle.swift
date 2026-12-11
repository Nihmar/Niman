import SwiftUI
import WidgetKit

/// Niman's home-screen widgets on iOS and macOS (#1495): Todos, Note and
/// Study, drawn from what the app publishes in the App Group (WidgetFiles).
@main
struct NimanWidgetsBundle: WidgetBundle {
  var body: some Widget {
    TodoWidget()
    NoteWidget()
    StudyWidget()
  }
}
