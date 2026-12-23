/// Measures the time spent on something from its movements alone (#1576).
///
/// The time between two movements counts when it is at most [stillLimit]; a
/// longer one was time away, and the count stopped at the last movement. No
/// timer runs: the clock is read when something moves.
final class StretchMeter {
  /// Hands each piece of time that counts to [_credit].
  new(this._credit);

  final void Function(DateTime from, DateTime to) _credit;

  /// How long the thing may be still and the time still count.
  static const Duration stillLimit = Duration(minutes: 3);

  /// The last movement, while there is a stretch.
  DateTime? _last;

  /// Whether the last movement goes on with the app out of sight: a voice.
  bool _aloud = false;

  /// Whether the app is out of sight.
  bool _hidden = false;

  /// Whether a stretch was cut by the app going out of sight.
  bool _cut = false;

  /// It moved at [now]; [aloud] when a voice moved it.
  void moved(DateTime now, {bool aloud = false}) {
    _count(now);
    _aloud = aloud;
    if (_hidden && !aloud) {
      _last = null;
      _cut = true;
      return;
    }
    _last = now;
  }

  /// It was closed at [now].
  void left(DateTime now) {
    _count(now);
    reset();
  }

  /// The app went out of sight at [now]: nobody is reading a screen that is
  /// off, but a voice goes on.
  void hidden(DateTime now) {
    if (_hidden) return;
    _hidden = true;
    if (_last == null || _aloud) return;
    _count(now);
    _last = null;
    _cut = true;
  }

  /// The app is back in sight at [now], on what it was showing.
  void shown(DateTime now) {
    _hidden = false;
    if (_cut) _last = now;
    _cut = false;
  }

  /// Forgets the stretch without counting it.
  void reset() {
    _last = null;
    _aloud = false;
    _cut = false;
  }

  void _count(DateTime now) {
    final last = _last;
    if (last == null || !now.isAfter(last)) return;
    if (now.difference(last) <= stillLimit) _credit(last, now);
  }
}
