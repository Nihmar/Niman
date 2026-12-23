import 'package:meta/meta.dart';
import 'package:niman/src/core/percent.dart';
import 'package:niman/src/epub/contents/contents_lists.dart';

/// A place inside a chapter that has no anchor yet: the line of the chapter's
/// Markdown, and what it says, by which the place is known again should the
/// book change meanwhile.
typedef ContentsPlace = ({String file, int line, String text});

/// Whether two places of a book are the same: a fragment is a URL's, so
/// `Cap%C3%ADtulo` is `Capítulo`.
bool sameTarget(EpubTarget? a, EpubTarget? b) {
  if (a == null || b == null) return a == b;
  return a.file == b.file &&
      percentDecoded(a.fragment) == percentDecoded(b.fragment);
}

/// One entry of a contents list being edited.
@immutable
final class ContentsEntry {
  /// An entry.
  const new({
    required this.id,
    required this.title,
    required this.level,
    this.target,
    this.opens,
    this.place,
    this.nav,
    this.ncx,
    this.fromText = false,
  });

  /// What it is known by while the list is edited.
  final int id;

  /// Its title.
  final String title;

  /// How deep it is nested, 0 at the top.
  final int level;

  /// Where its own link points, its fragment as the book writes it; null for
  /// a label with no link, and for a [place] that has no anchor yet.
  final EpubTarget? target;

  /// Where a label with no link opened when the book was read: where its first
  /// entry does. Null when it has a link, or nothing under it.
  final EpubTarget? opens;

  /// The place it is to open at, which has no anchor yet.
  final ContentsPlace? place;

  /// Its item in the navigation document, by its number there; null for none.
  final int? nav;

  /// Its item in the NCX, by its number there; null for none.
  final int? ncx;

  /// Whether it was put in from the text of the book, and is not saved yet.
  final bool fromText;

  /// The file its own link points at.
  String? get file => place?.file ?? target?.file;

  /// Whether the book has it already.
  bool get isKept => nav != null || ncx != null;

  /// The entry titled [title].
  ContentsEntry titled(String title) => _with(title: title);

  /// The entry at [level].
  ContentsEntry at(int level) =>
      level == this.level ? this : _with(level: level);

  /// The entry opening [target], or [place], which has no anchor yet.
  ContentsEntry placed({
    required EpubTarget? target,
    required ContentsPlace? place,
  }) => ContentsEntry(
    id: id,
    title: title,
    level: level,
    target: target,
    place: place,
    nav: nav,
    ncx: ncx,
    fromText: fromText,
  );

  /// The entry known by [id].
  ContentsEntry numbered(int id) => _with(id: id);

  /// The entry as item [nav] of the navigation document and [ncx] of the NCX.
  ContentsEntry from({required int? nav, required int? ncx}) => ContentsEntry(
    id: id,
    title: title,
    level: level,
    target: target,
    opens: opens,
    place: place,
    nav: nav,
    ncx: ncx,
    fromText: fromText,
  );

  ContentsEntry _with({int? id, String? title, int? level}) => ContentsEntry(
    id: id ?? this.id,
    title: title ?? this.title,
    level: level ?? this.level,
    target: target,
    opens: opens,
    place: place,
    nav: nav,
    ncx: ncx,
    fromText: fromText,
  );

  @override
  bool operator ==(Object other) =>
      other is ContentsEntry &&
      other.id == id &&
      other.title == title &&
      other.level == level &&
      other.target == target &&
      other.opens == opens &&
      other.place == place &&
      other.nav == nav &&
      other.ncx == ncx &&
      other.fromText == fromText;

  @override
  int get hashCode =>
      Object.hash(id, title, level, target, opens, place, nav, ncx, fromText);

  @override
  String toString() => '${'  ' * level}$title -> ${place ?? target ?? '-'}';
}
