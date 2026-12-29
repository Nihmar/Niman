// The surface's connection to the platform's keyboard (#245, phase 3).
//
// A `DeltaTextInputClient` over the note's `SourceBuffer`, and the one rule
// that keeps the two copies of the note — ours and the platform's — saying the
// same thing: **the platform is told every local change at once**, the way
// `EditableText` tells it (`_updateRemoteEditingValueIfNeeded`).
//
// That rule replaces an earlier one that tried to spare the platform channel
// the note's text by not echoing, and every device bug the surface had came
// from the difference: a tap the platform never heard of was a keystroke typed
// at the old caret and a backspace that deleted nothing; a local deletion the
// platform had not heard of came back with its next delta. And the saving was
// not real: Android's `TextEditingDelta.toJSON` sends `oldText` — the whole
// note — with every delta anyway, so a delta is never "one character" on the
// channel. What the rule costs is one `setEditingState` per *local* change (a
// tap, a key the surface handles, an undo); what arrives from the platform is
// never sent back unless the note stored something else (a `\n` written as the
// note's `\r\n`).
//
// And the platform does not hold the note: it holds a **window** of it, a few
// thousand characters of whole lines around the caret (§8.7.1). An IME reads
// the words around the caret and nothing else, and a whole note on the channel
// is a whole note encoded, sent, decoded and — on Android and Windows, whose
// deltas carry `oldText` — sent back, per keystroke: 7 ms of encoding alone at
// the 1 MB target, and a stress test at 22 MB spent 650 ms a keystroke. The
// window moves when the caret nears its edge; what the platform says is in
// window offsets, and is moved into the note's by the window's start.
//
// "What the platform has" is that window, kept as the value the platform was
// last told or last reported; it agrees with the note when the note's text over
// the same range is the same — a comparison the size of the window, not of the
// note.
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/diff/text_op.dart';
import 'package:niman/src/markdown/edit/delta_for_log.dart';
import 'package:niman/src/markdown/edit/edit_history.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/edit/value_diff.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/source_edit.dart';

/// What the surface does when the note's text changes.
typedef SourceEdited = void Function(SourceEdit edit);

/// The keyboard, wired to one note.
final class SourceInput implements DeltaTextInputClient {
  /// Wires [buffer] to the platform, reporting edits and caret moves outward.
  new({
    required this.buffer,
    required this.onEdited,
    required this.selection,
    required this.onSelection,
    required this.onTokenizer,
    this.onRecord,
    this.onNewline,
    this.onTyped,
    this.onSelector,
    this.onFloatingCursor,
    this.reach,
  });

  /// How far the platform's window may reach around a caret at an offset:
  /// the note's offsets `[start, end)` it stays inside — a side-by-side
  /// column's (#729), so a keyboard reading the words before the caret
  /// finds the column's and not the fences or the column beside it. Null,
  /// or an answer of the whole note, for no bound.
  final (int, int) Function(int caret)? reach;

  /// The frames this surface's edits are logged under.
  static const AppLogger _log = AppLogger(name: 'edit');

  /// The note being edited.
  final SourceBuffer buffer;

  /// Called after every edit the platform asked for, so the view can repaint.
  final SourceEdited onEdited;

  /// Called after an edit is applied, with what it replaced and what the note
  /// stored in its place, so a history can undo it.
  final void Function(EditRecord record)? onRecord;

  /// Asked when the platform types a line break over `[start, end)`: true when
  /// the surface put in something of its own instead (the next list marker),
  /// in which case the platform's line break is not applied and the platform
  /// is told what the note now says.
  final bool Function(int start, int end)? onNewline;

  /// Asked when the platform types `inserted` over `[start, end)` outside a
  /// composition — a keystroke, or the soft keyboard's delete: true when the
  /// surface made an edit of its own instead (a bracket's pair), in which
  /// case the platform's is not applied and it is told what the note says.
  final bool Function(int start, int end, String inserted)? onTyped;

  /// Asked for what macOS and iOS ask of a text field by name — the text
  /// system's `moveToBeginningOfLine:`, `deleteWordBackward:` (#1351).
  final void Function(String selector)? onSelector;

