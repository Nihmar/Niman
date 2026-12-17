/// What the reader made of a file (#1524): a rating, the day it was read, and
/// a review. Kept only in the file's companion note (#284), as plain Markdown
/// that syncs and survives a rebuilt index:
///
/// ```markdown
/// ---
/// annotates: "[[Books/Dune.epub]]"
/// rating: 4
/// finished: 2026-12-02
/// ---
///
/// The review: the body's first block, above the annotations.
/// ```
///
/// A value that does not read (`rating: five`, `rating: 7`, `finished: soon`)
/// reads as absent, and a write of another part leaves it where it is.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/annotations/review_block.dart';
import 'package:niman/src/frontmatter/parser.dart';

/// A file's rating, the day it was finished, and its review.
@immutable
final class FileVerdict {
  /// A verdict with whichever parts it has; none is the default.
  const new({this.rating, this.finished, this.review = ''});

  /// What the companion note [text], its line endings `\n`, says; pure, for
  /// an isolate.
  factory parse(String text) {
    final fields = parseFrontmatter(text)?.fields ?? const {};
    final said = FileVerdict.ofFields(fields);
    return FileVerdict(
      rating: said.rating,
      finished: said.finished,
      review: reviewOf(text),
    );
  }

  /// What a companion whose frontmatter is [fields] says, but for its review,
  /// which is in its body.
  factory ofFields(Map<String, List<String>> fields) => FileVerdict(
    rating: _ratingOf(fields[ratingKey]),
    finished: _dayOf(fields[finishedKey]),
  );

  /// The frontmatter key the rating is kept under.
  static const String ratingKey = 'rating';

  /// The frontmatter key the day the file was finished is kept under.
  static const String finishedKey = 'finished';

  /// The fewest stars a rating has.
  static const int minRating = 1;

  /// The most stars a rating has.
  static const int maxRating = 5;

  /// A file nothing was said of.
  static const FileVerdict none = FileVerdict();

  /// Whole stars, [minRating] to [maxRating]; null when it was not rated.
  final int? rating;

  /// The day the file was read, with no time of day; null when it was not.
  final DateTime? finished;

  /// What the reader wrote of it; empty when nothing.
  final String review;

  /// Whether the file is read: it has a day it was finished.
  bool get isRead => finished != null;

  /// Whether nothing is said of the file.
  bool get isEmpty => rating == null && finished == null && review.isEmpty;

  /// [day] as the frontmatter spells it, `2026-12-02`.
  static String dayText(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  /// The day of [value]: the day it is, with no time of day.
  static DateTime dayOf(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  @override
  bool operator ==(Object other) =>
      other is FileVerdict &&
      other.rating == rating &&
      other.finished == finished &&
      other.review == review;

  @override
  int get hashCode => Object.hash(rating, finished, review);

  @override
  String toString() =>
      'FileVerdict(rating: $rating, finished: '
      '${finished == null ? null : dayText(finished!)}, '
      'review: ${review.length} characters)';
}

int? _ratingOf(List<String>? values) {
  if (values == null || values.length != 1) return null;
  final text = values.single.trim();
  if (!_stars.hasMatch(text)) return null;
  return int.parse(text);
}

final RegExp _stars = RegExp(r'^[1-5]$');

/// A date, or a date and time of day that starts with one: what a property
/// edited elsewhere may hold. The day is what is kept.
final RegExp _day = RegExp(r'^(\d{4})-(\d{2})-(\d{2})(?:[T ].*)?$');

DateTime? _dayOf(List<String>? values) {
  if (values == null || values.length != 1) return null;
  final match = _day.firstMatch(values.single.trim());
  if (match == null) return null;
  final year = int.parse(match[1]!);
  final month = int.parse(match[2]!);
  final day = int.parse(match[3]!);
  final made = DateTime(year, month, day);
  // A day that is not (`2026-02-31`) rolls over into the next month.
  return made.year == year && made.month == month && made.day == day
      ? made
      : null;
}
