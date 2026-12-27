import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:niman/src/activity/activity_recorder.dart';
import 'package:niman/src/attachments/library_attachments.dart';
import 'package:niman/src/attachments/unused/unused_attachments.dart';
import 'package:niman/src/attachments/unused/unused_check.dart'
    show IndexSettled;
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/books_switch.dart';
import 'package:niman/src/core/settings/device_settings_store.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/features_introduction.dart';
import 'package:niman/src/core/settings/legacy_library_settings.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/core/welcome.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/opds/catalog/catalog_service.dart';
import 'package:niman/src/opds/library_books.dart';
import 'package:niman/src/shelf/library_shelf.dart';
import 'package:path/path.dart' as p;

/// The open library's `.niman/settings.json` (T-ML-10): its reader, the
/// features it switches on (#1109), and whether the open that made the
/// session created the library.
///
/// While no library is open every setting reads at the shipped defaults,
/// every feature reads as on, and a write has nowhere to go.
final class OpenLibrarySettings {
  /// Settings with no library attached.
  new();

  final AppLogger _log = const AppLogger(name: 'session');

  /// The open library's `.niman/settings.json`; null while none is open,
  /// and then every setting reads and writes app-wide.
  LibraryConfigRepo? _configRepo;

  final ValueNotifier<Features> _features = ValueNotifier(const Features());

  final ValueNotifier<BooksSwitch> _searchBooks = ValueNotifier(
    BooksSwitch.held,
  );

  /// Whether the open that made this session was of a folder with no
  /// settings file: a library being created (#1109).
  bool _createdLibrary = false;

  /// The open library's features (#1109); every one on while none is open.
  ValueListenable<Features> get features => _features;

  /// What the books' reading is asked (#1510): [BooksSwitch.held] while no
  /// library is open or its settings are not known.
  ValueListenable<BooksSwitch> get searchBooks => _searchBooks;
  ActivityRecorder? _activity;
  CatalogService? _catalogs;
  LibraryBooks? _books;
  LibraryShelf? _shelf;
  LibraryAttachments? _attachments;

  /// The open library's catalogs (#1520), over the one reader of its
  /// settings; null while none is open.
  CatalogService? get catalogs => _catalogs;

  /// The open library's downloads, book origins and thumbnails (#1521),
  /// beside its catalogs; null while none is open. Nothing is read until
  /// they are used.
  LibraryBooks? get books => _books;

  /// The open library's books as the Shelf shows them (#1522), over its
  /// index; null while none is open. Nothing is read until the Shelf asks.
  LibraryShelf? get shelf => _shelf;

  /// The open library's attachments for their manager (#1580), over its index;
  /// null while none is open. Nothing is read until the manager opens.
  LibraryAttachments? get attachments => _attachments;

  /// The open library's activity record (#1576), which listens to what is
  /// done in it; null while none is open.
  ActivityRecorder? get activity => _activity;

  /// The app came in sight or went out of it, which writes the record.
  void seen({required bool visible}) =>
      unawaited(_activity?.seen(visible: visible));

  /// The open library's settings, or the shipped defaults while none is
  /// open (T-ML-10).
  ///
  /// The settings screen only exists inside an open library, so the
  /// defaults branch is what a startup read sees before the first open,
  /// not a state a user can edit from.
  Future<LibraryConfig> get config async =>
      await _configRepo?.config ?? LibraryConfig.defaults;

  /// Applies [change] to the open library's settings; a no-op with none
  /// open, since there is nothing to write it to.
  Future<void> edit(LibraryConfig Function(LibraryConfig) change) async {
    await _configRepo?.update(change);
  }

  /// The introduction Settings → Features has still to show (#1109).
  Future<FeaturesIntroduction> get featuresIntroduction async {
    if ((await config).featuresReviewed) return FeaturesIntroduction.none;
    return _createdLibrary
        ? FeaturesIntroduction.created
        : FeaturesIntroduction.existing;
  }

