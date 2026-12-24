import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:niman/src/db/sqlite_cause.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

part 'app_database.g.dart';

/// The connection setup the app settings database opens with: a busy
/// timeout, and WAL (a reader does not block the writer).
///
/// Both are what the migration's waiting leans on ([AppDatabase._migrating]):
/// the busy timeout for sqlite's own retries inside a lock attempt, WAL so
/// a connection that only reads is never held up by the migration.
void appDatabaseSetup(Database db) {
  db
    ..execute('PRAGMA busy_timeout = 5000')
    ..execute('PRAGMA journal_mode = WAL');
}

/// Global app settings; a single row (id 1).
class AppSettings extends Table {
  /// Row id; always 1.
  IntColumn get id => integer()();

  /// Last opened library root, used to resume the library on startup;
  /// null until a library has been opened.
  TextColumn get libraryPath => text().named('library_path').nullable()();

  /// Whether the in-app debug log buffer records events (default true).
  BoolColumn get debugLogsEnabled =>
      boolean().named('debug_logs_enabled').withDefault(const Constant(true))();

  /// Whether the app checks GitHub Releases for updates (issue #81).
  ///
  /// Off by default: the user opts into the launch + six-hourly check.
  /// The manual "Check for updates" row in Settings works regardless.
  BoolColumn get autoUpdateEnabled => boolean()
      .named('auto_update_enabled')
      .withDefault(const Constant(false))();

  /// Whether the window's × hides Niman to the tray and leaves it
  /// running (#209), instead of quitting.
  ///
  /// On by default on the desktops: the desktop reminders need the
  /// process alive to fire, and the tray icon is how you get the window
  /// back. The tray's Quit, and the × with this off, quit for real.
  BoolColumn get closeToTray =>
      boolean().named('close_to_tray').withDefault(const Constant(true))();

  /// Last update-check time, milliseconds since epoch; null until the
  /// first check runs (issue #81).
  IntColumn get lastUpdateCheckMs =>
      integer().named('last_update_check_ms').nullable()();

  /// The UI language: `system` (follow the OS, the default), `en` or
  /// `it`.
  TextColumn get language => text().withDefault(const Constant('system'))();

  /// How bright the app is: `system` (follow the device, the default),
  /// `day` or `night` (T-M6-05).
  ///
  /// App-wide, like the language and unlike the two text sizes: the
  /// screen is the screen whichever library is open on it.
  TextColumn get themeBrightness =>
      text().named('theme_brightness').withDefault(const Constant('system'))();

  /// The palette: `niman` (the app's own colors, and what a fresh install
  /// wears), `system` (the device's own colors), `catppuccin`,
  /// `solarized`, `gruvbox` or `sepia`.
  TextColumn get themePalette =>
      text().named('theme_palette').withDefault(const Constant('niman'))();

  /// The settings waiting to reach the libraries they belong to: the
  /// dropped `library_settings` rows (T-ML-02) and the editor settings
  /// that used to be one value for every library (T-ML-10).
  ///
  /// A JSON object keyed by absolute library path; empty (`''`) once
  /// every one of them has been opened at least once, and on any install
  /// that never had the table. It exists because the two events cannot be
  /// made to coincide: the table is dropped when the database migrates,
  /// which on Android happens at startup, while the library folder is
  /// only writable later, after the storage permission — and a library on
  /// a disconnected drive may not be writable for weeks.
  TextColumn get legacyLibrarySettings =>
      text().named('legacy_library_settings').withDefault(const Constant(''))();

  /// The app version whose changelog the user last saw (issue #80);
  /// null until the first launch has written it, which is what turns the
  /// update dialog off on a fresh install.
  TextColumn get changelogSeenVersion =>
      text().named('changelog_seen_version').nullable()();

  /// The keyboard shortcuts the user changed (#159), as `KeyMap.toJson`
  /// writes them; null while none was. The device's, never a library's:
  /// a shortcut belongs to the keyboard.
  TextColumn get keyMap => text().named('key_map').nullable()();

  /// The commands pinned in the palette (#208), as a JSON array of their
  /// names, in pinning order; null while none was. The device's, like the
  /// key map: a pin is about how this machine is used.
  TextColumn get pinnedCommands => text().named('pinned_commands').nullable()();

  /// Whether the first-run welcome deck was finished or skipped (#266).
  ///
  /// Fresh installs only: the v31 migration marks every row that exists
  /// when a database upgrades into it, because an install that has
  /// opened Niman already has a library and a way of writing and is not
  /// welcomed twice. A row written later still starts unseen.
  BoolColumn get welcomeSeen =>
      boolean().named('welcome_seen').withDefault(const Constant(false))();

  /// The welcome's Markdown answer (`none`, `some`, `fluent`), or null
  /// while it was never asked. It seeds the editors of a library the
  /// first time this device opens it (#266).
  TextColumn get markdownExperience =>
      text().named('markdown_experience').nullable()();

  /// Whether the guided tour was finished or dismissed (#266).
  BoolColumn get tourSeen =>
      boolean().named('tour_seen').withDefault(const Constant(false))();

  /// Where the tour stopped, for *Take the tour*; 0 is its start.
  IntColumn get tourStep =>
      integer().named('tour_step').withDefault(const Constant(0))();

  /// The welcome's "show me around" choice (#266), read once a library is
  /// open: the tour needs a shell to point at.
  BoolColumn get tourOffer =>
      boolean().named('tour_offer').withDefault(const Constant(false))();