  /// Given what iOS reports of the floating cursor — the space bar held down
  /// as a trackpad: where the finger is, from its start to its end (#1399).
  final void Function(RawFloatingCursorPoint point)? onFloatingCursor;

  /// Where the caret is now.
  final SelectionModel Function() selection;

  /// Where the caret goes when the platform moves it.
  final ValueChanged<SelectionModel> onSelection;

  /// The tokenizer the edits have to be handed to, so a keystroke re-tokenizes
  /// the edited lines and nothing else.
  final void Function(SourceEdit edit, SourceBuffer buffer) onTokenizer;

  TextInputConnection? _connection;

  /// Whether the last platform edit was refused by the note's guard.
  bool _refused = false;

  /// Whether the platform currently has this surface attached.
  bool get isAttached => _connection?.attached ?? false;

  /// The range the IME is composing, in note offsets, or empty.
  ///
  /// The platform's to set: it arrives with a delta and goes back with every
  /// echo, because an echo without it ends the composition (§6.3.3). A local
  /// caret move ends it on this side too.
  TextRange get composing => _composing;
  TextRange _composing = TextRange.empty;

  /// The size the last whole-value update carried, for the perf trace.
  int lastWholeLength = 0;

  /// How many deltas have been applied.
  int deltaCount = 0;

  /// How many times the platform's copy had to be told the note again because
  /// it disagreed — a stored line ending, a range outside the note.
  int resyncs = 0;

  /// Whether local changes are held back (a mouse drag in progress: the
  /// platform needs the selection it ends with, not every one on the way).
  bool get holdSync => _holdSync;
  set holdSync(bool hold) {
    _holdSync = hold;
    if (!hold) _sync();
  }

  bool _holdSync = false;

  /// Whether an update from the platform is being applied: what the surface
  /// writes while it is — a list's next marker, a bracket's pair — is told to
  /// the platform once, when the update is done, with what the platform said
  /// (#1376). Told as it is written it was told twice, the same window.
  bool _updating = false;

  /// How far the platform's window reaches on each side of the caret, before
  /// it is widened to whole lines.
  static const int windowReach = 2048;

  /// How near the window's edge the caret may come before the window moves.
  static const int windowMargin = 256;

  /// Where the platform's window starts in the note.
  int get windowStart => _windowStart;
  int _windowStart = 0;

  /// What the platform holds, in window offsets, or null when that is not
  /// known (never told, or told something this side has lost track of).
  TextEditingValue? get remote => _remote;
  TextEditingValue? _remote;

  /// The note's revision when [_remote] was last seen to agree with it: until
  /// the note changes, there is nothing to compare.
  int _agreedRevision = -1;

  /// The window before the last move, for a delta the platform built before
  /// it heard of the move: it names that window's text, and its offsets are
  /// that window's.
  int _previousStart = 0;
  String? _previousText;

  /// What moved the note under the window before the last change of it, when
  /// that was an edit made elsewhere ([outside]).
  TextOp? _previousEdit;

  /// Opens the connection for the view [viewId] the surface is drawn in, or,
  /// when it is open, asks for the keyboard again.
  ///
  /// The view is not optional in practice: the Windows embedder refuses a
  /// client without one ("Could not set client, view ID is null") and every
  /// `setEditingState` after that fails. And `show` on every call, because a
  /// keyboard the user put away (Android's back button) leaves the connection
  /// open: attaching once is not asking every time.
  void attach({int? viewId}) {
    if (isAttached) {
      _connection!.show();
      return;
    }
    _log.info('attach: connecting the keyboard to the note (view $viewId)');
    _composing = TextRange.empty;
    _connection = TextInput.attach(
      this,
      TextInputConfiguration(
        viewId: viewId,
        inputType: TextInputType.multiline,
        inputAction: TextInputAction.newline,
        enableDeltaModel: true,
      ),
    )..show();
    _remote = null;
    _sync();
  }

  /// Closes the connection.
  void detach() {
    if (_connection != null) _log.info('detach: the surface lost focus');
    _connection?.close();
    _connection = null;
    _composing = TextRange.empty;
  }

