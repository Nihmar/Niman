import 'dart:typed_data';

import 'package:niman/src/epub/edit/chapter_convert.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_md.dart';
import 'package:niman/src/epub/edit/chapter_site.dart';
import 'package:niman/src/epub/edit/chapter_source.dart';
import 'package:niman/src/epub/edit/chapter_splice.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/epub_path.dart';
import 'package:niman/src/epub/package/markup_edits.dart';
import 'package:path/path.dart' as p;

/// The places inside a chapter a contents entry can open at.
///
/// The start of the chapter needs nothing. A block that has an `id`, or has
/// one right at it, is found by that. Any other is given an `id` of its own,
/// which is all that changes of the chapter: where that cannot be done, a
/// chapter that is not well-formed say, the entry can only open at the start.
final class ChapterAnchors {
  /// The places of [source], a chapter.
  new(this.source);

  /// The chapter at [file] of the book in [archive]; null when the book does
  /// not have it.
  static ChapterAnchors? of(EpubArchive archive, String file) {
    final bytes = archive.bytes(file, limit: epubMaxTextBytes);
    if (bytes == null) return null;
    final dir = p.posix.dirname(file);
    return ChapterAnchors(
      EpubChapterSource.read(
        fileName: file,
        bytes: bytes,
        pictureInBook: (src) => archive.has(epubPathOf(dir, src)),
      ),
    );
  }

  /// The chapter.
  final EpubChapterSource source;

  /// Its blocks.
  List<MdLeaf> get blocks => source.document.leaves;

  /// The line the chapter starts on: its first block's.
  int get start => blocks.isEmpty ? 0 : blocks.first.line;

  late final Map<int, String> _byLine = () {
    final out = <int, String>{};
    // The element's own `id` before one of something in it.
    for (final block in blocks) {
      final id = block.site?.element?.id ?? '';
      if (id.isNotEmpty && source.anchors[id] == block.line) {
        out[block.line] = id;
      }
    }
    for (final MapEntry(key: id, value: line) in source.anchors.entries) {
      out.putIfAbsent(line, () => id);
    }
    return out;
  }();

  /// The fragment that opens the chapter at [line] as it is: '' for its start,
  /// null when nothing there has an `id`.
  String? fragmentAt(int line) => line <= start
      ? ''
      : switch (_byLine[line]) {
          final id? => Uri.encodeComponent(id),
          null => null,
        };

  /// The chapter with an `id` at each of [lines] that has none, as its file's
  /// bytes, and the ids. A line that cannot have one is not among them.
  ///
  /// The marked chapter is read as the reader reads it: its text is the same
  /// to the letter, and each `id` is on its line.
  ({Map<int, String> ids, Uint8List bytes}) marked(Iterable<int> lines) {
    final wanted = {
      for (final line in lines)
        if (fragmentAt(line) == null) line,
    };
    final markup = source.markup;
    if (source.lock != null || markup == null) {
      return (ids: const {}, bytes: source.bytes);
    }
    final taken = {
      for (final element in markup.elements) ...{
        element.id,
        ?element.attr('name'),
      },
      ...source.anchors.keys,
    };
    final chosen = <int, ({XEl element, String id})>{};
    final elements = <XEl>{};
    var next = 0;
    // The block itself first, then what it starts with.
    final hooks = {
      for (final block in blocks)
        if (wanted.contains(block.line)) block.line: _hooksOf(block),
    };
    for (var depth = 0; hooks.isNotEmpty; depth++) {
      hooks.removeWhere((_, all) => all.length <= depth);
      final tried = <int, ({XEl element, String id})>{};
      for (final MapEntry(key: line, value: all) in hooks.entries) {
        if (!elements.add(all[depth])) continue;
        String id;
        do {
          id = 'toc-${++next}';
        } while (!taken.add(id));
        tried[line] = (element: all[depth], id: id);
      }
      if (tried.isEmpty) continue;
      final anchors = _read({...chosen, ...tried});
      if (anchors == null) break;
      for (final MapEntry(key: line, value: mark) in tried.entries) {
        if (anchors[mark.id] != line) continue;
        chosen[line] = mark;
        hooks.remove(line);
      }
    }
    if (chosen.isEmpty) return (ids: const {}, bytes: source.bytes);
    return (
      ids: {for (final line in chosen.keys) line: chosen[line]!.id},
      bytes: source.encoding.encode(_written(chosen)),
    );
  }

  String _written(Map<int, ({XEl element, String id})> marks) {
    final edits = Splices();
    for (final (:element, :id) in marks.values) {
      setAttribute(edits, element, 'id', id);
    }
    return edits.applyTo(source.xhtml);
  }

  /// Where the ids of the chapter with [marks] are; null when its text is not
  /// the same.
  Map<String, int>? _read(Map<int, ({XEl element, String id})> marks) {
    final read = chapterConverter(source.pictureInBook)
        .convert(_written(marks), xhtml: true);
    return read.markdown == source.markdown ? read.anchors : null;
  }

  /// The elements an `id` could be given to for [block], the best first.
  List<XEl> _hooksOf(MdLeaf block) {
    final site = block.site;
    if (site == null) return const [];
    final out = <XEl>[];
    var at = switch (site) {
      Site(:final element?) => element,
      _ => _opening(site),
    };
    while (at != null) {
      if (at.attribute('id') == null) out.add(at);
      at = _firstIn(at);
    }
    return out;
  }

  /// The element a run of text stands for: what holds it, when it is the
  /// first thing there, or what it starts with.
  XEl? _opening(Site site) {
    final container = site.container;
    final first = site.content.where((node) => !_isBlank(node)).firstOrNull;
    if (container != null &&
        container.local != 'body' &&
        _firstNode(container) == first) {
      return container;
    }
    return first is XEl ? first : null;
  }

  XEl? _firstIn(XEl element) {
    final first = _firstNode(element);
    return first is XEl ? first : null;
  }

  XNode? _firstNode(XEl element) =>
      element.children.where((node) => !_isBlank(node)).firstOrNull;

  bool _isBlank(XNode node) =>
      node is XOther ||
      (node is XText &&
          source.xhtml.substring(node.start, node.end).trim().isEmpty);
}
