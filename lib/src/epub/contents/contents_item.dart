import 'package:niman/src/epub/contents/contents_lists.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';

/// One entry of a contents list as a book writes it: an `<li>` of the
/// navigation document or a `<navPoint>` of the NCX.
final class ContentsItem {
  /// The item [element], number [index] of its list, [level] deep.
  new(
    this.element, {
    required this.index,
    required this.level,
    required this.title,
    required this.label,
    required this.href,
    required this.target,
  });

  /// The `<li>` or the `<navPoint>`.
  final XEl element;

  /// Its number in the list, in the order it is written.
  final int index;

  /// How deep it is nested.
  final int level;

  /// Its title; empty when it has none.
  final String title;

  /// The element its title is in; null when it has none.
  final XEl? label;

  /// The attribute that says where it points; null when it does not.
  final XAttr? href;

  /// Where it points.
  final EpubTarget? target;

  /// Where a label with no link opens: where the first link under it points.
  EpubTarget? opens;

  /// What is nested in it.
  final List<ContentsItem> children = [];

  /// The list its children are in, for an `<li>`: its first `<ol>`.
  XEl? nested;

  /// Where a reader takes the reader to: [target], or [opens].
  EpubTarget? get landing => target ?? opens;
}