  /// Tells the platform about a change this side made — a caret move, an edit
  /// the surface applied itself, an undo, a note replaced underneath.
  ///
  /// Sent **now**, before the platform can speak again, so its next delta is
  /// built on a copy that already has the change. Sending the same state twice
  /// costs nothing: `_sync` compares what the platform has and stays silent.
  void sendSelection() {
    _composing = TextRange.empty;
    _sync();
  }

  /// [edit], made elsewhere, is in the note: the window and the composition
  /// follow the text they stand on, and the platform is told where the edit is
  /// in its window. What it says before it hears of it is moved past the edit.
  void outside(TextOp edit) {
    final composing = _validComposing();
    if (composing.isValid) {
      _composing = TextRange(
        start: edit.map(composing.start, pushed: true),
        end: edit.map(composing.end),
      );
    }
    final (from, to) = edit.reach ?? (0, 0);
    if (to <= _windowStart) {
      final by = edit.map(_windowStart, pushed: true) - _windowStart;
      _windowStart += by;
      _previousText = null;
    } else if (from < _windowStart + (_remote?.text.length ?? 0)) {
      _previousStart = _windowStart;
      _previousText = _remote?.text;
      _previousEdit = edit;
      _remote = null;
    }
    _agreedRevision = -1;
    _sync();
  }

  /// Tells the platform what it should hold, when that is not what it holds.
  void _sync() {
    if (!isAttached || _holdSync || _updating) return;
    final value = _valueToSend();
    if (value == null) return;
    _connection!.setEditingState(value);
  }

  /// The value the platform should be told, or null when it already holds it;
  /// the value is taken as what it holds from here on.
  TextEditingValue? _valueToSend() {
    final caret = selection().clampTo(buffer.length);
    final current = _remote;
    int start;
    String text;
    if (current != null && _agrees(current) && _keeps(caret)) {
      start = _windowStart;
      text = current.text;
    } else {
      final (from, to) = _windowAround(caret);
      start = from;
      text = buffer.substring(from, to);
    }
    final value = TextEditingValue(
      text: text,
      selection: _toWindow(caret, start, text.length),
      composing: _composingIn(start, text.length),
    );
    if (current != null && start == _windowStart && current == value) {
      return null;
    }
    if (current != null && start != _windowStart) {
      _previousStart = _windowStart;
      _previousText = current.text;
      _previousEdit = null;
    }
    _windowStart = start;
    _remote = value;
    _agreedRevision = buffer.revision;
    return value;
  }

  /// Whether [value] still says what the note says over the window.
  bool _agrees(TextEditingValue value) {
    if (_agreedRevision == buffer.revision) return true;
    final end = _windowStart + value.text.length;
    if (end > buffer.length) return false;
    if (buffer.substring(_windowStart, end) != value.text) return false;
    _agreedRevision = buffer.revision;
    return true;
  }

  /// Whether the window can stay where it is for [caret]: the caret is inside
  /// it, away from an edge that is not the note's — or the IME is composing,
  /// and moving the window under a composition ends it.
  bool _keeps(SelectionModel caret) {
    final end = _windowStart + (_remote?.text.length ?? 0);
    final at = caret.extent;
    if (at < _windowStart || at > end) return false;
    final bounds = reach?.call(at);
    if (bounds != null && (_windowStart < bounds.$1 || end > bounds.$2)) {
      return false;
    }
    if (_validComposing().isValid && !_validComposing().isCollapsed) {
      return true;
    }
    final roomBefore = _windowStart == 0 || at - _windowStart >= windowMargin;
    final roomAfter = end == buffer.length || end - at >= windowMargin;
    return roomBefore && roomAfter;
  }

  /// The window for [caret]: [windowReach] on each side of it, the selection's
  /// other end too when it is near, widened to whole lines when they are not
  /// long, and never splitting a line break or a surrogate pair.
  (int, int) _windowAround(SelectionModel caret) {
    final (from, to) = _unboundedAround(caret);
    final bounds = reach?.call(caret.extent);
    if (bounds == null) return (from, to);
    return (math.max(from, bounds.$1), math.min(to, bounds.$2));
  }

