/// Keeps the choice made for the comic open in a pane: at once when it was
/// picked, and once it rests when it is being adjusted — a slider dragged,
/// the wheel turned with Control held — so that one gesture is one write.
library;

import 'dart:async';

import 'package:niman/src/comic/comic_choice.dart';
import 'package:niman/src/ui/comic_choice_home.dart';

/// What writes the choice of the comic whose home is `home`.
final class ComicChoiceKeeper {
  /// Keeps the choice in [home]; null keeps nothing.
  new(this.home);

  /// How long an adjusted choice rests before it is kept.
  static const Duration rest = Duration(seconds: 1);

  /// Where the choice is kept.
  final ComicChoiceHome? home;

  ComicChoice? _adjusted;
  Timer? _timer;

  /// Keeps [choice] now.
  Future<void> keep(ComicChoice choice) async {
    _timer?.cancel();
    _adjusted = null;
    await home?.keep(choice);
  }

  /// Keeps [choice] once no other follows it.
  void adjusted(ComicChoice choice) {
    _adjusted = choice;
    _timer?.cancel();
    _timer = Timer(rest, flush);
  }

  /// Keeps what was adjusted and not kept yet: the comic is being let go.
  void flush() {
    if (_adjusted case final choice?) unawaited(keep(choice));
  }
}
