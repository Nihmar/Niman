/// Keeps the Apple widgets showing the open library (#1495).
///
/// The counterpart of `refreshTodoWidgets`, `refreshNoteWidgets` and
/// `refreshStudyWidgets` for a platform whose widgets are not placed by
/// instance: it asks WidgetKit which kinds are on a screen, builds the same
/// payloads for those, and has them written for the widgets to draw
/// (`apple_widgets.dart`). Where no widget is placed — and everywhere that is
/// not an Apple platform — it costs one question.
library;

import 'dart:async';

import 'package:niman/src/core/language.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/flashcards/deck_summary.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/todo/todo_store.dart';
import 'package:niman/src/widget/apple_widgets.dart';
import 'package:niman/src/widget/note_excerpt.dart';
import 'package:niman/src/widget/study_widget.dart';
import 'package:niman/src/widget/widget_configs.dart';
import 'package:niman/src/widget/widget_note_ops.dart';
import 'package:niman/src/widget/widget_off.dart';
import 'package:niman/src/widget/widget_refresh.dart';
import 'package:niman/src/widget/widget_theme.dart';
import 'package:niman/src/widget/widget_todo_payload.dart';
import 'package:path/path.dart' as p;

/// How many notes the Note widget can choose from: the pinned ones, then the
/// most recently modified.
const int appleWidgetNoteLimit = 20;

/// Refreshes the Apple widgets, one run at a time: a request that arrives
/// while one is running makes it run once more when it is done, so the last
/// state is always the one written.
final class AppleWidgetRefresh {
  /// Creates the refresh for [session]'s open library.
  ///
  /// [todos] and [decks] are the app's live state, as the shell holds it;
  /// [notes] and [readNote] are injected in tests.
  new({
    required this.session,
    required this.todos,
    required this.decks,
    AppleWidgetPublisher? publisher,
    this.notes,
    this.readNote,
  }) : publisher = publisher ?? AppleWidgetPublisher();

  /// The open library's session.
  final LibrarySession session;

  /// The todo list as it stands, or null while no library is open.
  final TodoSnapshot? Function() todos;

  /// The library's flashcard decks, counted; null while they are not.
  final Future<List<DeckSummary>?> Function() decks;

  /// What writes the files.
  final AppleWidgetPublisher publisher;

  /// The notes the Note widget can choose from, as paths; the pinned and the
  /// recent ones of the library by default.
  final Future<List<String>> Function()? notes;

  /// Reads a note's text, null when it is gone.
  final ReadNoteFile? readNote;

  bool _running = false;
  bool _again = false;

  /// Whether there is anywhere to write: not on a platform without widgets.
  bool get active => publisher.store is! NoAppleWidgetStore;

  /// Brings the widgets in step with the library, now or once the run in
  /// flight is done.
  Future<void> request() async {
    if (!active) return;
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    try {
      do {
        _again = false;
        try {
          await _run();
        } on Object catch (error) {
          const AppLogger(name: 'widgets')
              .warning('apple refresh failed ($error)');
        }
      } while (_again);
    } finally {
      _running = false;
    }
  }

  Future<void> _run() async {
    final root = session.root;
    if (root == null) return;
    final placed = await publisher.store.placed();
    if (placed.isEmpty) return;
    final features = session.librarySettings.features.value;
    final theme = resolveWidgetTheme();
    String? todo;
    String? study;
    List<AppleWidgetNote>? chosen;

    if (placed.contains(appleTodoWidgetKind)) {
      final off = widgetOffFeature(WidgetProvider.todo, features);
      final snapshot = todos();
      todo = off != null
          ? widgetOffPayload(feature: off, libraryPath: root, theme: theme)
          : snapshot == null
          ? null
          : buildTodoWidgetPayload(snapshot, libraryPath: root, theme: theme);
    }
    if (placed.contains(appleStudyWidgetKind)) {
      final off = widgetOffFeature(WidgetProvider.study, features);
      if (off != null) {
        study = widgetOffPayload(feature: off, libraryPath: root, theme: theme);
      } else {
        final counted = await decks();
        if (counted != null) {
          study = studyWidgetPayload(counted, libraryPath: root, theme: theme);
        }
      }
    }
    if (placed.contains(appleNoteWidgetKind)) {
      chosen = await _chosenNotes(root, features, theme);
    }
    if (todo == null && study == null && chosen == null) return;
    await publisher.publish(
      library: root,
      name: AppleWidgetPublisher.nameOf(root),
      language: AppLanguages.resolved.id,
      todo: todo,
      study: study,
      notes: chosen,
    );
  }

  Future<List<AppleWidgetNote>> _chosenNotes(
    String root,
    Features features,
    WidgetTheme theme,
  ) async {
    final off = widgetOffFeature(WidgetProvider.note, features);
    final read = readNote ?? readNoteText;
    final result = <AppleWidgetNote>[];
    for (final path in await (notes ?? _defaultNotes)()) {
      final payload = off != null
          ? widgetOffPayload(feature: off, libraryPath: root, theme: theme)
          : await notePayloadFor(
              root,
              path,
              await read(root, path),
              theme: theme,
              features: features,
            );
      result.add((path: path, title: noteWidgetTitle(path), payload: payload));
    }
    return result;
  }

  /// The pinned notes, then the most recently modified, up to
  /// [appleWidgetNoteLimit]; Markdown notes only.
  Future<List<String>> _defaultNotes() async {
    final paths = <String>[];
    final fields = await session.fieldSource;
    final pinned = await fields?.pinnedNotes();
    final recent = await session.ops?.recentlyModified(
      limit: appleWidgetNoteLimit,
    );
    for (final note in [...?pinned, ...?recent]) {
      if (!note.isDir && p.extension(note.path).toLowerCase() == '.md') {
        paths.add(note.path);
      }
    }
    return <String>{...paths}.take(appleWidgetNoteLimit).toList();
  }
}