  /// [_windowAround] before [reach] bounds it.
  (int, int) _unboundedAround(SelectionModel caret) {
    final length = buffer.length;
    if (length <= 2 * windowReach) return (0, length);
    var from = caret.extent - windowReach;
    var to = caret.extent + windowReach;
    if ((caret.anchor - caret.extent).abs() <= 2 * windowReach) {
      from = math.min(from, caret.anchor - windowReach ~/ 4);
      to = math.max(to, caret.anchor + windowReach ~/ 4);
    }
    from = math.max(0, from);
    to = math.min(length, to);
    // Whole lines, when the line's start is not far: an IME reading the words
    // before the caret should find a line's start there, not half a word.
    final lineStart = buffer.offsetOfLine(buffer.lineOf(from));
    if (from - lineStart <= windowReach ~/ 2) from = lineStart;
    final nextLine = buffer.lineOf(to) + 1;
    if (to < length && nextLine < buffer.lineCount) {
      final lineEnd = buffer.offsetOfLine(nextLine);
      if (lineEnd - to <= windowReach ~/ 2) to = lineEnd;
    }
    from = _snapUnit(buffer.snapOutOfTerminator(from), back: true);
    to = _snapUnit(buffer.snapOutOfTerminator(to, forward: true), back: false);
    return (from, to);
  }

  /// [offset], moved off the middle of a surrogate pair.
  int _snapUnit(int offset, {required bool back}) {
    if (offset <= 0 || offset >= buffer.length) return offset;
    final unit = buffer.substring(offset, offset + 1).codeUnitAt(0);
    if (unit < 0xDC00 || unit > 0xDFFF) return offset;
    return back ? offset - 1 : offset + 1;
  }

  /// [caret] in the offsets of a window at [start], [length] long, each end
  /// clamped into it: the platform cannot hold a selection it has not the text
  /// of.
  static TextSelection _toWindow(SelectionModel caret, int start, int length) {
    int inside(int offset) => (offset - start).clamp(0, length);
    return TextSelection(
      baseOffset: inside(caret.anchor),
      extentOffset: inside(caret.extent),
    );
  }

  /// The composing range in the offsets of a window at [start], when it lies
  /// in the window.
  TextRange _composingIn(int start, int length) {
    final range = _validComposing();
    if (!range.isValid) return TextRange.empty;
    if (range.start < start || range.end > start + length) {
      return TextRange.empty;
    }
    return TextRange(start: range.start - start, end: range.end - start);
  }

  /// The composing range, when it is still inside the note.
  TextRange _validComposing() {
    final range = _composing;
    if (!range.isValid || range.isCollapsed || range.end > buffer.length) {
      return TextRange.empty;
    }
    return range;
  }

  /// `[from, to)` as the note can take it: never between a `\r` and its `\n`,
  /// nor between the two halves of a surrogate pair (#1353).
  ///
  /// The platform addresses the whole text, line endings included, and counts
  /// in code units: a keyboard that deletes one of them is asking for half of
  /// an emoji, and a note holding half of one is saved as U+FFFD. A range is
  /// widened to take the whole of what it touches; an insertion — a collapsed
  /// range — is not a range to widen, and goes to one place, before the break
  /// or the pair.
  (int, int) _whole(int from, int to) {
    if (from == to) {
      final at = _beforePair(buffer.snapOutOfTerminator(from));
      return (at, at);
    }
    return (
      _beforePair(buffer.snapOutOfTerminator(from)),
      _afterPair(buffer.snapOutOfTerminator(to, forward: true)),
    );
  }

  int _beforePair(int offset) =>
      buffer.splitsPair(offset) ? offset - 1 : offset;

  int _afterPair(int offset) => buffer.splitsPair(offset) ? offset + 1 : offset;

