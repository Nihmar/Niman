import 'package:drift/drift.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/core/theme.dart';
import 'package:niman/src/db/app_database.dart';

/// Which editor a library writes in (T-WYS-03, default source).
enum EditorKind {
  /// The Markdown source, markers shown (the surface's `source` mode).
  source,

  /// The note drawn as it reads (the surface's `live` mode).
  wysiwyg,
}

/// What the library tree is ordered by (#726).
enum TreeOrder {
  /// The row's name.
  name,

  /// When the file last changed.
  modified,

  /// When the file was created. Where the file system keeps no creation
  /// time — on Linux and macOS through `dart:io` there is none — the
  /// index records the modification time instead, so this order reads as
  /// the one above.
  created,

  /// The file's size in bytes; a folder's is 0.
  size,
}

/// The library tree sort order (T-UI-03, #726): the field, and the way.
///
/// One value holds both, and its name is what the device stores — the two
/// name values have read back the same since the setting exists, and the
/// orders added later join them.
enum TreeSort {
  /// Name ascending (default).
  nameAsc(TreeOrder.name, descending: false),

  /// Name descending.
  nameDesc(TreeOrder.name, descending: true),

  /// Last modified, oldest first.
  modifiedAsc(TreeOrder.modified, descending: false),

  /// Last modified, newest first.
  modifiedDesc(TreeOrder.modified, descending: true),

  /// Date created, oldest first.
  createdAsc(TreeOrder.created, descending: false),

  /// Date created, newest first.
  createdDesc(TreeOrder.created, descending: true),

  /// Size, smallest first.
  sizeAsc(TreeOrder.size, descending: false),

  /// Size, largest first.
  sizeDesc(TreeOrder.size, descending: true);

  new(this.order, {required this.descending});

  /// The field this order sorts by.
  final TreeOrder order;

  /// Whether the field runs backwards (Z-A, newest first, largest first).
  final bool descending;

  /// [order] in the given direction.
  static TreeSort of(TreeOrder order, {required bool descending}) =>
      TreeSort.values.firstWhere(
        (sort) => sort.order == order && sort.descending == descending,
      );

  /// The same order, the other way round.
  TreeSort get flipped => of(order, descending: !descending);

  /// Whether a note's contents moving — a save's new size and time — can
  /// move its row: the field orders read those, the name orders do not
  /// (#751).
  bool get contentMovesRows => order != TreeOrder.name;
}

/// How the Files pane shows a folder (#727): the tree, or a grid of the
/// folder's own children.
///
/// Kept on the device (`LibraryConfig.deviceKeys`): the room a screen has
/// — and the pointer it has it with — is the screen's own answer.
enum TreeView {
  /// The flattened tree (the default).
  list,

  /// The folder's children as tiles.
  grid,
}

/// The link format the editor's link button inserts.
enum LinkType {
  /// A wikilink `[[…]]` (the default).
  wikilink,

  /// A markdown link `[…](…)`.
  markdown,
}

/// What a rename or a move does to the links that point at what moved
/// (#848).
///
/// Only the rewrite of those links is meant: the history, the reading
/// positions, the settings and the Home keep following the move whatever
/// this says.
enum LinkUpdate {
  /// Every note linking to what moved is rewritten (the default).
  automatic,

  /// One question per move, naming how many notes would change; the links
  /// are rewritten when it is accepted and left as written when it is not.
  ask,

  /// The links are left as written, a dead one showing as dead.
  never,
}

/// Where an export's save dialog opens (#1286): a library's own choice,
/// kept in its `settings.json`, so it is the same on every device the
/// library is opened on.
enum ExportFolder {
  /// Wherever the system opens it: the home folder on Linux, the last one
  /// used elsewhere. What an export did before there was a choice.
  system,

  /// The library's own folder.
  library;

  /// The choice with this [name]; anything unknown is [system].
  static ExportFolder fromName(Object? name) {
    for (final folder in values) {
      if (folder.name == name) return folder;
    }
    return system;
  }
}