  /// The paper a PDF export is printed on (#1285): a `PaperSize` name,
  /// A4 by default. App-wide: the printer is the machine's, not a
  /// library's.
  TextColumn get pdfPaper =>
      text().named('pdf_paper').withDefault(const Constant('a4'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One placed home-screen widget instance (issue 6).
///
/// App-side on purpose, like [KnownLibraries]: forgetting a library drops
/// the rows that pointed at it, and the folder itself never holds widget
/// state. Each Android `appWidgetId` gets its own row, so the same widget
/// can appear twice for two libraries (or two notes) — a widget never
/// assumes the last-opened library.
class WidgetConfigs extends Table {
  /// The Android widget instance id; the primary key.
  IntColumn get androidWidgetId => integer().named('android_widget_id')();

  /// Which widget this is: `todo` or `note`.
  TextColumn get provider => text()();

  /// Absolute, normalized path of the library root this instance reads.
  TextColumn get libraryPath => text().named('library_path')();

  /// Library-relative path of the pinned note (`note` widgets only).
  TextColumn get notePath => text().named('note_path').nullable()();

  /// When the instance was last (re)configured.
  DateTimeColumn get updatedAt => dateTime().named('updated_at')();

  @override
  Set<Column> get primaryKey => {androidWidgetId};
}

/// The notes left open in a library on this device (issue #23): its
/// panes, tabs and where each note was left, as the workspace's own JSON.
///
/// App-side on purpose, like [KnownLibraries] — decision 1 of the plan on
/// #23. `.niman/settings.json` syncs, and a phone must not inherit the
/// desktop's tabs; how a device is laid out is not the library's data.
/// Forgetting the library drops its row.
@DataClassName('WorkspaceRow')
class Workspaces extends Table {
  /// Absolute, normalized path of the library root; the primary key.
  TextColumn get libraryPath => text().named('library_path')();

  /// The workspace, as `Workspace.toJson` writes it.
  TextColumn get state => text()();

  /// When it was last written.
  DateTimeColumn get updatedAt => dateTime().named('updated_at')();

  @override
  Set<Column> get primaryKey => {libraryPath};
}

/// How a library is shown on this device: the settings of its
/// `LibraryConfig` that describe the screen and the person rather than
/// the library (`LibraryConfig.deviceKeys`) — the tree's width, the text
/// scale, the editor and its toggles.
///
/// Kept here rather than in `.niman/settings.json`, which travels with
/// the library: a width set on a desktop means nothing on a phone, and
/// every tweak of one rewrote the shared file and synced it everywhere.
/// Forgetting the library drops its row.
@DataClassName('LibraryDeviceSettingsRow')
class LibraryDeviceSettings extends Table {
  /// Absolute, normalized path of the library root; the primary key.
  TextColumn get libraryPath => text().named('library_path')();

  /// The device keys, as a JSON object in the `settings.json` format.
  TextColumn get settings => text()();

  /// When it was last written.
  DateTimeColumn get updatedAt => dateTime().named('updated_at')();

  @override
  Set<Column> get primaryKey => {libraryPath};
}

/// A theme of the user's own making (issue #269): its name and the
/// colors it fills in at day and at night, as JSON role maps.
///
/// App-side on purpose, like [KnownLibraries]: a theme is how this
/// installation looks, so a copied library folder must not carry someone
/// else's colors and a synced library must not spread them. The name is
/// unique without regard to case (the index the migration creates), so
/// the list is one row per name and an import can say which name is
/// taken.
@DataClassName('CustomThemeRow')
class CustomThemes extends Table {
  /// The id the theme carries; the primary key.
  TextColumn get id => text()();

  /// What the user calls it.
  TextColumn get name => text()();

  /// The daylight colors, as `ThemeColors.toJson` writes them.
  TextColumn get dayColors => text().named('day_colors')();

  /// The night colors, the same shape.
  TextColumn get nightColors => text().named('night_colors')();

  @override
  Set<Column> get primaryKey => {id};
}

/// A library the app knows about: one row per entry on the home screen
/// (T-ML-04).
///
/// App-side on purpose. Forgetting a library removes its row and touches
/// nothing inside the folder, and a folder is a library whether or not
/// this table has ever heard of it — the registry is the list, not the
/// definition.
class KnownLibraries extends Table {
  /// Absolute, normalized path of the library root; the primary key.
  TextColumn get path => text()();

  /// Display name; the folder's own name unless the user renames it.
  TextColumn get name => text()();

  /// When the library was last opened.
  DateTimeColumn get lastOpened => dateTime().named('last_opened')();

  @override
  Set<Column> get primaryKey => {path};
}

/// Where a library syncs to: one row per library (M5, docs/records/sync.md,
/// "Configuration").
///
/// App-side on purpose, like [KnownLibraries]: the same server can have a
/// different URL on each device, and a copied library folder must not
/// start syncing into the original's remote. The password is never here —
/// it lives in the OS secure storage (`SyncSecretStore`).
class SyncDestinations extends Table {
  /// Absolute, normalized path of the library root; the primary key.
  TextColumn get libraryPath => text().named('library_path')();

  /// The remote folder the library maps to, always ending with `/`.
  TextColumn get url => text()();

  /// The WebDAV user; empty for no authentication.
  TextColumn get username => text().withDefault(const Constant(''))();

  /// Off stops every trigger; the state rows stay.
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();

  /// Whether the automatic triggers (after an edit, on resume, periodic)
  /// run; manual sync always works.
  BoolColumn get autoSync =>
      boolean().named('auto_sync').withDefault(const Constant(true))();

  /// The periodic trigger while the app is open, in seconds; 0 = off.
  IntColumn get intervalSeconds =>
      integer().named('interval_seconds').withDefault(const Constant(60))();

  /// Whether the automatic triggers skip mobile data.
  BoolColumn get wifiOnly =>
      boolean().named('wifi_only').withDefault(const Constant(false))();

  /// The SHA-256 fingerprint, uppercase hex bytes joined with `:`, of the
  /// one certificate the user trusted for this destination (#454); null =
  /// nothing is trusted beyond the device's own certificate store.
  ///
  /// Device state, like [url] and [username]: it is learned on this device,
  /// it names the exact certificate rather than the server, and a
  /// destination pointed somewhere else must be confirmed again.
  TextColumn get trustedCertFingerprint =>
      text().named('trusted_cert_fingerprint').nullable()();

  /// The capability probe's JSON (`WebDavCapabilities`); `{}` = never
  /// probed.
  TextColumn get capabilities => text().withDefault(const Constant('{}'))();

  /// The last full sync that ended without errors, ms since epoch.
  IntColumn get lastSyncAtMs => integer().named('last_sync_at_ms').nullable()();

  /// The last failure, short and user-readable; never a secret.
  TextColumn get lastError => text().named('last_error').nullable()();

  @override
  Set<Column> get primaryKey => {libraryPath};
}

/// What both sides agreed on at the last successful sync of one file
/// (docs/records/sync.md, "State: `sync_items`").
///
/// This is what tells "deleted here" from "created there", so it cannot
/// be rebuilt from disk — which is why it lives here and not in the
/// per-library index, which is dropped on every schema bump.
class SyncItems extends Table {
  /// Absolute, normalized library root.
  TextColumn get libraryPath => text().named('library_path')();

  /// Library-relative, `/`-separated file path.
  TextColumn get path => text()();

  /// Hex sha256 of the agreed content.
  TextColumn get localSha256 => text().named('local_sha256')();

  /// Size of the agreed content in bytes.
  IntColumn get localSize => integer().named('local_size')();

  /// Disk mtime right after the sync wrote or read the file, ms.
  IntColumn get localMtimeMs => integer().named('local_mtime_ms')();

  /// The remote ETag as sent; null when the server has none.
  TextColumn get remoteEtag => text().named('remote_etag').nullable()();

  /// The remote size in bytes.
  IntColumn get remoteSize => integer().named('remote_size')();

  /// The remote `getlastmodified`, ms (one-second resolution).
  IntColumn get remoteMtimeMs => integer().named('remote_mtime_ms')();

  /// Whether the listing this row was recorded from could not rule out a
  /// second write within the same second: a server without ETags whose
  /// `getlastmodified` was the server's current second. The next
  /// reconcile hashes the remote instead of trusting size and mtime.
  BoolColumn get remoteUnverified =>
      boolean().named('remote_unverified').withDefault(const Constant(false))();

  /// The remote `oc:fileid`, when the server has one.
  TextColumn get remoteFileId => text().named('remote_file_id').nullable()();

  /// The `.history` version pinned as the merge base; null for
  /// attachments and when history is off.
  IntColumn get baseVersion => integer().named('base_version').nullable()();

  /// For the library state files (`.niman/settings.json`, `counters.json`),
  /// which keep no history: the agreed content itself, the base of their
  /// key-by-key merge. Null for every other file.
  TextColumn get baseText => text().named('base_text').nullable()();

  /// When this agreement was recorded, ms.
  IntColumn get syncedAtMs => integer().named('synced_at_ms')();

  @override
  Set<Column> get primaryKey => {libraryPath, path};
}

/// A file a sync download is writing, or wrote and has not recorded yet
/// (docs/records/sync.md, "How a new file is written").
///
/// A new file is written straight to its final name, with no temp to find
/// again after a crash, so the sync marks the path here before the first
/// byte and clears the mark once the item row is recorded. A mark still
/// there at the start of a run is a download that did not finish: its file,
/// if there is one, is checked against the server before anything else sees
/// it. A retarget keeps the marks — a partial file is no less partial
/// against another server, and must not go up to it as a new one — and a
/// removal of the library's sync drops them with the rest.
class SyncPendingDownloads extends Table {
  /// Absolute, normalized library root.
  TextColumn get libraryPath => text().named('library_path')();

  /// Library-relative, `/`-separated file path.
  TextColumn get path => text()();

  /// When the mark was set, ms.
  IntColumn get startedAtMs => integer().named('started_at_ms')();

  @override
  Set<Column> get primaryKey => {libraryPath, path};
}

/// What a full sync learned of one remote folder (#1492): the entries it
/// listed under it, kept with the folder's collection ETag as it was before
/// the listing, so the next run can skip a folder whose ETag has not moved
/// and take its listing from here. Only for servers whose collection ETags
/// change with the whole subtree (the probe says); a folder the library no
/// longer has on the server has no row.
class SyncFolders extends Table {
  /// Absolute, normalized library root.
  TextColumn get libraryPath => text().named('library_path')();

  /// Library-relative, `/`-separated folder path.
  TextColumn get path => text()();

  /// The ETag the server gave the folder, stamped with the destination's
  /// URL and the scan rules it was made under: another server or another
  /// rule set never matches it.
  TextColumn get etag => text()();

  /// The folder's syncable files and its folders to walk, as JSON.
  TextColumn get listing => text()();

  @override
  Set<Column> get primaryKey => {libraryPath, path};
}

/// A hint that something happened to a path since the last sync
/// (docs/records/sync.md, "Queue and triggers"): a persisted, coalescing
/// queue that survives restarts and carries the retry backoff.
class SyncOps extends Table {
  /// Row id.
  IntColumn get id => integer().autoIncrement()();

  /// Absolute, normalized library root.
  TextColumn get libraryPath => text().named('library_path')();

  /// Library-relative, `/`-separated path (a file, or a folder for a
  /// folder move or delete).
  TextColumn get path => text()();

  /// `changed`, `deleted` or `moved` (`SyncOpKind`).
  TextColumn get kind => text()();

  /// Where a `moved` path came from.
  TextColumn get fromPath => text().named('from_path').nullable()();

  /// Failed runs so far.
  IntColumn get attempts => integer().withDefault(const Constant(0))();

  /// Not retried before this time, ms; 0 = due now.
  IntColumn get nextAttemptAtMs =>
      integer().named('next_attempt_at_ms').withDefault(const Constant(0))();

  /// The last failure, short; never a secret.
  TextColumn get lastError => text().named('last_error').nullable()();

  /// When the hint was last written, ms. Strictly increases on every
  /// rewrite, so a sync that finishes an older hint can tell it was
  /// replaced meanwhile and leave the new one alone.
  IntColumn get createdAtMs => integer().named('created_at_ms')();

  @override
  List<Set<Column>> get uniqueKeys => [
    {libraryPath, path},
  ];
}

/// The app's own database: settings that belong to the installation, not
/// to any one library.
///
/// It is the file `niman.db` in the application-support directory, and
/// up to schema v14 it held the note index too. T-ML-03 moved the index
/// out, one database per library, and left this one with the settings —
/// which is why the migration chain below starts long before this class
/// existed. It carries the only rows in the app that are NOT rebuildable
/// from disk, so it is the one database worth backing up.
@DriftDatabase(
  tables: [
    AppSettings,
    KnownLibraries,
    WidgetConfigs,
    SyncDestinations,
    SyncItems,
    SyncOps,
    SyncPendingDownloads,
    SyncFolders,
    Workspaces,
    LibraryDeviceSettings,
    CustomThemes,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Creates the database on top of [e].
  new(super.e);

  @override
  int get schemaVersion => 35;

  /// The index that makes a custom theme's name unique without regard to
  /// case, and the name it answers to (issue #269).
  ///
  /// SQLite compares text case-sensitively by default, and the list shows
  /// one row per name: `Niman` and `niman` are one theme to the user, so
  /// the index says the same. Created by hand because
  /// [Migrator.createTable] makes tables, not the indexes on them.
  static const String customThemeNameIndex = 'custom_themes_name';

  /// The index tables that lived here through v14, dropped by v15.
  static const _indexTables = [
    'notes_fts',
    'note_links',
    'note_tags',
    'note_stems',
    'tags',
    'notes',
  ];

  /// Fresh databases get `app_settings` alone; v1 databases gain the
  /// `debug_logs_enabled` column, pre-v3 databases `line_numbers`,
  /// pre-v4 databases `editor_autofocus`, pre-v5 databases
  /// `preview_mode` + `split_ratio`, pre-v6 databases the
  /// `quick_note_path` library setting, pre-v7 databases `tree_sort`,
  /// pre-v9 databases `reminder_show_tokens`, pre-v10 databases
  /// `link_type` + `indent_width`, pre-v11 databases the
  /// `list_note_folder` library setting, pre-v12 databases
  /// `editor_toolbar`, pre-v13 databases `language`, pre-v14 databases
  /// lose `library_settings` (T-ML-02) after its rows are parked in
  /// `legacy_library_settings`, pre-v15 databases lose the index
  /// tables (T-ML-03), which each library now keeps in its own file, and
  /// pre-v16 databases gain `known_libraries` (T-ML-04), seeded with the
  /// library they were about to resume, and pre-v17 databases lose the
  /// seven editor settings that were one value for every library
  /// (T-ML-10), after parking them for each known library to collect, and
  /// pre-v18 databases gain the theme: `theme_brightness` and
  /// `theme_palette` (T-M6-05), both starting at `system`, which is what
  /// the app looked like before the setting existed, and pre-v19
  /// databases gain `widget_configs` (issue 6), one row per placed
  /// home-screen widget instance, empty on upgrade, and pre-v20
  /// databases gain `changelog_seen_version` (issue #80), seeded with
  /// `0.0.3` — the last version before this feature shipped — so an
  /// upgrade into this build shows its own notes rather than nothing,
  /// while a fresh install's null stays what turns the dialog off, and
  /// pre-v21 databases gain the auto-update state (issue #81):
  /// `auto_update_enabled` (off, like a fresh install) and
  /// `last_update_check_ms` (null until the first check runs), and pre-v22
  /// databases gain the WebDAV sync state (M5): `sync_destinations`,
  /// `sync_items` and `sync_ops`, all empty — no library syncs until one
  /// is configured, and pre-v23 databases gain `workspaces` (issue #23),
  /// empty: every library starts with nothing open, and pre-v24 databases
  /// gain `key_map` (issue #159), null: every shortcut as shipped, and
  /// pre-v25 databases gain `pinned_commands` (issue #208), null: the
  /// palette opens on what was used lately, as it did, and pre-v26
  /// databases gain `close_to_tray` (issue #209), on: the window's × puts
  /// Niman in the tray, where the reminders keep firing, and pre-v27
  /// databases lose `preview_mode` + `split_ratio`: the editor and the
  /// preview are one pane now, and neither a layout override nor a width
  /// share means anything without two panes to share it with, and pre-v28
  /// databases gain `library_device_settings`, empty: each library fills
  /// its row from its `settings.json` the first time it is opened, and
  /// pre-v29 databases gain `sync_items.base_text`, null: the settings
  /// files merge without a base until their next agreement records one,
  /// and pre-v30 databases gain `custom_themes` (issue #269), empty: a
  /// fresh install has no themes of its own, and an upgrade keeps the
  /// shipped ones, and pre-v31 databases gain the first-run welcome
  /// (issue #266): the columns take their schema defaults, and every row
  /// that exists through the upgrade is marked as already welcomed — it
  /// has opened Niman before — so only a fresh database sees the deck.
  ///
  /// v27 to v29 were numbered on two branches at once — one took v27 for
  /// the columns, the other v27 and v28 for the table and `base_text` — so
  /// a testing build of either may have stamped a database with a number
  /// whose step here is another one. Each of the three therefore looks at
  /// what the database has instead of trusting the number, and runs for
  /// anything below v29. v30 is the same story a third time: the themes
  /// branch took v27 for `custom_themes`, so that step too looks for the
  /// table rather than at the number.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => _migrating(() async {
      // A second connection can arrive here on a fresh file while this one
      // waited for the lock, and the database that opener made is complete:
      // there is nothing left to create.
      if (await _stamped()) return;
      await m.createAll();
      await _createCustomThemeNameIndex(m);
      await _stamp();
    }),
    onUpgrade: (m, from, to) async {
      // Drift calls this for a downgrade too, and then writes the older
      // version over the newer one: a release opening a testing build's
      // database would run none of the steps, stamp it with its own number,
      // and leave the next upgrade to redo steps already done. Refused
      // instead: the database belongs to a newer Niman.
      if (from > to) {
        throw StateError(
          'this database is schema v$from, newer than this Niman (v$to): '
          'it was opened by a newer build',
        );
      }
      await _migrating(() async {
        // An opener that waited for the lock finds the upgrade already
        // done — the columns and the number together — and runs nothing
        // (see [_migrating]).
        if (await _stamped()) return;
        if (from == 1) {
          await m.database.customStatement(
            'ALTER TABLE app_settings ADD COLUMN debug_logs_enabled '
            'BOOLEAN NOT NULL DEFAULT 1',
          );
        }
        if (from < 3) {
          await m.database.customStatement(
            'ALTER TABLE app_settings ADD COLUMN line_numbers '
            'BOOLEAN NOT NULL DEFAULT 1',
          );
        }
        if (from < 4) {
          await m.database.customStatement(
            'ALTER TABLE app_settings ADD COLUMN editor_autofocus '
            'BOOLEAN NOT NULL DEFAULT 0',
          );
        }
        if (from < 5) {
          await m.database.customStatement(
            'ALTER TABLE app_settings ADD COLUMN preview_mode '
            "TEXT NOT NULL DEFAULT 'auto'",
          );
          await m.database.customStatement(
            'ALTER TABLE app_settings ADD COLUMN split_ratio '
            'REAL NOT NULL DEFAULT 0.55',
          );
        }
        if (from < 6) {
          await m.database.customStatement(
            'ALTER TABLE library_settings ADD COLUMN quick_note_path TEXT',
          );
        }
        if (from < 7) {
          await m.database.customStatement(
            'ALTER TABLE app_settings ADD COLUMN tree_sort '
            "TEXT NOT NULL DEFAULT 'nameAsc'",
          );
        }
        // v8 created the M3 index tables here. v15 drops them from this
        // database, so an old enough upgrade skips straight to that: the
        // library's own index file is built by the scan on its first open.
        if (from < 9) {
          await m.database.customStatement(
            'ALTER TABLE app_settings ADD COLUMN reminder_show_tokens '
            'BOOLEAN NOT NULL DEFAULT 0',
          );
        }
        if (from < 10) {
          await m.database.customStatement(
            'ALTER TABLE app_settings ADD COLUMN link_type '
            "TEXT NOT NULL DEFAULT 'wikilink'",
          );
          await m.database.customStatement(
            'ALTER TABLE app_settings ADD COLUMN indent_width '
            'INTEGER NOT NULL DEFAULT 2',
          );
        }
        if (from < 11) {
          await m.database.customStatement(
            'ALTER TABLE library_settings ADD COLUMN list_note_folder '
            "TEXT NOT NULL DEFAULT 'Lists'",
          );
        }
        if (from < 12) {
          await m.database.customStatement(
            'ALTER TABLE app_settings ADD COLUMN editor_toolbar '
            "TEXT NOT NULL DEFAULT ''",
          );
        }
        if (from < 13) {
          await m.database.customStatement(
            'ALTER TABLE app_settings ADD COLUMN language '
            "TEXT NOT NULL DEFAULT 'system'",
          );
        }
        if (from < 14) {
          await m.database.customStatement(
            'ALTER TABLE app_settings ADD COLUMN legacy_library_settings '
            "TEXT NOT NULL DEFAULT ''",
          );
          await _parkLibrarySettings(m.database);
          await m.database.customStatement(
            'DROP TABLE IF EXISTS library_settings',
          );
        }
        if (from < 15) {
          for (final table in _indexTables) {
            await m.database.customStatement('DROP TABLE IF EXISTS $table');
          }
        }
        if (from < 16) {
          await m.createTable(knownLibraries);
          await _seedRegistry();
        }
        if (from < 17) {
          await _parkEditorSettings();
          for (final column in _librarySettingColumns) {
            await m.database.customStatement(
              'ALTER TABLE app_settings DROP COLUMN $column',
            );
          }
        }
        if (from < 18) {
          for (final column in ['theme_brightness', 'theme_palette']) {
            await m.database.customStatement(
              'ALTER TABLE app_settings ADD COLUMN $column '
              "TEXT NOT NULL DEFAULT 'system'",
            );
          }
        }
        if (from < 19) {
          await m.createTable(widgetConfigs);
        }
        if (from < 20) {
          await m.database.customStatement(
            'ALTER TABLE app_settings ADD COLUMN changelog_seen_version TEXT',
          );
          await m.database.customStatement(
            "UPDATE app_settings SET changelog_seen_version = '0.0.3' "
            'WHERE id = 1',
          );
        }
        if (from < 21) {
          await m.database.customStatement(
            'ALTER TABLE app_settings ADD COLUMN auto_update_enabled '
            'BOOLEAN NOT NULL DEFAULT 0',
          );
          await m.database.customStatement(
            'ALTER TABLE app_settings ADD COLUMN last_update_check_ms '
            'INTEGER',
          );
        }
        if (from < 22) {
          await m.createTable(syncDestinations);
          await m.createTable(syncItems);
          await m.createTable(syncOps);
        }
        if (from < 23) {
          await m.createTable(workspaces);
        }
        if (from < 24) {
          await m.database.customStatement(
            'ALTER TABLE app_settings ADD COLUMN key_map TEXT',
          );
        }
        if (from < 25) {
          await m.database.customStatement(
            'ALTER TABLE app_settings ADD COLUMN pinned_commands TEXT',
          );
        }
        if (from < 26) {
          await m.database.customStatement(
            'ALTER TABLE app_settings ADD COLUMN close_to_tray '
            'BOOLEAN NOT NULL DEFAULT 1',
          );
        }
        // v27–v29 look before they act: see the note above the strategy.
        if (from < 29) {
          final existing = await _columnsOf('app_settings');
          for (final column in ['preview_mode', 'split_ratio']) {
            if (!existing.contains(column)) continue;
            await m.database.customStatement(
              'ALTER TABLE app_settings DROP COLUMN $column',
            );
          }
        }
        if (from < 29 && !await _hasTable('library_device_settings')) {
          await m.createTable(libraryDeviceSettings);
        }
        // Only on a table that was already there: below v22 it was just
        // created, with the column.
        if (from >= 22 &&
            from < 29 &&
            !(await _columnsOf('sync_items')).contains('base_text')) {
          await m.database.customStatement(
            'ALTER TABLE sync_items ADD COLUMN base_text TEXT',
          );
        }
        // A themes testing build stamped v27 with the table already made.
        if (from < 30) {
          if (!await _hasTable('custom_themes')) {
            await m.createTable(customThemes);
          }
          await _createCustomThemeNameIndex(m);
        }
        if (from < 31) {
          // The first-run welcome (#266). An upgrading install has opened
          // Niman before — it has a library and a way of writing — so its
          // existing row is marked as welcomed just after the columns are
          // made; only a fresh database starts unseen and is welcomed.
          //
          // The columns keep the defaults the drift table declares: the
          // upgrade is a value written into the row, not a different DDL
          // default that would outlive the upgrade in the schema.
          final existing = await _columnsOf('app_settings');
          var addedWelcomeSeen = false;
          if (!existing.contains('welcome_seen')) {
            await m.database.customStatement(
              'ALTER TABLE app_settings ADD COLUMN welcome_seen '
              'BOOLEAN NOT NULL DEFAULT 0',
            );
            addedWelcomeSeen = true;
          }
          if (!existing.contains('markdown_experience')) {
            await m.database.customStatement(
              'ALTER TABLE app_settings ADD COLUMN markdown_experience TEXT',
            );
          }
          if (!existing.contains('tour_seen')) {
            await m.database.customStatement(
              'ALTER TABLE app_settings ADD COLUMN tour_seen '
              'BOOLEAN NOT NULL DEFAULT 0',
            );
          }
          if (!existing.contains('tour_step')) {
            await m.database.customStatement(
              'ALTER TABLE app_settings ADD COLUMN tour_step '
              'INTEGER NOT NULL DEFAULT 0',
            );
          }
          if (!existing.contains('tour_offer')) {
            await m.database.customStatement(
              'ALTER TABLE app_settings ADD COLUMN tour_offer '
              'BOOLEAN NOT NULL DEFAULT 0',
            );
          }
          if (addedWelcomeSeen) {
            await m.database.customStatement(
              'UPDATE app_settings SET welcome_seen = 1',
            );
          }
        }
        // Only on a table that was already there: below v22 it was just
        // created, with the column.
        if (from >= 22 && from < 32) {
          // The certificate trust of a destination (#454). Nullable and
          // null by default: an upgrade trusts nothing new, so a
          // self-signed server it worked with before (over http) is not
          // quietly accepted over https until the user says so.
          await m.database.customStatement(
            'ALTER TABLE sync_destinations ADD COLUMN '
            'trusted_cert_fingerprint TEXT',
          );
        }
        if (from < 33 && !await _hasTable('sync_pending_downloads')) {
          // The downloads a sync is writing under their final names, so a
          // run that was killed mid-write finds them again. Only on a file
          // that has none: below v22 the sync tables were just made, this
          // one with them.
          await m.createTable(syncPendingDownloads);
        }
        if (from < 34 &&
            !(await _columnsOf('app_settings')).contains('pdf_paper')) {
          // The PDF export's paper (#1285): A4, as every export was printed
          // on before there was a choice.
          await m.database.customStatement(
            'ALTER TABLE app_settings ADD COLUMN pdf_paper '
            "TEXT NOT NULL DEFAULT 'a4'",
          );
        }
        if (from < 35 && !await _hasTable('sync_folders')) {
          // What a full sync listed of each remote folder (#1492), so an
          // unchanged one is skipped. Only on a file that has none: below
          // v22 the sync tables were just made, this one with them.
          await m.createTable(syncFolders);
        }
        // The whole chain is in the file now, with the number that says so
        // (see [_migrating]).
        await _stamp();
      });
    },
    beforeOpen: (details) async {
      final before = details.versionBefore;
      // v15 drops the six index tables this database used to carry, and the
      // space they held comes back here — the one place that runs after the
      // migration's transaction, because a VACUUM cannot run inside one
      // (#312). A fresh database has nothing to reclaim.
      if (before != null && before < 15) {
        await customStatement('VACUUM');
      }
    },
  );

  /// Runs a migration [body] with the file's write lock held, in one
  /// transaction, and leaves the file stamped with this schema version.
  ///
  /// One migrator per file is the invariant this keeps. The lock is taken
  /// with `BEGIN IMMEDIATE`, before the steps look at the schema, because a
  /// second connection has to read the version *after* the first one
  /// committed: without it both read the same old schema and the one that
  /// lost its turn came out of its `ALTER` with `duplicate column name` —
  /// the crash on the first launch after the 0.1.0 → 0.1.1 update, when the
  /// welcome gate, the update notice and the session each opened their own
  /// connection (#312).
  ///
  /// The version is written here rather than left to drift's own stamp
  /// after the callback returned, because drift writes that one *outside*
  /// the transaction: a connection waiting on the lock would otherwise see
  /// the new columns under the old number and run steps that are already
  /// applied. Drift writes the same number again afterwards.
  ///
  /// The waiting itself is in Dart, not in sqlite's busy handler: two
  /// connections may run on one isolate, where a blocking wait inside
  /// sqlite would starve the very migration it is waiting for (its lock
  /// attempt gives up after about sixty milliseconds). Sleeping here lets
  /// the other migration commit; the next attempt then reads the version it
  /// stamped and runs nothing.
  ///
  /// A step that throws rolls the whole migration back: a file that cannot
  /// be upgraded is left exactly as it was, instead of half stepped
  /// through — which is the state the column guards tolerate, but not one
  /// the app should be producing.
  Future<void> _migrating(Future<void> Function() body) async {
    for (var attempt = 1; ; attempt++) {
      try {
        await _migrateOnce(body);
        return;
      } on Object catch (error) {
        final cause = sqliteCauseOf(error);
        if (attempt >= _migrationTries ||
            cause == null ||
            !_isFileLocked(cause)) {
          rethrow;
        }
        await Future<void>.delayed(_migrationWait);
      }
    }
  }

  /// One migration attempt: the lock, [body], the version stamp.
  Future<void> _migrateOnce(Future<void> Function() body) async {
    await customStatement('BEGIN IMMEDIATE');
    try {
      await body();
      await customStatement('COMMIT');
    } on Object {
      try {
        await customStatement('ROLLBACK');
      } on Object {
        // The failing statement took the transaction down with it; there
        // is nothing left to roll back.
      }
      rethrow;
    }
  }

  /// How many times a migration waits for another opener's, [_migrationWait]
  /// apart: about five seconds, the budget the connections' busy timeout
  /// allows sqlite's own retries.
  static const int _migrationTries = 200;
  static const Duration _migrationWait = Duration(milliseconds: 25);

  /// Whether [error] says another connection holds the file's write lock:
  /// sqlite's `SQLITE_BUSY` and `SQLITE_LOCKED` (sqlite.org/rescode.html).
  static bool _isFileLocked(SqliteException error) =>
      error.resultCode == 5 || error.resultCode == 6;

  /// Whether the file already carries this schema version.
  ///
  /// Read inside the migration's own transaction, so the answer arrives
  /// together with the columns the number describes.
  Future<bool> _stamped() async {
    final rows = await customSelect('PRAGMA user_version').get();
    return rows.single.read<int>('user_version') >= schemaVersion;
  }

  /// Stamps this schema version inside the migration's transaction.
  Future<void> _stamp() =>
      customStatement('PRAGMA user_version = $schemaVersion');

  /// Whether the database has a table called [name].
  Future<bool> _hasTable(String name) async {
    final rows = await customSelect(
      "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?",
      variables: [Variable<String>(name)],
    ).get();
    return rows.isNotEmpty;
  }

  /// The column names of [table] as the database has them.
  Future<Set<String>> _columnsOf(String table) async {
    final rows = await customSelect('PRAGMA table_info($table)').get();
    return <String>{for (final row in rows) row.read<String>('name')};
  }

  /// The unique index on a custom theme's name, for both the database
  /// that is created fresh and the one being upgraded from below v30.
  static Future<void> _createCustomThemeNameIndex(Migrator m) =>
      m.database.customStatement(
        'CREATE UNIQUE INDEX IF NOT EXISTS $customThemeNameIndex '
        'ON custom_themes (name COLLATE NOCASE)',
      );

  /// The columns v17 hands to the libraries (T-ML-10).
  ///
  /// They were one value for every library, which is wrong for settings
  /// that describe how you write in a particular one: a library of prose
  /// wants a toolbar without code blocks, the notes on programming next
  /// to it want exactly those.
  static const _librarySettingColumns = [
    'line_numbers',
    'editor_autofocus',
    'reminder_show_tokens',
    'tree_sort',
    'link_type',
    'indent_width',
    'editor_toolbar',
  ];

  /// Parks the app-wide editor settings for every library the app knows,
  /// so each collects the user's current configuration on its next open
  /// rather than dropping to the defaults.
  Future<void> _parkEditorSettings() async {
    final settings = await customSelect(
      'SELECT ${_librarySettingColumns.join(', ')} FROM app_settings',
    ).get();
    if (settings.isEmpty) return;
    final row = settings.first;
    final values = <String, Object?>{
      'lineNumbers': row.read<int>('line_numbers') != 0,
      'editorAutofocus': row.read<int>('editor_autofocus') != 0,
      'reminderShowTokens': row.read<int>('reminder_show_tokens') != 0,
      'treeSort': row.read<String>('tree_sort'),
      'linkType': row.read<String>('link_type'),
      'indentWidth': row.read<int>('indent_width'),
      'editorToolbar': row.read<String>('editor_toolbar'),
    };
    final libraries = await select(knownLibraries).get();
    if (libraries.isEmpty) return;
    final parked = await _parkedNow();
    for (final library in libraries) {
      parked[library.path] = {...?parked[library.path], ...values};
    }
    await (update(appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(legacyLibrarySettings: Value(jsonEncode(parked))),
    );
  }

  /// Whatever an earlier migration already parked, so v17 adds to it
  /// rather than replacing it.
  ///
  /// One column by name, not the table through its generated mapper: the
  /// row this reads is mid-migration and does not have the columns a
  /// later schema will add, and mapping it would fail on the one that is
  /// not there yet.
  Future<Map<String, Map<String, Object?>>> _parkedNow() async {
    final rows = await customSelect(
      'SELECT legacy_library_settings FROM app_settings',
    ).get();
    if (rows.isEmpty) return {};
    final parked = rows.first.read<String>('legacy_library_settings');
    if (parked.isEmpty) return {};
    final decoded = jsonDecode(parked);
    if (decoded is! Map) return {};
    return {
      for (final entry in decoded.entries)
        if (entry.value case final Map<Object?, Object?> value)
          entry.key.toString(): {
            for (final field in value.entries)
              field.key.toString(): field.value,
          },
    };
  }

  /// Puts the library the app was already resuming into the new registry,
  /// so an upgrade lands on a home screen that lists it rather than an
  /// empty one (T-ML-04).
  Future<void> _seedRegistry() async {
    final rows = await customSelect(
      'SELECT library_path FROM app_settings WHERE library_path IS NOT NULL',
    ).get();
    for (final row in rows) {
      final path = row.read<String>('library_path');
      await into(knownLibraries).insert(
        KnownLibrariesCompanion.insert(
          path: path,
          name: p.basename(path),
          lastOpened: DateTime.now(),
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }
  }

  /// Copies whatever `library_settings` holds into
  /// `app_settings.legacy_library_settings`, so dropping the table does
  /// not throw the settings away.
  ///
  /// They cannot be written to their libraries here: this runs on the
  /// first query after an upgrade, which is app startup, before the
  /// storage permission on Android and with no guarantee the folders are
  /// even reachable. `LegacyLibrarySettings` drains the parked values as
  /// each library is opened.
  static Future<void> _parkLibrarySettings(DatabaseConnectionUser db) async {
    final table = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name = 'library_settings'",
        )
        .get();
    if (table.isEmpty) return;
    final rows = await db.customSelect('SELECT * FROM library_settings').get();
    if (rows.isEmpty) return;
    final parked = <String, Object?>{
      for (final row in rows)
        row.read<String>('path'): <String, Object?>{
          'trashEnabled': row.read<int>('trash_enabled') != 0,
          'historyVersions': row.read<int>('history_versions'),
          'quickNotePath': ?row.readNullable<String>('quick_note_path'),
          'listNoteFolder': row.read<String>('list_note_folder'),
        },
    };
    await db.customStatement(
      'INSERT INTO app_settings (id, legacy_library_settings) '
      'VALUES (1, ?1) ON CONFLICT(id) DO UPDATE SET '
      'legacy_library_settings = ?1',
      [jsonEncode(parked)],
    );
  }
}