  /// Applies `[start, end)` → [inserted] to the note, and says whether the
  /// note now holds exactly what the platform does (it does not when a line
  /// break was stored as the note's own line ending).
  ///
  /// [composing] says the edit is an IME's composition at work: the history
  /// folds it into the step of the composition (#1337).
  bool _replace(
    int from,
    int to,
    String inserted,
    SelectionModel caret, {
    bool composing = false,
  }) {
    final (start, end) = _whole(from, to);
    final before = buffer.length;
    final selectionBefore = selection();
    final removed = removalOf(buffer, start, end, inserted);
    final edit = buffer.replaceRange(start, end, inserted);
    // The note's guard said no: the note is what it was, and the platform is
    // told so.
    if (edit.refused) {
      _refused = true;
      return false;
    }
    onTokenizer(edit, buffer);
    final stored = buffer.length - before + (end - start);
    final exact = start == from && end == to && stored == inserted.length;
    // A caret the platform computed against its own copy is off by what the
    // note stored differently; the note's own arithmetic is not.
    final landed = (exact ? caret : SelectionModel.at(start + stored)).clampTo(
      buffer.length,
    );
    // The history gets what the note *stored* — a line break as the note's
    // own `\r\n` — or an undo takes away the wrong number of characters.
    onRecord?.call(
      EditRecord(
        start: start,
        removed: removed.text,
        held: removed.held,
        inserted: buffer.substring(start, start + stored),
        selectionBefore: selectionBefore,
        selectionAfter: landed,
        composing: composing,
      ),
    );
    onSelection(landed);
    onEdited(edit);
    return exact;
  }

  // -------------------------------------------------------- TextInputClient

  /// The window the platform holds — or, when that is not known, the one it
  /// will be told (the framework asks for this to tell it).
  @override
  TextEditingValue? get currentTextEditingValue {
    _valueToSend();
    return _remote;
  }

  /// What the platform's copy says, as this side knows it — the window it was
  /// told or reported, or the one it would be told.
  TextEditingValue get _platformValue {
    final current = _remote;
    if (current != null) return current;
    _valueToSend();
    return _remote!;
  }

  @override
  AutofillScope? get currentAutofillScope => null;

  @override
  void updateEditingValue(TextEditingValue value) {
    // The whole-value path: an embedder that does not speak deltas. The note
    // is changed by the smallest range the two texts differ in, so a keystroke
    // is still one edit and one undo step rather than a whole note replaced.
    lastWholeLength = value.text.length;
    _log.debug('whole value: ${value.text.length} chars');
    final ours = _platformValue.text;
    final start = _windowStart;
    final theirs = value.text;
    _updating = true;
    try {
      _applyValue(ours, theirs, value, start);
    } finally {
      _updating = false;
    }
    _composing = _shifted(value.composing, start);
    _platformNowHas(value);
  }

  /// Applies the platform's whole [value], over [ours] — the window at
  /// [start] as this side held it — to the note.
  void _applyValue(
    String ours,
    String theirs,
    TextEditingValue value,
    int start,
  ) {
    if (ours != theirs) {
      final diff = diffValues(
        ours,
        theirs,
        caret: value.selection.isValid && value.selection.isCollapsed
            ? value.selection.extentOffset
            : null,
      );
      final (from, to) = (start + diff.start, start + diff.end);
      // The keystroke hooks are the delta path's own: a whole value that is
      // an Enter or a typed character gets the list's continuation and the
      // bracket's pair, whichever way the platform reports it (#1354).
      if (diff.inserted == '\n' && (onNewline?.call(from, to) ?? false)) {
        // The note says something else than the platform now; told below.
      } else if (!_composes(value.composing) &&
          (onTyped?.call(from, to, diff.inserted) ?? false)) {
        // Likewise.
      } else {
        _replace(
          from,
          to,
          diff.inserted,
          _caretOf(value.selection, start),
          composing: _composesAt(
            from,
            to,
            composesAfter: _composes(value.composing),
          ),
        );
      }
    } else {
      _reportSelection(
        _platformSelection(value.selection, start, value.text.length),
      );
    }
  }

  @override
  void updateEditingValueWithDeltas(List<TextEditingDelta> deltas) {
    if (deltas.isEmpty) return;
    _updating = true;
    _refused = false;
    final TextEditingValue? value;
    try {
      value = _applyDeltas(deltas);
    } finally {
      _updating = false;
    }
    _platformNowHas(value);
  }

