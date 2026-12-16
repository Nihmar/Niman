/// Which of the library's books the Shelf shows (#1523).
library;

import 'package:meta/meta.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/grid/shelf_name.dart';
import 'package:niman/src/shelf/grid/shelf_origin.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';

/// The filters chosen; a book shown passes every one of them.
@immutable
final class ShelfFilter {
  /// The filters given; none shows every book.
  const new({
    this.text = '',
    this.kind,
    this.state,
    this.stars,
    this.reviewed = false,
    this.annotated = false,
    this.origin,
    this.author,
    this.series,
  });

  /// No filter.
  static const ShelfFilter none = ShelfFilter();

  /// The value of [stars] for the books without a rating.
  static const int unrated = 0;

  /// The value of [stars] for the books with a rating, whatever it is.
  static const int rated = 1;

  /// Words looked for in the title and the authors, each anywhere in them.
  final String text;

  /// The kind of file.
  final BookKind? kind;

  /// Whether the book was read.
  final ShelfReadState? state;

  /// The fewest stars, 1 to 5 ([rated] is one or more), or [unrated].
  final int? stars;

  /// Only books with a review.
  final bool reviewed;

  /// Only books with highlights or annotations.
  final bool annotated;

  /// Where the book came from.
  final ShelfOrigin? origin;

  /// An author of the book.
  final ShelfName? author;

  /// The book's series.
  final ShelfName? series;

  /// Whether nothing is filtered.
  bool get isNone => this == none;

  /// These filters with the ones given in their place: a filter is given as a
  /// function, so that it can be taken away (`kind: () => null`).
  ShelfFilter copyWith({
    String? text,
    BookKind? Function()? kind,
    ShelfReadState? Function()? state,
    int? Function()? stars,
    bool? reviewed,
    bool? annotated,
    ShelfOrigin? Function()? origin,
    ShelfName? Function()? author,
    ShelfName? Function()? series,
  }) => ShelfFilter(
    text: text ?? this.text,
    kind: kind == null ? this.kind : kind(),
    state: state == null ? this.state : state(),
    stars: stars == null ? this.stars : stars(),
    reviewed: reviewed ?? this.reviewed,
    annotated: annotated ?? this.annotated,
    origin: origin == null ? this.origin : origin(),
    author: author == null ? this.author : author(),
    series: series == null ? this.series : series(),
  );

  @override
  bool operator ==(Object other) =>
      other is ShelfFilter &&
      other.text == text &&
      other.kind == kind &&
      other.state == state &&
      other.stars == stars &&
      other.reviewed == reviewed &&
      other.annotated == annotated &&
      other.origin == origin &&
      other.author == author &&
      other.series == series;

  @override
  int get hashCode => Object.hash(
    text,
    kind,
    state,
    stars,
    reviewed,
    annotated,
    origin,
    author,
    series,
  );
}
