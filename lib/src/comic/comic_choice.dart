/// What the reader chose for one comic (#1420): the fields they set, each
/// null where they left it to the comic's own hints and the library's look.
///
/// Kept with the comic's place (`ReadingPositions`, `OutsideBooks`), so it
/// follows the file when it is moved, and syncs with it.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/comic/comic_options.dart';

/// The choices made for one comic.
@immutable
final class ComicChoice {
  /// A choice; nothing chosen by default.
  const new({
    this.mode,
    this.axis,
    this.direction,
    this.spreads,
    this.coverAlone,
  });

  /// Reads a choice out of [json]. What is missing or cannot be read is not
  /// chosen; anything that is not an object is no choice at all. The time a
  /// store keeps beside the fields (`at`) is the store's, and is ignored.
  factory fromJson(Object? json) {
    if (json is! Map) return const ComicChoice();
    final coverAlone = json[coverAloneKey];
    return ComicChoice(
      mode: ComicMode.tryName(json[modeKey]),
      axis: ComicAxis.tryName(json[axisKey]),
      direction: ComicDirection.tryName(json[directionKey]),
      spreads: ComicSpreads.tryName(json[spreadsKey]),
      coverAlone: coverAlone is bool ? coverAlone : null,
    );
  }

  /// The keys a choice is written under.
  static const String modeKey = 'mode';

  /// See [modeKey].
  static const String axisKey = 'axis';

  /// See [modeKey].
  static const String directionKey = 'direction';

  /// See [modeKey].
  static const String spreadsKey = 'spreads';

  /// See [modeKey].
  static const String coverAloneKey = 'coverAlone';

  /// Pages or a stream; null for the hint's, then the look's.
  final ComicMode? mode;

  /// The axis the pages turn along; null for the look's.
  final ComicAxis? axis;

  /// The direction read in; null for the hint's, then the look's.
  final ComicDirection? direction;

  /// When two pages share a view; null for the look's.
  final ComicSpreads? spreads;

  /// Whether the cover stands alone; null for the look's.
  final bool? coverAlone;

  /// Whether nothing is chosen.
  bool get isEmpty =>
      mode == null &&
      axis == null &&
      direction == null &&
      spreads == null &&
      coverAlone == null;

  /// A copy with the given fields chosen; a `clear` flag leaves that one
  /// to the hints and the look again.
  ComicChoice copyWith({
    ComicMode? mode,
    bool clearMode = false,
    ComicAxis? axis,
    bool clearAxis = false,
    ComicDirection? direction,
    bool clearDirection = false,
    ComicSpreads? spreads,
    bool clearSpreads = false,
    bool? coverAlone,
    bool clearCoverAlone = false,
  }) => ComicChoice(
    mode: clearMode ? null : mode ?? this.mode,
    axis: clearAxis ? null : axis ?? this.axis,
    direction: clearDirection ? null : direction ?? this.direction,
    spreads: clearSpreads ? null : spreads ?? this.spreads,
    coverAlone: clearCoverAlone ? null : coverAlone ?? this.coverAlone,
  );

  /// The fields chosen, which `fromJson` reads back; empty when none is.
  Map<String, Object?> toJson() => {
    if (mode != null) modeKey: mode!.name,
    if (axis != null) axisKey: axis!.name,
    if (direction != null) directionKey: direction!.name,
    if (spreads != null) spreadsKey: spreads!.name,
    if (coverAlone != null) coverAloneKey: coverAlone,
  };

  @override
  bool operator ==(Object other) =>
      other is ComicChoice &&
      other.mode == mode &&
      other.axis == axis &&
      other.direction == direction &&
      other.spreads == spreads &&
      other.coverAlone == coverAlone;

  @override
  int get hashCode => Object.hash(mode, axis, direction, spreads, coverAlone);

  @override
  String toString() => 'ComicChoice(${toJson()})';
}