  /// Applies [deltas] to the note: what the platform holds after them, or
  /// null when this side cannot say.
  TextEditingValue? _applyDeltas(List<TextEditingDelta> deltas) {
    _log.debug(
      'deltas: ${deltas.map(deltaForLog).join(", ")} '
      '(ours ${buffer.length}, caret ${selection().extent})',
    );
    var known = true;
    var value = _platformValue;
    // Whether the note stored something earlier in this batch the platform
    // does not have — a `\n` as the note's `\r\n` — so that the platform's
    // offsets in the next delta are a unit short of the note's (#1374).
    var drifted = false;
    // The app's selection when the batch arrived. A platform edit that covers
    // the whole of its copy is read against this one: the platform moves its
    // own selection onto that copy's edge as it prepares the edit (Android's
    // `BaseInputConnection.replaceTextInternal` selects where the replacement
    // lands *before* it replaces the selection), and each of the two spans it
    // moves is reported as a delta ahead of the edit. Read per delta, a Select
    // all is collapsed by those and the edit takes the window instead of the
    // note (#1097).
    final wide = selection().clampTo(buffer.length);
    for (final delta in deltas) {
      deltaCount++;
      // Which window the platform built this delta on: the one it holds, or
      // the one before a move it had not heard of yet.
      var origin = _windowStart;
      TextOp? late;
      if (delta.oldText != value.text) {
        if (delta.oldText == _previousText) {
          origin = _previousStart;
          late = _previousEdit;
        } else {
          // Neither: its range is applied to our window — as `EditableText`
          // applies it to its own value — and the platform is told the result.
          _log.warning(
            'platform copy ${delta.oldText.length} chars, '
            'ours ${value.text.length}',
          );
        }
        known = false;
      }
      final (from, to, inserted) = switch (delta) {
        TextEditingDeltaInsertion() => (
          delta.insertionOffset,
          delta.insertionOffset,
          delta.textInserted,
        ),
        TextEditingDeltaDeletion() => (
          delta.deletedRange.start,
          delta.deletedRange.end,
          '',
        ),
        TextEditingDeltaReplacement() => (
          delta.replacedRange.start,
          delta.replacedRange.end,
          delta.replacementText,
        ),
        _ => (-1, -1, ''),
      };
      var (start, end) = drifted && known && from >= 0
          ? (
              _noteOffset(delta.oldText, origin, from),
              _noteOffset(delta.oldText, origin, to),
            )
          : (origin + from, origin + to);
      if (late != null) (start, end) = (late.map(start), late.map(end));
      // A selection wider than the window reaches the platform clamped, and
      // what it types over is the part it holds: over the whole of it, in the
      // note — select all and type is the note replaced, not a window of it.
      //
      // Only the app's selection says how far that reaches. The platform's own
      // Select all — a range on the window it holds — is read as the note
      // wherever it is reported ([_platformSelection]), so the deletion after
      // it finds the note selected here (#753). A selection that merely equals
      // the window — the caret near the note's end, selected from the window's
      // first line down to it — is that range and no more (#758). And an edit
      // of the platform's whole copy while the app's selection is smaller is
      // the two out of step: the platform's own range is applied, and it is
      // told the result.
      final held = _toWindow(wide, origin, delta.oldText.length);
      if (!wide.isCollapsed &&
          delta is! TextEditingDeltaNonTextUpdate &&
          from == held.start &&
          to == held.end) {
        (start, end) = (wide.start, wide.end);
      }
      if (delta is TextEditingDeltaNonTextUpdate) {
        _reportSelection(
          _platformSelection(delta.selection, origin, delta.oldText.length),
        );
      } else if (from < 0 || end < start || end > buffer.length) {
        _log.warning('edit $start..$end outside the note (${buffer.length})');
        known = false;
        break;
      } else if (start == end && inserted.isEmpty) {
        _reportSelection(
          _platformSelection(delta.selection, origin, delta.oldText.length),
        );
      } else if (inserted == '\n' && (onNewline?.call(start, end) ?? false)) {
        known = false;
      } else if (!_composes(delta.composing) &&
          (onTyped?.call(start, end, inserted) ?? false)) {
        known = false;
      } else {
        final caret = late != null
            ? SelectionModel.at(start + inserted.length)
            : drifted && known
            ? _noteCaret(delta.selection, delta.apply(value).text, origin)
            : _caretOf(delta.selection, origin);
        final exact = _replace(
          start,
          end,
          inserted,
          caret,
          composing: _composesAt(
            start,
            end,
            composesAfter: _composes(delta.composing),
          ),
        );
        if (!exact) drifted = true;
        // A refused edit leaves the note unlike what the platform holds
        // after it: the platform is told what the note says.
        if (_refused) known = false;
      }
      _composing = _shifted(delta.composing, origin);
      if (known) value = delta.apply(value);
    }
    return known ? value : null;
  }

