import 'package:niman/src/epub/contents/contents_entry.dart';
import 'package:niman/src/epub/contents/contents_lists.dart';
import 'package:niman/src/epub/contents/contents_tree.dart';

/// An entry as it is to be written: what it says, where it points, and what
/// is nested in it.
final class ContentsNode {
  /// An entry titled [title], [level] deep.
  new({
    required this.title,
    required this.level,
    required this.target,
    required this.landing,
    this.nav,
    this.ncx,
  });

  /// Its title.
  final String title;

  /// How deep it is nested.
  final int level;

  /// Where its link points; null for a label with no link.
  final EpubTarget? target;

  /// Where it opens: [target], or the place a list that has no labels
  /// without one gives it.
  final EpubTarget? landing;

  /// Its item in the navigation document, by its number; null for none.
  final int? nav;

  /// Its item in the NCX, by its number; null for none.
  final int? ncx;

  /// What is nested in it.
  final List<ContentsNode> children = [];

  /// This entry and all that is nested in it, in order.
  Iterable<ContentsNode> get all sync* {
    yield this;
    for (final child in children) {
      yield* child.all;
    }
  }

  /// What a reader lists of these [nodes]: the ones with a title that open
  /// somewhere. [ncx] is what it reads in the NCX, whose points all have a
  /// place.
  static List<EpubTocEntry> listed(
    List<ContentsNode> nodes, {
    required bool ncx,
  }) => [
    for (final node in nodes.expand((node) => node.all))
      if (node.title.isNotEmpty)
        if (ncx ? node.landing : node.target ?? node._below case final at?)
          (
            title: node.title,
            file: at.file,
            fragment: at.fragment,
            depth: node.level,
          ),
  ];

  /// Where the first link under it points.
  EpubTarget? get _below {
    for (final node in children) {
      if (node.target ?? node._below case final target?) return target;
    }
    return null;
  }
}

/// [entries] as they are to be written, each nested under its own.
///
/// [anchor] gives the fragment of a place that had none. A label with no link
/// stays one, unless what was nested in it is gone: it then opens where it
/// did, or no reader would list it. For the list whose entries all need a
/// place, a label opens where its first entry does, else at the entry after
/// it, or before it; a book with no entry that opens anywhere has its
/// [first] file for them.
List<ContentsNode> contentsNodes(
  List<ContentsEntry> entries, {
  required String Function(ContentsPlace place) anchor,
  required String first,
}) {
  final targets = [
    for (final (index, entry) in entries.indexed)
      switch (entry.place) {
        final place? => (file: place.file, fragment: anchor(place)),
        null =>
          entry.target ??
              (branchEnd(entries, index) == index + 1 ? entry.opens : null),
      },
  ];
  // From the end: what a label opens at stands after it.
  final landings = [...targets];
  EpubTarget? next;
  for (var index = entries.length - 1; index >= 0; index--) {
    next = landings[index] ??= next;
  }
  EpubTarget? before;
  for (final (index, landing) in landings.indexed) {
    before = landings[index] = landing ?? before ?? (file: first, fragment: '');
  }
  final top = <ContentsNode>[];
  final open = <ContentsNode>[];
  for (final (index, entry) in entries.indexed) {
    final node = ContentsNode(
      title: entry.title,
      level: entry.level,
      target: targets[index],
      landing: landings[index],
      nav: entry.nav,
      ncx: entry.ncx,
    );
    open.length = entry.level;
    (open.isEmpty ? top : open.last.children).add(node);
    open.add(node);
  }
  return top;
}
