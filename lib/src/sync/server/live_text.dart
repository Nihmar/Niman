import 'package:niman/src/diff/text_op.dart';

/// A note open on several devices at once, as one of them has it
/// (docs/records/shared-sync-server.md, "Live editing without a CRDT").
///
/// The server gives every batch of edits a number and hands it to all, in one
/// order. A device shows its own at once, and moves what comes past them; one
/// batch of its own is on its way at a time, and what is typed meanwhile
/// waits. Every device ends with the same text because every one moves the
/// same batches past the same others.
final class LiveText {
  /// [text] as it was after batch [rev]; [past] are the batches just before,
  /// which one still on its way may be based on.
  new(this.text, {this.rev = 0, List<TextOp> past = const []})
    : _past = [...past];

  /// The note here: what all agreed, and what was typed here since.
  String text;

  /// The last batch heard.
  int rev;

  /// The batches up to [rev], as they were applied.
  final List<TextOp> _past;

  TextOp? _sent;
  TextOp _unsent = TextOp.none;

  /// How many batches a text sent to somebody who joins carries with it; the
  /// server refuses one based on an older one (`overlap` there).
  static const int overlap = 50;

  /// How many are kept: those, and as many as pass between two texts.
  static const int _kept = 400;

  /// Whether all that was typed here has been heard back.
  bool get quiet => _sent == null && _unsent.isEmpty;

  /// The batch on its way, or null.
  TextOp? get sent => _sent;

  /// The text all agreed on at [rev].
  String get agreed =>
      quiet ? text : (_sent ?? TextOp.none).then(_unsent).inverse.apply(text);

  /// The last batches, for [LiveText.new]'s `past` on another device.
  List<TextOp> get past =>
      _past.sublist(_past.length > overlap ? _past.length - overlap : 0);

  /// The writer made the note say [now].
  void typed(String now) {
    if (now == text) return;
    _unsent = _unsent.then(TextOp.typed(text, now));
    text = now;
  }

  /// What to send now, made at [rev]; null while a batch is on its way, or
  /// when there is nothing.
  TextOp? next() {
    if (_sent != null || _unsent.isEmpty) return null;
    _sent = _unsent;
    _unsent = TextOp.none;
    return _sent;
  }

  /// Batch [number] came: [op], made after batch [base], or this device's own
  /// ([mine]). Answers what it changes here, already made to [text]. Throws a
  /// [StateError] when it does not fit: the devices no longer agree.
  TextOp heard(
    TextOp op, {
    required int base,
    required int number,
    bool mine = false,
  }) {
    if (number != rev + 1) throw StateError('batch $number after $rev');
    if (mine) {
      _agree(_sent ?? (throw StateError('nothing was sent')));
      _sent = null;
      return TextOp.none;
    }
    final behind = rev - base;
    if (behind < 0 || behind > _past.length) {
      throw StateError('batch $number is based on $base');
    }
    var theirs = op;
    for (final before in _past.skip(_past.length - behind)) {
      theirs = theirs.over(before, first: false);
    }
    _agree(theirs);
    if (_sent case final sent?) {
      _sent = sent.over(theirs, first: false);
      theirs = theirs.over(sent, first: true);
    }
    final unsent = _unsent;
    _unsent = unsent.over(theirs, first: false);
    theirs = theirs.over(unsent, first: true);
    text = theirs.apply(text);
    return theirs;
  }

  void _agree(TextOp op) {
    rev++;
    _past.add(op);
    if (_past.length > _kept * 2) _past.removeRange(0, _past.length - _kept);
  }
}