/// The face the source editor is set in (issue #259).
///
/// The source is read as *text* — its markers, its indents, its columns —
/// and a proportional face makes the columns drift, so the editor ships in
/// the monospace face it always had. A writer who prefers a proportional
/// face for prose, or a different mono one, may choose one all the same; the
/// read view and `live` keep the note's own face either way.
enum SourceFont {
  /// The platform's monospace, with the legacy fallbacks (the default).
  monospace,

  /// The note's own, proportional face.
  sansSerif,

  /// The platform's serif.
  serif;

  /// The font with this [name]; anything unknown is [monospace], the shipped
  /// face — an unreadable value leaves the editor as it was.
  static SourceFont fromName(Object? name) {
    for (final font in values) {
      if (font.name == name) return font;
    }
    return monospace;
  }

  /// The `fontFamily` the source editor is set in, or null for the note's
  /// own, proportional face — the theme's, which the read view uses too.
  String? get family => switch (this) {
    SourceFont.monospace => 'monospace',
    SourceFont.sansSerif => null,
    SourceFont.serif => 'serif',
  };

  /// The faces to fall back to where the alias above does not resolve.
  ///
  /// The same list the legacy editor carried for monospace; the serif face
  /// gets the ones the platforms actually ship.
  List<String>? get fallback => switch (this) {
    SourceFont.monospace => const [
      'Consolas',
      'DejaVu Sans Mono',
      'Roboto Mono',
    ],
    SourceFont.sansSerif => null,
    SourceFont.serif => const ['DejaVu Serif', 'Georgia', 'Times New Roman'],
  };
}

/// The room the wide shell needs: from this width the rail, the tree and
/// the note can share the screen (spec: at 600 dp and up). Below it the
/// phone layout, where the tree and the note are two full-screen panes.
///
/// It is a layout floor, not a device class (#849): a phone turned to
/// landscape is wider than this and is still a phone. A reader asking
/// "which chrome" (the rail or the bottom bar, a sheet or a dialog) asks
/// `isWideShell`; one asking "is there room for this row" asks the width
/// against this.
///
/// It used to be named for the editor|preview split, which landed here
/// and is gone.
const double wideBreakpoint = 600;

/// The default folder (library-relative) of the list notes (T-TK-06).
const String defaultListFolder = 'Lists';

/// The default folder (library-relative) holding the note templates
/// (T-M4-05).
const String defaultTemplateFolder = 'Templates';

/// The default folder (library-relative) holding the attachments: images
/// copied in by the editor and voice-note clips alike (issue #56).
const String defaultAttachmentsFolder = 'assets';

/// The default folder (library-relative) where the notes annotating a PDF
/// or a book are made (#284).
const String defaultAnnotationsFolder = 'Annotations';

/// The default folder (library-relative) a web page or a quote captured
/// as a new note goes in: a folder of its own, not the one the tree has
/// selected, which can be the attachments folder.
const String defaultCaptureFolder = 'Clippings';

/// Where new projects are made, unless the library says otherwise (#1590).
const String defaultProjectsFolder = 'Projects';

/// The colour a passage is highlighted in until another is chosen (#626).
const String defaultHighlightColour = 'yellow';

/// Global app settings, a single row (id 1).
final class AppSettingsRepo {
  /// Creates the repo over the given [AppDatabase].
  new(this._db);

  final AppDatabase _db;

  /// The last opened library root, or null.
  Future<String?> lastLibraryPath() async {
    final rows = await _db.select(_db.appSettings).get();
    return rows.isEmpty ? null : rows.first.libraryPath;
  }