  /// Reads the settings of the library at [abs] from here on, and returns
  /// their reader; [opening] is false for a rebuild of the index, which is
  /// not an open. [shelf] is the library's index for the books of the
  /// Shelf (#1522) and for the attachments (#1580); without it the library
  /// has neither. [settled] waits for that index to be up with the disk.
  Future<LibraryConfigRepo> attach(
    String abs,
    AppDatabase appDb, {
    required bool opening,
    Future<void> Function(String root, List<String> files) wrote = _told,
    ShelfIndex? shelf,
    IndexSettled? settled,
  }) async {
    // Whether this open is a library being created: a folder with no
    // settings file, asked before the seed below can write one (#1109). A
    // rebuild of the index is not an open and says nothing about it.
    final hadSettings = !opening || await _hasSettingsFile(abs);
    // Before anything reads the settings: a library upgraded from the
    // `library_settings` table gets its `.niman/settings.json` here,
    // now that the folder is known to be reachable (T-ML-02).
    await LegacyLibrarySettings(appDb).seed(abs);
    if (opening) {
      _createdLibrary = !hadSettings && !await _hasSettingsFile(abs);
    }
    // One reader of `.niman/settings.json` per session: the four
    // per-library settings and the overrides (T-ML-10) share its cache.
    // The welcome's answer (#266) seeds the editors of every library
    // this device has never stored settings for — not only the first.
    // A failure to read it is not a reason to fail the open.
    Map<String, Object?>? welcomeDefaults;
    try {
      welcomeDefaults = await DbWelcomeStore(AppSettingsRepo(appDb))
          .firstLibraryEditorKeys();
    } on Object catch (error) {
      _log.warning('welcome editor defaults unavailable ($error)');
    }
    _configRepo?.detach();
    final config = LibraryConfigRepo(
      abs,
      device: DbDeviceSettingsStore(appDb),
      welcomeDefaults: welcomeDefaults,
      features: _features,
      searchBooks: _searchBooks,
    );
    _configRepo = config;
    // A rebuild of the index attaches again over a new reader: what was made
    // over the old one goes (its downloads are cancelled).
    _books?.dispose();
    _shelf?.dispose();
    _attachments?.dispose();
    await _activity?.close();
    _activity = ActivityRecorder(
      root: abs,
      rules: config.activity,
      device: () => _activityDevice(config),
      answer: (choice) => config.update((c) => c.copyWith(activity: choice)),
      goals: (goals) => config.update((c) => c.copyWith(activityGoals: goals)),
    );
    _shelf = shelf == null
        ? null
        : LibraryShelf(
            root: abs,
            db: shelf.index,
            beside: shelf.beside,
            indexChanges: shelf.changes,
          );
    _attachments = shelf == null
        ? null
        : LibraryAttachments(
            root: abs,
            index: shelf,
            unused: settled == null
                ? null
                : UnusedAttachments(
                    root: abs,
                    db: shelf.index,
                    config: config,
                    settled: settled,
                  ),
          );
    _catalogs?.close();
    final catalogs = _catalogs = CatalogService(
      libraryPath: abs,
      config: config,
    );
    _books = LibraryBooks(
      root: abs,
      config: config,
      catalogs: catalogs,
      wrote: wrote,
    );
    return config;
  }

  /// Hands [changes], the library-relative paths the sync writes here, to what
  /// keeps the books' origins and what shows them.
  void followSync(Stream<Set<String>> changes) {
    _books?.followSync(changes);
    _shelf?.followSync(changes);
  }

  /// The id this device writes its activity under: made here the first time,
  /// and kept with the device's settings. Random, so that it says nothing of
  /// the machine.
  static Future<String> _activityDevice(LibraryConfigRepo config) async {
    final random = Random.secure();
    final fresh = [
      for (var i = 0; i < 4; i++)
        random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
    await config.update(
      (c) => c.activityDevice == null ? c.copyWith(activityDevice: fresh) : c,
    );
    return (await config.config).activityDevice ?? fresh;
  }

  /// Drops the library's settings: nothing is open. Completes once what was
  /// recorded of its activity is on disk.
  Future<void> detach() async {
    // First, while the settings still say what is recorded.
    final recorded = _activity?.close();
    _activity = null;
    // A read of this library that lands late must not move what the next one
    // shows.
    _configRepo?.detach();
    _configRepo = null;
    // The downloads still running are cancelled, and leave nothing behind.
    _books?.dispose();
    _books = null;
    // Reading stops here, before the library's index closes.
    _shelf?.dispose();
    _shelf = null;
    _attachments?.dispose();
    _attachments = null;
    _catalogs?.close();
    _catalogs = null;
    // Nothing is open: every feature reads as on until a library says
    // otherwise, so the next open never starts from the last one's.
    _features.value = const Features();
    _searchBooks.value = BooksSwitch.held;
    await recorded;
  }

  static Future<void> _told(String root, List<String> files) async {}

  /// Whether the library at [abs] has a `.niman/settings.json`.
  Future<bool> _hasSettingsFile(String abs) =>
      File(p.join(abs, '.niman', 'settings.json')).exists();
}
