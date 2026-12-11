import Foundation

/// The sentences the widgets draw themselves (#1495): English and Italian,
/// as the Android providers hold them (`values/widget_strings.xml`,
/// `values-it/`). The widgets run with no Dart engine, so their words cannot
/// come from the app's `ui/strings/`; what a payload carries in the app's
/// language (section headings, the off sentence) is drawn as it came.
///
/// The language is the system's, as on Android: Italian when the device is,
/// English otherwise.
enum WidgetText {
  private static var italian: Bool {
    (Locale.preferredLanguages.first ?? "en").hasPrefix("it")
  }

  private static func pick(_ english: String, _ italian: String) -> String {
    self.italian ? italian : english
  }

  // The picker.
  static var todoLabel: String { pick("Niman Todos", "Niman Attività") }
  static var noteLabel: String { pick("Niman Note", "Niman Nota") }
  static var studyLabel: String { pick("Niman Study", "Niman Studio") }
  static var todoDescription: String {
    pick("The open tasks of a library, due soonest first.", "Le attività aperte di una libreria, prima le più vicine.")
  }
  static var noteDescription: String {
    pick("A note: its text, or its checklist.", "Una nota: il testo, o la lista di controllo.")
  }
  static var studyDescription: String {
    pick("The flashcard decks with cards to study today.", "I mazzi di schede da studiare oggi.")
  }
  static var libraryParameter: String { pick("Library", "Libreria") }
  static var noteParameter: String { pick("Note", "Nota") }

  // The todo widget.
  static var todoTitleFallback: String { pick("Todos", "Attività") }
  static func todoCount(_ count: Int) -> String {
    pick("\(count) open", "\(count) aperte")
  }
  static var todoEmptyLoading: String {
    pick("Open Niman to load todos", "Apri Niman per caricare le attività")
  }
  static var todoEmptyNone: String { pick("No open tasks", "Nessuna attività aperta") }

  // The Study widget.
  static var studyTitleFallback: String { pick("Study", "Studio") }
  static func studyCount(_ count: Int) -> String {
    pick("\(count) today", "\(count) oggi")
  }
  static func studyRow(due: Int, new: Int) -> String {
    pick("\(due) due · \(new) new", "\(due) da ripassare · \(new) nuove")
  }
  static var studyNoCategory: String { pick("No category", "Senza categoria") }
  static var studyEmptyLoading: String {
    pick("Open Niman to count the decks", "Apri Niman per contare i mazzi")
  }
  static var studyEmptyNone: String { pick("Nothing to study today", "Niente da studiare oggi") }

  // The Note widget.
  static var noteTitleFallback: String { pick("Note", "Nota") }
  static var noteEmptyLoading: String {
    pick("Open Niman to load — or choose a note first", "Apri Niman per caricare — o scegli prima una nota")
  }
  static var noteEmptyNone: String { pick("No items", "Nessun elemento") }
  static var noteMissing: String { pick("Note not found", "Nota non trovata") }
  static var noteEmpty: String { pick("Empty note", "Nota vuota") }

  /// A widget that has not been told which library to show.
  static var noLibraries: String {
    pick(
      "No libraries yet. Open Niman and open a library.",
      "Nessuna libreria. Apri Niman e apri una libreria.")
  }
}
