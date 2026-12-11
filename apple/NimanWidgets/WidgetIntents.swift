import AppIntents
import WidgetKit

/// A library the widget can read, in the picker (the library's folder under
/// `widgets/` is its identifier). It replaces Android's `WidgetConfigActivity`:
/// the choices are the libraries the app has published data for
/// (WidgetIndex), the library it has open first.
struct LibraryEntity: AppEntity {
  static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Library")
  static let defaultQuery = LibraryQuery()

  let id: String
  let name: String

  var displayRepresentation: DisplayRepresentation {
    DisplayRepresentation(title: "\(name)")
  }

  init(id: String, name: String) {
    self.id = id
    self.name = name
  }

  init(library: WidgetLibrary) {
    self.init(id: library.dir, name: library.name)
  }
}

struct LibraryQuery: EntityQuery {
  func entities(for identifiers: [String]) async throws -> [LibraryEntity] {
    WidgetIndex.libraries()
      .filter { identifiers.contains($0.dir) }
      .map { LibraryEntity(library: $0) }
  }

  func suggestedEntities() async throws -> [LibraryEntity] {
    WidgetIndex.libraries().map { LibraryEntity(library: $0) }
  }

  func defaultResult() async -> LibraryEntity? {
    WidgetIndex.defaultLibrary.map { LibraryEntity(library: $0) }
  }
}

/// A note the Note widget can show: the app publishes the pinned and the
/// recent notes of a library (the widget cannot search a library itself).
struct NoteEntity: AppEntity {
  static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Note")
  static let defaultQuery = NoteQuery()

  let id: String
  let title: String
  let library: String

  var displayRepresentation: DisplayRepresentation {
    DisplayRepresentation(title: "\(title)", subtitle: "\(library)")
  }

  init(id: String, title: String, library: String) {
    self.id = id
    self.title = title
    self.library = library
  }

  init(note: WidgetNote) {
    self.init(id: note.id, title: note.title, library: note.library.name)
  }
}

struct NoteQuery: EntityQuery {
  func entities(for identifiers: [String]) async throws -> [NoteEntity] {
    WidgetIndex.notes()
      .filter { identifiers.contains($0.id) }
      .map { NoteEntity(note: $0) }
  }

  func suggestedEntities() async throws -> [NoteEntity] {
    WidgetIndex.notes().map { NoteEntity(note: $0) }
  }

  func defaultResult() async -> NoteEntity? {
    WidgetIndex.notes().first.map { NoteEntity(note: $0) }
  }
}

/// The configuration of the Todos and Study widgets: which library.
struct LibraryIntent: WidgetConfigurationIntent {
  static let title: LocalizedStringResource = "Library"
  static let description = IntentDescription("Choose the library the widget shows.")

  @Parameter(title: "Library")
  var library: LibraryEntity?
}

/// The configuration of the Note widget: which note.
struct NoteIntent: WidgetConfigurationIntent {
  static let title: LocalizedStringResource = "Note"
  static let description = IntentDescription("Choose the note the widget shows.")

  @Parameter(title: "Note")
  var note: NoteEntity?
}