  /// The note's offset for [offset] of [copy], the platform's text for the
  /// window at [origin], when the note stored some of its `\n` as `\r\n`
  /// that [copy] holds as one unit (#1374): the two are walked together, the
  /// note's extra `\r` skipped.
  int _noteOffset(String copy, int origin, int offset) {
    if (offset <= 0) return origin + offset;
    var breaks = 0;
    for (var at = 0; at < offset && at < copy.length; at++) {
      if (copy.codeUnitAt(at) == 0x0A) breaks++;
    }
    final room = math.min(buffer.length - origin, offset + breaks + 1);
    final ours = buffer.substring(origin, origin + room);
    var note = 0;
    var theirs = 0;
    while (theirs < offset && note < ours.length) {
      final extra =
          ours.codeUnitAt(note) == 0x0D &&
          theirs < copy.length &&
          copy.codeUnitAt(theirs) == 0x0A &&
          note + 1 < ours.length &&
          ours.codeUnitAt(note + 1) == 0x0A;
      if (extra) {
        note++;
      } else {
        note++;
        theirs++;
      }
    }
    return origin + note;
  }

  /// [selection], a platform selection on [copy], in note offsets
  /// ([_noteOffset]).
  SelectionModel _noteCaret(TextSelection selection, String copy, int origin) =>
      selection.isValid
      ? SelectionModel(
          anchor: _noteOffset(copy, origin, selection.baseOffset),
          extent: _noteOffset(copy, origin, selection.extentOffset),
        )
      : this.selection();

  /// The selection a platform update reports on a copy [length] long at
  /// [origin], in note offsets — the whole note when it is the platform's own
  /// Select all of a window ([_selectsAll]).
  SelectionModel _platformSelection(
    TextSelection selection,
    int origin,
    int length,
  ) => _selectsAll(selection, length)
      ? SelectionModel(anchor: 0, extent: buffer.length)
      : _caretOf(selection, origin);

  /// Whether [selection] spans all the platform holds — a copy [length] long
  /// — of a note it holds a window of: the platform's own Select all —
  /// Android's, from the keyboard or the selection's menu — which knows only
  /// its copy, and means the note (#540). No selection the platform makes
  /// otherwise spans its whole copy: the handles are the app's.
  bool _selectsAll(TextSelection selection, int length) =>
      length > 0 &&
      length < buffer.length &&
      selection.isValid &&
      selection.start == 0 &&
      selection.end == length;

  /// Whether an update that composes [composing] is part of a composition,
  /// which an IME may still change: a bracket in it is not typed yet.
  static bool _composes(TextRange composing) =>
      composing.isValid && !composing.isCollapsed;

  /// Whether an edit of `[start, end)` is the IME's composition at work: it
  /// leaves text composing ([composesAfter]), or it replaces text the last
  /// update left composing — the commit of a word (#1337).
  bool _composesAt(int start, int end, {required bool composesAfter}) =>
      composesAfter ||
      (!_composing.isCollapsed &&
          start >= _composing.start &&
          end <= _composing.end);

  /// [range], a platform range in a window at [origin], in note offsets.
  static TextRange _shifted(TextRange range, int origin) =>
      range.isValid && !range.isCollapsed
      ? TextRange(start: origin + range.start, end: origin + range.end)
      : TextRange.empty;

