import 'package:flutter/foundation.dart';

/// The library's goals (#1578): each off until it is set. They travel with
/// the library, as the record they are held against does.
@immutable
final class ActivityGoals {
  /// Goals of [books] a year and [minutes] read a day; null for none.
  const new({this.books, this.minutes});

  /// The goals as the settings hold them. What is not a whole number above
  /// zero is no goal.
  factory fromJson(Object? json) => json is! Map
      ? const ActivityGoals()
      : ActivityGoals(
          books: _goal(json[booksKey]),
          minutes: _goal(json[minutesKey]),
        );

  static int? _goal(Object? value) => value is int && value > 0 ? value : null;

  /// The key of [books].
  static const String booksKey = 'books';

  /// The key of [minutes].
  static const String minutesKey = 'minutes';

  /// The books, PDFs and comics to finish in a year.
  final int? books;

  /// The minutes to read in a day.
  final int? minutes;

  /// Whether none is set.
  bool get isEmpty => books == null && minutes == null;

  /// The goals as the settings hold them.
  Map<String, Object?> toJson() => {booksKey: ?books, minutesKey: ?minutes};

  @override
  bool operator ==(Object other) =>
      other is ActivityGoals &&
      books == other.books &&
      minutes == other.minutes;

  @override
  int get hashCode => Object.hash(books, minutes);
}
