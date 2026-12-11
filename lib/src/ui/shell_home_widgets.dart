/// The home-screen widgets' side of the shell (issue #100, split out of
/// `shell.dart`): pushing the pinned notes and the todo snapshot out to
/// whatever the launcher has placed, and bringing a tap on one of them
/// back into the app.
///
/// It owns what that takes — the target subscription, the theme listener,
/// and the target pended across a library switch — so the shell starts
/// it, disposes it, and otherwise only answers the questions it asks.
library;

import 'dart:async';

import 'package:niman/src/core/app_theme.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/flashcards/deck_summary.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/todo/todo_store.dart';
import 'package:niman/src/ui/intent_features.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:niman/src/widget/apple_widgets_refresh.dart';
import 'package:niman/src/widget/study_widget.dart';
import 'package:niman/src/widget/widget_host.dart';
import 'package:niman/src/widget/widget_pin.dart';
import 'package:niman/src/widget/widget_placement.dart';
import 'package:niman/src/widget/widget_refresh.dart';
import 'package:niman/src/widget/widget_target.dart';
import 'package:niman/src/widget/widget_updater.dart';
import 'package:path/path.dart' as p;

const _log = AppLogger(name: 'widgets');

/// Keeps the home-screen widgets of the open library in step, and opens
/// what a tap on one of them points at.
final class ShellHomeWidgets {
  /// Creates the flow; the services outlive the shell, the callbacks read
  /// and drive the shell's live state.
  new({
    required this.controller,
    required this.targets,
    required this.updater,
    required this.host,
    required this.todoSnapshot,
    required this.decks,
    required this.openTodo,
    required this.openStudy,
    required this.openFeatures,
    required this.openNote,
    required this.mounted,
    required this.onTargetBlocked,
    this.onRequest,
    this.allows,
    this.unsaved,
  });

  /// Lets a tap through to the feature it opens, or says that it is off
  /// (#1109); null lets every tap through. A widget that is off is sent the
  /// off payload, but a tap on one placed before it went off can still
  /// arrive.
  final bool Function(LibraryFeature? feature)? allows;

  /// The open library's session (and the one a target switches away from).
  final LibrarySession controller;

  /// The open notes, written before a target switches libraries (#493).
  /// Null where none is wired (tests).
  final UnsavedTracker? unsaved;

  /// Taps on a placed widget, at launch and while running.
  final WidgetTargetService targets;

  /// Writes a widget's payload.
  final WidgetUpdater updater;

  /// Answers which widgets are actually placed.
  final WidgetHostService host;

  /// The todo list as it stands, or null while no library is open.
  final TodoSnapshot? Function() todoSnapshot;

  /// The library's flashcard decks, counted (#533); null while they are
  /// not, or outside a library. Asked only when a Study widget is placed.
  final Future<List<DeckSummary>?> Function() decks;

  /// Shows the todo list, wherever the layout keeps it.
  final void Function() openTodo;

  /// Shows Study (#533).
  final void Function() openStudy;

  /// Shows the Features settings (#1109): where the button of a widget
  /// that is off lands.
  final void Function() openFeatures;

  /// Opens a note by library-relative path, at an anchor when given.
  final void Function(String path, String? anchor) openNote;

  /// Whether the shell is still on screen: a push after it went is a
  /// no-op, and a target it can no longer open belongs to its successor.
  final bool Function() mounted;

  /// Says a target could not be followed because a note would not save: the
  /// shell shows the message the other ways out of a library show, so a tap
  /// on a widget that did nothing says why.
  final void Function() onTargetBlocked;

  /// Called when a tap on a widget asked for something to open, at launch
  /// or while running: the Features introduction (#1109) is not shown over
  /// a request from outside.
  final void Function()? onRequest;

  /// The target a library switch is carrying.
  ///
  /// Static because the switch is what tears this flow down: the shell
  /// the target came from is disposed mid-way and the shell the switch
  /// opens picks the target up from here, in [applyLaunchTarget].
  static WidgetTarget? _pending;

  StreamSubscription<WidgetTarget>? _taps;

  /// What the Apple widgets draw (#1495): the same three pushes, to the
  /// widgets of a platform that has no placed instances to push to.
  late final AppleWidgetRefresh _apple = AppleWidgetRefresh(
    session: controller,
    todos: todoSnapshot,
    decks: decks,
  );

  /// Starts listening: widget taps, and the theme the payloads wear.
  void start() {
    _taps = targets.targets.listen((target) {
      onRequest?.call();
      unawaited(applyTarget(target));
    });
    AppThemes.revision.addListener(pushAll);
    // A switch flipped here or brought by a sync: the widgets of a feature
    // that went off show it, and those that came back show their data.
    controller.librarySettings.features.addListener(pushAll);
  }

  /// Stops listening. The pended target is deliberately left alone — it
  /// belongs to the shell this one is making way for.
  Future<void> dispose() async {
    AppThemes.revision.removeListener(pushAll);
    controller.librarySettings.features.removeListener(pushAll);
    await _taps?.cancel();
  }