  /// Records what the platform's copy holds after an update it sent — [value],
  /// or null when this side cannot say — and tells it the note where that is
  /// not what the note holds: a line break stored as `\r\n`, a list marker the
  /// surface added, a delta built on a copy that was not ours.
  void _platformNowHas(TextEditingValue? value) {
    _remote = value;
    _agreedRevision = -1;
    if (value == null) {
      resyncs++;
      _sync();
      return;
    }
    final agreed = _agrees(value);
    if (!agreed) resyncs++;
    // Sends only what differs — nothing, for an update applied as it came.
    _sync();
  }

  /// Reports [next] when the caret really moved.
  void _reportSelection(SelectionModel next) {
    final current = selection();
    if (next.anchor == current.anchor && next.extent == current.extent) return;
    onSelection(next.clampTo(buffer.length));
  }

  /// The caret a platform update carries, when it carries a usable one — the
  /// platform sends `-1..-1` in its non-text updates, and that is not a caret.
  ///
  /// Not checked against the note's length here: a delta's caret is where it
  /// lands *after* the edit, and this is asked before the edit is applied — a
  /// keystroke at the end of the note carries a caret one past the text as it
  /// stands, and throwing that away left the caret behind every character
  /// typed there. It is clamped once the edit is in.
  SelectionModel _caretOf(TextSelection selection, int origin) =>
      selection.isValid
      ? SelectionModel(
          anchor: origin + selection.baseOffset,
          extent: origin + selection.extentOffset,
        )
      : this.selection();

  @override
  void performAction(TextInputAction action) {
    // Nothing to do for `newline`: the line break has already arrived as text.
    // The Linux and Windows embedders insert `\n`, send it as a delta and
    // *then* call this action (`fl_text_input_handler.cc`,
    // `text_input_plugin.cc`), and an IME commits it the same way — so
    // inserting here as well is one Enter becoming two lines. `EditableText`
    // does nothing here for a multiline field either.
    _log.debug('action: $action');
  }

  @override
  void performPrivateCommand(String action, Map<String, dynamic> data) {}

  @override
  void updateFloatingCursor(RawFloatingCursorPoint point) =>
      onFloatingCursor?.call(point);

  @override
  void showAutocorrectionPromptRect(int start, int end) {}

  // The rest of the client surface is not something a note-shaped field does;
  // each is a no-op rather than a decision (Flutter's own defaults, spelled out
  // because `implements` does not inherit them).
  @override
  bool onFocusReceived() => true;

  @override
  void showToolbar() {}

  @override
  void insertContent(KeyboardInsertedContent content) {
    // A keyboard's rich content arrives as bytes and a MIME type, not as text:
    // a note is text, so what lands is the URI the platform offered.
    final caret = selection().clampTo(buffer.length);
    _replace(
      caret.start,
      caret.end,
      content.uri,
      SelectionModel.at(caret.start + content.uri.length),
    );
    sendSelection();
  }

  @override
  void performSelector(String selectorName) => onSelector?.call(selectorName);

  @override
  void insertTextPlaceholder(Size size) {}

  @override
  void removeTextPlaceholder() {}

  @override
  void didChangeInputControl(
    TextInputControl? oldControl,
    TextInputControl? newControl,
  ) {}

  @override
  void connectionClosed() {
    // The next tap opens it again (`attach` answers a closed connection by
    // opening a new one) — once the framework has let go of this one, which
    // it does only when told, the way `EditableText` tells it.
    _connection?.connectionClosedReceived();
    _connection = null;
    _composing = TextRange.empty;
    _log.info('the platform closed the input connection');
  }

  /// Tells the IME where the note is on screen and where the caret is in it,
  /// so its candidate window and the phone's handles sit by the text.
  void setGeometry(Size size, Matrix4 transform, Rect caret) {
    if (!isAttached) return;
    if (size != _geometrySize || transform != _geometryTransform) {
      _geometrySize = size;
      _geometryTransform = transform;
      _connection!.setEditableSizeAndTransform(size, transform);
    }
    if (caret != _geometryCaret) {
      _geometryCaret = caret;
      _connection!.setCaretRect(caret);
    }
  }

  Size? _geometrySize;
  Matrix4? _geometryTransform;
  Rect? _geometryCaret;
}