  /// Persists `path` as the last opened library root.
  Future<void> setLastLibraryPath(String? path) async {
    await _ensureRow();
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(libraryPath: Value(path)),
    );
  }

  /// Whether the debug log buffer records events (default true).
  Future<bool> debugLogsEnabled() async {
    final rows = await _db.select(_db.appSettings).get();
    return rows.isEmpty || rows.first.debugLogsEnabled;
  }

  /// Persists the debug log recording toggle.
  Future<void> setDebugLogsEnabled({required bool enabled}) async {
    await _ensureRow();
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(debugLogsEnabled: Value(enabled)),
    );
  }

  /// Whether the app checks GitHub Releases for updates (issue #81,
  /// default false). The manual check in Settings works regardless.
  Future<bool> autoUpdateEnabled() async {
    final rows = await _db.select(_db.appSettings).get();
    return rows.isNotEmpty && rows.first.autoUpdateEnabled;
  }

  /// Persists the auto-update toggle.
  Future<void> setAutoUpdateEnabled({required bool enabled}) async {
    await _ensureRow();
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(autoUpdateEnabled: Value(enabled)),
    );
  }

  /// Whether the window's × hides Niman to the tray (#209, default on).
  Future<bool> closeToTray() async {
    final rows = await _db.select(_db.appSettings).get();
    return rows.isEmpty || rows.first.closeToTray;
  }

  /// Persists the close-to-tray choice.
  Future<void> setCloseToTray({required bool enabled}) async {
    await _ensureRow();
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(closeToTray: Value(enabled)),
    );
  }

  /// Whether Niman is kept open in the background, on Android (default off).
  Future<bool> keepOpen() async {
    final rows = await _db.select(_db.appSettings).get();
    return rows.isNotEmpty && rows.first.keepOpen;
  }

  /// Persists the keep-open choice.
  Future<void> setKeepOpen({required bool enabled}) async {
    await _ensureRow();
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(keepOpen: Value(enabled)),
    );
  }

  /// The name of the paper a PDF export is printed on (#1285): `a4` until
  /// another is picked.
  Future<String> pdfPaper() async {
    final rows = await _db.select(_db.appSettings).get();
    return rows.isEmpty ? 'a4' : rows.first.pdfPaper;
  }

  /// Persists the PDF export's paper, by its name.
  Future<void> setPdfPaper(String name) async {
    await _ensureRow();
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(pdfPaper: Value(name)),
    );
  }

  /// The last update-check time, or null before the first check (issue
  /// #81).
  Future<DateTime?> lastUpdateCheck() async {
    final rows = await _db.select(_db.appSettings).get();
    if (rows.isEmpty) return null;
    final ms = rows.first.lastUpdateCheckMs;
    return ms == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
  }

  /// Persists the last update-check time.
  Future<void> setLastUpdateCheck(DateTime time) async {
    await _ensureRow();
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(
        lastUpdateCheckMs: Value(time.millisecondsSinceEpoch),
      ),
    );
  }

  /// The stored UI language id (`system`, `en` or `it`).
  Future<AppLanguage> language() async {
    final rows = await _db.select(_db.appSettings).get();
    return rows.isEmpty
        ? AppLanguage.system
        : AppLanguage.fromId(rows.first.language);
  }

  /// Persists the UI language.
  Future<void> setLanguage(AppLanguage language) async {
    await _ensureRow();
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(language: Value(language.id)),
    );
  }

  /// The stored brightness choice (T-M6-05).
  Future<AppBrightness> themeBrightness() async {
    final rows = await _db.select(_db.appSettings).get();
    return rows.isEmpty
        ? AppBrightness.system
        : AppBrightness.fromId(rows.first.themeBrightness);
  }

  /// Persists the brightness choice.
  Future<void> setThemeBrightness(AppBrightness brightness) async {
    await _ensureRow();
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(themeBrightness: Value(brightness.id)),
    );
  }

  /// The stored theme (T-M6-05); a fresh install wears Niman's own
  /// colors. The value is an id: a shipped palette's, or `custom:<id>`
  /// for a theme of the user's own (issue #269).
  Future<String> themeId() async {
    final rows = await _db.select(_db.appSettings).get();
    return rows.isEmpty ? AppPalette.niman.id : rows.first.themePalette;
  }

  /// Persists the theme id.
  Future<void> setThemeId(String id) async {
    await _ensureRow();
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(themePalette: Value(id)),
    );
  }

  /// The app version whose changelog was last seen (issue #80), or null
  /// on a fresh install — which is what keeps the update dialog off on
  /// the first launch.
  Future<String?> changelogSeenVersion() async {
    final rows = await _db.select(_db.appSettings).get();
    return rows.isEmpty ? null : rows.first.changelogSeenVersion;
  }

  /// Persists [version] as the one the user has now seen.
  Future<void> setChangelogSeenVersion(String version) async {
    await _ensureRow();
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(changelogSeenVersion: Value(version)),
    );
  }

  /// The keyboard shortcuts the user changed (#159), or null for none.
  Future<String?> keyMap() async {
    final rows = await _db.select(_db.appSettings).get();
    return rows.isEmpty ? null : rows.first.keyMap;
  }

  /// Keeps [json] as the changed shortcuts.
  Future<void> setKeyMap(String json) async {
    await _ensureRow();
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(keyMap: Value(json)),
    );
  }

  /// The commands pinned in the palette (#208), or null for none.
  Future<String?> pinnedCommands() async {
    final rows = await _db.select(_db.appSettings).get();
    return rows.isEmpty ? null : rows.first.pinnedCommands;
  }

  /// Keeps [json] as the pinned commands.
  Future<void> setPinnedCommands(String json) async {
    await _ensureRow();
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(pinnedCommands: Value(json)),
    );
  }

  /// The holiday decorations' choices, or null for none made.
  Future<String?> holidays() async {
    final rows = await _db.select(_db.appSettings).get();
    return rows.isEmpty ? null : rows.first.holidays;
  }

  /// Keeps [json] as the holiday decorations' choices.
  Future<void> setHolidays(String json) async {
    await _ensureRow();
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(holidays: Value(json)),
    );
  }

  /// The first-run state in one read (#266): whether the welcome deck was
  /// seen, the Markdown answer text (`none`/`some`/`fluent`, null while
  /// never asked), whether the tour was seen, where it stopped, and
  /// whether the welcome asked for it once a library is open.
  ///
  /// An install that upgrades into v31 reads `seen: true` — the migration
  /// writes it — so a library the user already has never gets a welcome.
  Future<
    ({
      bool deckSeen,
      String? experience,
      bool tourSeen,
      int tourStep,
      bool tourOffer,
    })
  >
  firstRun() async {
    final rows = await _db.select(_db.appSettings).get();
    if (rows.isEmpty) {
      return (
        deckSeen: false,
        experience: null,
        tourSeen: false,
        tourStep: 0,
        tourOffer: false,
      );
    }
    final row = rows.first;
    return (
      deckSeen: row.welcomeSeen,
      experience: row.markdownExperience,
      tourSeen: row.tourSeen,
      tourStep: row.tourStep,
      tourOffer: row.tourOffer,
    );
  }

  /// Marks the welcome deck as seen (finished or skipped).
  Future<void> setWelcomeSeen({required bool seen}) async {
    await _ensureRow();
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(welcomeSeen: Value(seen)),
    );
  }

  /// Keeps the Markdown answer, or clears it with null.
  Future<void> setMarkdownExperience(String? experience) async {
    await _ensureRow();
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(markdownExperience: Value(experience)),
    );
  }

  /// Marks the guided tour as seen (finished or dismissed).
  Future<void> setTourSeen({required bool seen}) async {
    await _ensureRow();
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(tourSeen: Value(seen)),
    );
  }

  /// Where the tour stopped, for *Take the tour*.
  Future<void> setTourStep(int step) async {
    await _ensureRow();
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(tourStep: Value(step)),
    );
  }

  /// Whether the welcome asked for the tour once a library is open.
  Future<void> setTourOffer({required bool offer}) async {
    await _ensureRow();
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(tourOffer: Value(offer)),
    );
  }

  Future<void> _ensureRow() async {
    final rows = await _db.select(_db.appSettings).get();
    if (rows.isNotEmpty) {
      return;
    }
    await _db
        .into(_db.appSettings)
        .insert(
          AppSettingsCompanion.insert(
            id: const Value(1),
            libraryPath: const Value(null),
          ),
        );
  }
}
