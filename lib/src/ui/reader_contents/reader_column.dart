/// The right column of the notes' window, which is a reader's while its file
/// is on stage: its panel stands in the side panel's place, and the side
/// panel, which speaks of notes, is not there at all.
///
/// The shell owns the column and says what it needs to know: whether the
/// window is one where a reader can take it (one pane, no full screen, no
/// Zen), how wide the pane would be with the column free, which file is on
/// stage and whether the side panel is open. A reader's pane claims the
/// column for its file: `reader` is the claim on stage, and `held` that claim
/// when it has something to draw there.
///
/// What decides whether the panel fits is the window, never the pane as it
/// is laid out. The pane is wider once the side panel gives way, and a
/// number read from it would change with the answer it was asked for.
library;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';

/// One reader's hold on the column.
final class ReaderColumnClaim {
  /// A claim of the file at [path] for [contents], on a [phone] or not.
  new({
    required this.contents,
    required this.path,
    required this.phone,
    required this.look,
    this.toggle,
  });

  /// The reader's panel.
  final ReaderContents contents;

  /// The file the panel is for: it changes as the file is renamed or moved
  /// while its tab stays open.
  String path;

  /// Whether the device is a phone, which has no panel beside the text.
  bool phone;

  /// The panel's look.
  ThemeData look;

  /// Shows the panel, or puts it away, from the reader's own place in the
  /// tree: where there is no room beside the text it opens over it, or as a
  /// sheet.
  final VoidCallback? toggle;
}

/// The column, as the shell and the readers see it.
final class ReaderColumn extends ChangeNotifier {
  /// A column that holds nothing, and is not enabled until [bind]ed.
  new();

  bool Function() _enabled = _never;
  double Function() _across = _nothing;
  String? Function() _active = _none;
  bool Function() _open = _never;
  final List<ReaderColumnClaim> _claims = [];
  bool _announcing = false;
  bool _disposed = false;

  static bool _never() => false;
  static double _nothing() => 0;
  static String? _none() => null;

  /// Tells it what only the shell knows: whether a panel can take the
  /// column ([enabled]), how wide the pane is with the column free
  /// ([across]), the path of the file on stage ([active]), and whether the
  /// side panel is open for the notes ([open]), which a reader's panel starts
  /// from.
  void bind({
    required bool Function() enabled,
    required double Function() across,
    required String? Function() active,
    bool Function() open = _never,
  }) {
    _enabled = enabled;
    _across = across;
    _active = active;
    _open = open;
  }

  /// Whether a panel can take the column now.
  bool get enabled => _enabled();

  /// How wide the pane is with the column free: what the room beside the
  /// text is judged by.
  double get across => _across();

  /// Whether a reader's panel nobody has opened or shut yet is open.
  bool get open => _open();

  /// Claims the column for [contents], the panel of the file at [path].
  ReaderColumnClaim claim(
    ReaderContents contents, {
    required String path,
    required bool phone,
    required ThemeData look,
    VoidCallback? toggle,
  }) {
    final claim = ReaderColumnClaim(
      contents: contents,
      path: path,
      phone: phone,
      look: look,
      toggle: toggle,
    );
    contents.addListener(notifyListeners);
    _claims.add(claim);
    changedLater();
    return claim;
  }

  /// Brings [claim] up to date with what its reader is now: one place for all
  /// that can change while the reader stays. The shell is told, once the
  /// frame is done, when something did.
  void update(
    ReaderColumnClaim claim, {
    required String path,
    required bool phone,
    required ThemeData look,
  }) {
    if (claim.path == path && claim.phone == phone && claim.look == look) {
      return;
    }
    claim
      ..path = path
      ..phone = phone
      ..look = look;
    changedLater();
  }

  /// Lets go of [claim].
  void release(ReaderColumnClaim claim) {
    claim.contents.removeListener(notifyListeners);
    _claims.remove(claim);
    changedLater();
  }

  /// The claim of the file on stage that can have the column: the last one,
  /// where the column is enabled.
  ReaderColumnClaim? get _onStage {
    if (!enabled) return null;
    final active = _active();
    if (active == null) return null;
    for (final claim in _claims.reversed) {
      if (claim.path == active) return claim;
    }
    return null;
  }

  /// Whether the column is [claim]'s to draw the panel in: the reader draws
  /// no panel of its own beside the text while it is, and draws it there
  /// whenever it is not, so a panel it says is shown always has a place.
  bool owns(ReaderColumnClaim claim) => identical(_onStage, claim);

  /// The claim of the file on stage, whose column it is, whether its panel
  /// shows or not. Null when a note is there, or the window is not one a
  /// reader's panel can take the column of: then it is the side panel's.
  ///
  /// The panel is fitted to the column's width first, so that this and the
  /// reader's own pane answer from the one number.
  ReaderColumnClaim? get reader {
    final claim = _onStage;
    claim?.contents.fit(across, phone: claim.phone, unasked: open);
    return claim;
  }

  /// The [reader] whose panel stands in the column, or has its place kept
  /// there while its file is read; null while the column is free.
  ReaderColumnClaim? get held {
    final claim = reader;
    if (claim == null) return null;
    final contents = claim.contents;
    return contents.beside || contents.awaited ? claim : null;
  }

  /// Something changed that a build or an unmount did: the shell is told
  /// once the frame is done, as it cannot be while it is being built.
  void changedLater() {
    if (_announcing) return;
    _announcing = true;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        _announcing = false;
        if (!_disposed) notifyListeners();
      })
      ..ensureVisualUpdate();
  }

  /// What [enabled] answers may have changed: a place came over the pane or
  /// went. The shell hears of it only where a reader's panel could change
  /// with it; with no reader open there is nothing to tell.
  void enabledChanged() {
    if (_claims.isNotEmpty) changedLater();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final claim in _claims) {
      claim.contents.removeListener(notifyListeners);
    }
    _claims.clear();
    super.dispose();
  }
}

/// The column, for the readers in the panes below.
final class ReaderColumnScope extends InheritedWidget {
  /// Gives [column] to [child].
  const new({required this.column, required super.child, super.key});

  /// The column.
  final ReaderColumn column;

  /// The column at [context]; null where no shell has one.
  static ReaderColumn? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ReaderColumnScope>()?.column;

  @override
  bool updateShouldNotify(ReaderColumnScope oldWidget) =>
      !identical(column, oldWidget.column);
}

/// The file a tab shows, for the reader in it. A tab keeps its reader through
/// a rename or a move, so the path it gives is followed.
final class ReaderColumnFile extends InheritedWidget {
  /// Says [path] is what [child] reads.
  const new({required this.path, required super.child, super.key});

  /// The file's absolute path.
  final String path;

  /// The path of the file read at [context]; null outside a tab.
  static String? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ReaderColumnFile>()?.path;

  @override
  bool updateShouldNotify(ReaderColumnFile oldWidget) => path != oldWidget.path;
}
