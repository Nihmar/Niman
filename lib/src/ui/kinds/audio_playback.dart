import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/ui/kinds/audio_player.dart';

/// The playback state of an audio note: which clip is loaded, whether it
/// is paused, where it is, and how long each clip lasts.
///
/// Clips are named by their chat-row key (stable across edits that shift
/// lines) and resolved to files by the view. The player is created on
/// first use: the platform players are slow to set up and the page
/// should open instantly.
final class AudioPlayback extends ChangeNotifier {
  /// Creates the state over the player the factory makes on first use;
  /// [ownsPlayer] disposes it with this object. The clip loaded is held
  /// in [holds] (#833): renaming, moving or deleting it stops it first,
  /// the player letting go of the file.
  new(this._create, {required this.ownsPlayer, FileHolds? holds})
    : _holds = holds ?? FileHolds.instance;

  final ClipPlayer Function() _create;
  final FileHolds _holds;

  /// The loaded clip's hold on its file.
  FileHold? _hold;

  /// Whether [dispose] releases the player (false for an injected one).
  final bool ownsPlayer;

  ClipPlayer? _player;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  final Map<String, Duration> _lengths = {};
  final Map<String, List<double>> _peaks = {};
  double _speed = 1;
  String? _activeKey;
  String? _activePath;
  bool _paused = false;
  Duration _position = Duration.zero;

  /// The key of the loaded clip (playing or paused), or null.
  String? get activeKey => _activeKey;

  /// Whether the loaded clip is paused.
  bool get paused => _paused;

  /// The position of the loaded clip.
  Duration get position => _position;

  /// The known length of the file at [absolutePath], or null.
  Duration? lengthOf(String absolutePath) => _lengths[absolutePath];

  /// Whether the length of [absolutePath] is already known.
  bool knowsLength(String absolutePath) => _lengths.containsKey(absolutePath);

  /// How fast clips play (#1478): 1 as recorded, 0.5 to 2.
  double get speed => _speed;

  /// The loudness of the clip at [absolutePath] along its length, for its
  /// waveform; null while it is not known, or the clip is no WAV.
  List<double>? peaksOf(String absolutePath) => _peaks[absolutePath];

  /// Lets go of what is known of the clip at [absolutePath], its length and
  /// its waveform: the file was written anew (#1478), and both are read
  /// again. Stops the clip if it is the one loaded.
  Future<void> forget(String absolutePath) async {
    if (_activePath == absolutePath) await stop();
    _lengths.remove(absolutePath);
    _peaks.remove(absolutePath);
    notifyListeners();
  }

  /// Takes the waveforms read from the clips' files.
  void learnPeaks(Map<String, List<double>> peaks) {
    if (peaks.isEmpty) return;
    _peaks.addAll(peaks);
    notifyListeners();
  }

  /// The speeds [nextSpeed] goes round.
  static const List<double> speeds = [1, 1.25, 1.5, 2, 0.5, 0.75];

  /// The speed after the current one, round [speeds].
  double get nextSpeed => speeds[(speeds.indexOf(_speed) + 1) % speeds.length];

  /// Plays at [rate] (0.5 to 2) from now on, the clip playing included.
  Future<void> setSpeed(double rate) async {
    _speed = rate.clamp(0.5, 2.0);
    notifyListeners();
    if (_player != null) await _player!.setSpeed(_speed);
  }

  /// Records clip lengths read from the files themselves.
  void learnLengths(Map<String, Duration> lengths) {
    if (lengths.isEmpty) return;
    _lengths.addAll(lengths);
    notifyListeners();
  }

  ClipPlayer _ensurePlayer() {
    final existing = _player;
    if (existing != null) return existing;
    final player = _create();
    _player = player;
    _subscriptions
      ..add(player.onFinished.listen((_) => _unload()))
      ..add(
        player.onPosition.listen((position) {
          if (_activeKey == null) return;
          _position = position;
          notifyListeners();
        }),
      )
      ..add(
        player.onDuration.listen((length) {
          final path = _activePath;
          if (path == null || length <= Duration.zero) return;
          _lengths[path] = length;
          notifyListeners();
        }),
      );
    return player;
  }

  /// Plays, pauses or resumes the clip [key] backed by [absolutePath]:
  /// a new clip starts from the beginning, the loaded one toggles pause.
  Future<void> toggle(String key, String absolutePath) async {
    final player = _ensurePlayer();
    if (_activeKey == key) {
      if (_paused) {
        await player.resume();
      } else {
        await player.pause();
      }
      _paused = !_paused;
      notifyListeners();
      return;
    }
    await player.play(absolutePath);
    if (_speed != 1) await player.setSpeed(_speed);
    _hold?.drop();
    _hold = _holds.hold(absolutePath, release: stop);
    _activeKey = key;
    _activePath = absolutePath;
    _paused = false;
    _position = Duration.zero;
    notifyListeners();
  }

  /// Plays the clip under [key] from [at]: started if it is not the one
  /// playing, resumed if it is paused, and set there (#1477).
  Future<void> playFrom(String key, String absolutePath, Duration at) async {
    if (_activeKey != key || _paused) await toggle(key, absolutePath);
    _position = at;
    notifyListeners();
    await _ensurePlayer().seek(at);
  }

  /// Moves the loaded clip to [fraction] (0..1) of its length.
  Future<void> seekTo(double fraction) async {
    final path = _activePath;
    final length = path == null ? null : _lengths[path];
    if (_activeKey == null || length == null) return;
    final target = length * fraction.clamp(0.0, 1.0);
    _position = target;
    notifyListeners();
    await _ensurePlayer().seek(target);
  }

  /// Stops and unloads the playback (no-op when nothing is loaded).
  Future<void> stop() async {
    if (_activeKey == null) return;
    _unload();
    await _player?.stop();
  }

  void _unload() {
    _hold?.drop();
    _hold = null;
    _activeKey = null;
    _activePath = null;
    _paused = false;
    _position = Duration.zero;
    notifyListeners();
  }

  @override
  void dispose() {
    _hold?.drop();
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    if (ownsPlayer) _player?.dispose();
    super.dispose();
  }
}
