import 'package:niman/src/core/percent.dart';
import 'package:niman/src/epub/contents/chapter_anchors.dart';
import 'package:niman/src/epub/contents/contents_entry.dart';
import 'package:niman/src/epub/contents/contents_lists.dart';
import 'package:niman/src/epub/edit/chapter_md.dart';

/// What a contents list being edited knows of a chapter it has entries in:
/// which come before which, and which stand at a heading. Plain data: it
/// crosses isolates.
final class ContentsChapter {
  /// A chapter.
  const new({
    required this.start,
    required this.anchors,
    required this.headings,
    required this.opening,
  });

  /// The chapter whose places are [places].
  factory of(ChapterAnchors places) {
    final words = places.blocks
        .where((block) => block.text.trim().isNotEmpty)
        .firstOrNull;
    return ContentsChapter(
      start: places.start,
      anchors: places.source.anchors,
      headings: {
        for (final block in places.blocks)
          if (block.kind == MdKind.heading) block.line: block.level,
      },
      opening: words?.line ?? places.start,
    );
  }

  /// The line it starts on.
  final int start;

  /// The line of each of its `id`s.
  final Map<String, int> anchors;

  /// The rank of the heading on each line that is one, from 1.
  final Map<int, int> headings;

  /// The line its first words are on: what an entry that opens the chapter
  /// shows, after a picture say.
  final int opening;

  /// The line [fragment] opens it at.
  int lineOf(String fragment) => fragment.isEmpty
      ? start
      : anchors[percentDecoded(fragment)] ?? anchors[fragment] ?? start;
}

/// A place of the book's text to put an entry at.
final class ContentsSpot {
  /// A place.
  const new({
    required this.file,
    required this.line,
    required this.title,
    this.rank,
    this.target,
    this.place,
  });

  /// The place of [block] in the chapter [file], whose places are [places].
  /// [canMark] says whether an `id` can be put there; where it cannot, and
  /// there is none, the place is the chapter's start.
  factory at(
    String file,
    ChapterAnchors places,
    MdLeaf block,
    String title, {
    required bool canMark,
  }) {
    final fragment = places.fragmentAt(block.line);
    final marked = fragment == null && canMark;
    return ContentsSpot(
      file: file,
      line: fragment == null && !canMark ? places.start : block.line,
      title: title,
      rank: block.kind == MdKind.heading ? block.level : null,
      target: marked ? null : (file: file, fragment: fragment ?? ''),
      place: marked
          ? (
              file: file,
              line: block.line,
              text: places.source.document.lines[block.line],
            )
          : null,
    );
  }

  /// The chapter.
  final String file;

  /// The line of its Markdown.
  final int line;

  /// What the text says there.
  final String title;

  /// The rank of the heading that is there, from 1; null for none.
  final int? rank;

  /// Where an entry points to open there; null when it needs an `id` first.
  final EpubTarget? target;

  /// The place as one that has no `id` yet; null when it needs none.
  final ContentsPlace? place;

  /// The entry [id] here, [level] deep.
  ContentsEntry entry(int id, {required int level}) => ContentsEntry(
    id: id,
    title: title,
    level: level,
    target: target,
    place: place,
    fromText: true,
  );
}