  /// Pushes the pinned notes to the note widgets reading this library
  /// (issue 6). The shell calls it on every session event: a note op
  /// bumps the revision.
  void pushNotes() {
    if (!mounted()) return;
    unawaited(_apple.request());
    unawaited(
      refreshNoteWidgets(
        session: controller,
        updater: updater,
        host: host,
        pinStore: const PlatformWidgetPinStore(),
        placement: const PlatformWidgetPlacementStore(),
      ),
    );
  }

  /// Pushes the latest todo snapshot to the todo widgets reading this
  /// library (issue 6). The shell calls it on every todo notification:
  /// every mutation and the initial open notify.
  void pushTodos() {
    unawaited(_apple.request());
    unawaited(
      refreshTodoWidgets(
        session: controller,
        snapshot: todoSnapshot(),
        updater: updater,
        host: host,
        placement: const PlatformWidgetPlacementStore(),
      ),
    );
  }

  /// Pushes both kinds: what a theme change (brightness or palette) asks
  /// for, since the payloads wear the resolved colors and so follow the
  /// app rather than the system night mode. Also what coming back from
  /// the background asks for — a widget placed while the app was away has
  /// no other trigger, the placement happening in the launcher with no
  /// Dart engine to hear about it. Both pushes are cheap no-ops when
  /// nothing is placed.
  void pushAll() {
    pushNotes();
    pushTodos();
    pushStudy();
  }

  /// Pushes the decks to the Study widgets reading this library (#533).
  /// The shell calls it whenever the decks are counted again: a grade, a
  /// deck changed, a sync.
  void pushStudy() {
    if (!mounted()) return;
    unawaited(_apple.request());
    unawaited(
      refreshStudyWidgets(
        session: controller,
        decks: decks,
        updater: updater,
        host: host,
        placement: const PlatformWidgetPlacementStore(),
      ),
    );
  }

  /// A tap on a widget that started the app (issue 6, cold start), or the
  /// target a library switch handed over.
  ///
  /// Asked for after the shell mounts rather than at app start: the
  /// target needs an open library, so a first run that has to pick one
  /// still runs the target after. A target pended across a switch is
  /// dropped when that open failed, so a dead target never haunts the
  /// next mount.
  Future<void> applyLaunchTarget() async {
    final pending = _pending;
    _pending = null;
    if (pending != null) {
      onRequest?.call();
      final current = controller.root;
      if (current != null &&
          p.normalize(pending.libraryPath) == p.normalize(current)) {
        _open(pending);
      } else {
        _log.debug('dropping widget target for a library that did not open');
      }
      return;
    }
    final target = await targets.consumeLaunchTarget();
    if (target == null) return;
    onRequest?.call();
    await applyTarget(target);
  }

  /// Opens [target]'s tab or note, switching libraries first when the
  /// widget points elsewhere (a widget never assumes the last-opened
  /// library).
  Future<void> applyTarget(WidgetTarget target) async {
    if (!mounted()) return;
    _log.debug(
      'target: ${target.kind.name} lib=${target.libraryPath} '
      'note=${target.notePath}',
    );
    final current = controller.root;
    if (current == null ||
        p.normalize(target.libraryPath) != p.normalize(current)) {
      // Another library. Its switch is a way out of this one, so the open
      // notes go to disk first (#493): a note that will not save keeps the
      // library the target was pointing away from, and the target with it.
      final failed = await saveBeforeLeaving(unsaved);
      if (failed != null) {
        _log.warning(
          'widget target left unopened: a note would not save ($failed)',
        );
        if (mounted()) onTargetBlocked();
        return;
      }
      if (!mounted()) return;
      // A slow switch tears the shell down mid-way, so the navigation
      // waits for the new shell — but a fast one completes before any
      // frame lands, and this shell survives. `mounted` tells the two
      // apart: a replacing frame would have disposed that state already,
      // so a still-mounted shell owns the navigation.
      _pending = target;
      await controller.switchTo(target.libraryPath);
      if (!mounted()) return;
      _pending = null;
      final now = controller.root;
      // A failed open lands on the home screen with the error instead —
      // the target dies with it rather than haunting the next mount.
      if (now != null && p.normalize(target.libraryPath) == p.normalize(now)) {
        _open(target);
      }
      return;
    }
    _open(target);
  }

  /// Runs [target]'s in-app open on the already-open library: the same
  /// tab/note the equivalent in-app control opens.
  void _open(WidgetTarget target) {
    if (!mounted()) return;
    if (allows?.call(featureOfWidgetTarget(target.kind)) == false) return;
    switch (target.kind) {
      case WidgetTargetKind.todo:
        openTodo();
      case WidgetTargetKind.study:
        openStudy();
      case WidgetTargetKind.features:
        openFeatures();
      case WidgetTargetKind.note:
        final note = target.notePath;
        if (note != null) openNote(note, target.anchor);
    }
  }
}
