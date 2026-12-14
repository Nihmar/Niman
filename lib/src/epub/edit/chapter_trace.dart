/// From a line of the chapter's Markdown to the XHTML it came from (#1534).
///
/// A copy of the chapter is marked — a character no text has at the end of
/// each paragraph, heading, item, note and run of text, an `id` on each
/// table, code block and rule — and converted again, by the converter, as
/// it is. Where a mark comes out is where its block is. The marks are
/// taken off again and the Markdown compared with the chapter's own: if it
/// is not the same, nothing is traced.
library;

import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_rules.dart';
import 'package:niman/src/markdown/from_html/html_markdown.dart';

/// A place of the chapter that may be a block, marked.
final class TraceCandidate {
  /// A candidate over `[from, to)`.
  const new(
    this.id,
    this.from,
    this.to, {
    this.element,
    this.nodes,
    this.container,
  });

  /// Its mark.
  final int id;

  /// Where its source starts.
  final int from;

  /// Where its source ends.
  final int to;

  /// The element, for a block that is one.
  final XEl? element;

  /// The run of nodes, for text a container holds.
  final List<XNode>? nodes;

  /// The container of a run.
  final XEl? container;

  /// Whether [other] stands inside it.
  bool contains(TraceCandidate other) =>
      other != this &&
      other.from >= from &&
      other.to <= to &&
      !(other.from == from && other.to == to);
}

/// What the trace found.
final class TraceResult {
  /// A result.
  const new(this.candidates, this.markedLines, this.anchorLines) : lock = null;

  /// A trace that found nothing.
  const new failed(this.lock)
    : candidates = const <TraceCandidate>[],
      markedLines = const <int, List<int>>{},
      anchorLines = const <int, int>{};

  /// Why nothing was traced; null when something was.
  final ChapterLock? lock;

  /// The candidates, by their mark.
  final List<TraceCandidate> candidates;

  /// The marks at each line.
  final Map<int, List<int>> markedLines;

  /// The line each `id`-marked candidate starts at.
  final Map<int, int> anchorLines;
}

/// Converts XHTML as the chapter is.
typedef ChapterConvert = MarkdownWithAnchors Function(String xhtml);

/// Marks and converts [doc], whose Markdown is [plain].
TraceResult traceChapter(
  XDoc doc,
  NoteRules notes,
  String plain,
  ChapterConvert convert,
) {
  final source = doc.source;
  final open = _freeChar(source);
  if (open == null) {
    return const TraceResult.failed(
      ChapterLock(
        ChapterLockReason.notTraced,
        'the chapter uses the characters the trace needs',
      ),
    );
  }
  final close = open + 1;
  final all = _candidates(doc, notes);
  var drop = <int>{};
  for (var attempt = 0; attempt < 3; attempt++) {
    final marked = _mark(source, all, drop, open, close);
    final result = convert(marked);
    final strip = RegExp(
      ' *${String.fromCharCode(open)}\\d+${String.fromCharCode(close)}',
    );
    final stripped = result.markdown.replaceAll(strip, '');
    if (stripped == plain) {
      return _result(all, drop, result, open, close);
    }
    // A mark that wrote a line of its own is on text the converter drops.
    final stray = <int>{};
    final mark = RegExp(
      '${String.fromCharCode(open)}(\\d+)${String.fromCharCode(close)}',
    );
    for (final line in result.markdown.split('\n')) {
      if (!line.contains(String.fromCharCode(open))) continue;
      if (line.replaceAll(strip, '').trim().isNotEmpty) continue;
      for (final match in mark.allMatches(line)) {
        stray.add(int.parse(match[1]!));
      }
    }
    if (stray.isEmpty || drop.containsAll(stray)) break;
    drop = {...drop, ...stray};
  }
  return const TraceResult.failed(
    ChapterLock(
      ChapterLockReason.notTraced,
      'the marks changed what the chapter reads as',
    ),
  );
}

TraceResult _result(
  List<TraceCandidate> all,
  Set<int> drop,
  MarkdownWithAnchors converted,
  int open,
  int close,
) {
  final mark = RegExp(
    '${String.fromCharCode(open)}(\\d+)${String.fromCharCode(close)}',
  );
  final lines = converted.markdown.split('\n');
  final at = <int, List<int>>{};
  for (var line = 0; line < lines.length; line++) {
    if (!lines[line].contains(String.fromCharCode(open))) continue;
    for (final match in mark.allMatches(lines[line])) {
      (at[line] ??= <int>[]).add(int.parse(match[1]!));
    }
  }
  final anchors = <int, int>{};
  for (final entry in converted.anchors.entries) {
    if (!entry.key.startsWith(_idPrefix)) continue;
    final id = int.tryParse(entry.key.substring(_idPrefix.length));
    if (id != null) anchors[id] = entry.value;
  }
  return TraceResult(all, at, anchors);
}

const String _idPrefix = 'niman-trace-';

int? _freeChar(String source) {
  for (var c = 0xE000; c < 0xF8FF; c += 2) {
    if (!source.contains(String.fromCharCode(c)) &&
        !source.contains(String.fromCharCode(c + 1))) {
      return c;
    }
  }
  return null;
}

String _mark(
  String source,
  List<TraceCandidate> all,
  Set<int> drop,
  int open,
  int close,
) {
  final edits = <(int, int, String)>[];
  for (final candidate in all) {
    if (drop.contains(candidate.id)) continue;
    final element = candidate.element;
    if (candidate.nodes == null &&
        candidate.from == element?.start &&
        _byId(element!)) {
      final existing = element.attribute('id');
      final value = ' id="$_idPrefix${candidate.id}"';
      if (existing != null) {
        edits.add((existing.start - 1, existing.end, value));
      } else {
        edits.add((
          element.start + 1 + element.name.length,
          element.start + 1 + element.name.length,
          value,
        ));
      }
    } else {
      final head = String.fromCharCode(open);
      final tail = String.fromCharCode(close);
      edits.add((candidate.to, candidate.to, '$head${candidate.id}$tail'));
    }
  }
  edits.sort(
    (a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2),
  );
  final out = StringBuffer();
  var from = 0;
  for (final (start, end, text) in edits) {
    if (start < from) continue;
    out
      ..write(source.substring(from, start))
      ..write(text);
    from = end;
  }
  return (out..write(source.substring(from))).toString();
}

bool _byId(XEl element) =>
    const {'table', 'pre', 'hr', 'dt', 'details'}.contains(element.local) ||
    element.attribute('data-mermaid') != null;

/// The candidates: their `to` is where the mark goes.
List<TraceCandidate> _candidates(XDoc doc, NoteRules notes) {
  final out = <TraceCandidate>[];
  final source = doc.source;
  TraceCandidate add({
    required int from,
    required int to,
    XEl? element,
    List<XNode>? nodes,
    XEl? container,
  }) {
    final candidate = TraceCandidate(
      out.length,
      from,
      to,
      element: element,
      nodes: nodes,
      container: container,
    );
    out.add(candidate);
    return candidate;
  }

  int? endOfWords(List<XNode> nodes) {
    for (var i = nodes.length - 1; i >= 0; i--) {
      final node = nodes[i];
      if (node is XEl && node.local == 'br') continue;
      if (hasVisible(node, source)) return node.end;
    }
    return null;
  }

  for (final element in doc.elements) {
    final name = element.local;
    if (element.selfClosed) {
      if (name == 'hr') {
        add(element: element, from: element.start, to: element.end);
      }
      continue;
    }
    if (_byId(element)) {
      add(element: element, from: element.start, to: element.end);
      continue;
    }
    if (name == 'p' || headingTags.contains(name)) {
      final at = endOfWords(element.children);
      if (at != null) add(element: element, from: element.start, to: at);
    } else if (name == 'li') {
      final firstList = element.children.indexWhere(
        (n) => n is XEl && (n.local == 'ul' || n.local == 'ol'),
      );
      final own = firstList < 0
          ? element.children
          : element.children.sublist(0, firstList);
      final at = endOfWords(own);
      if (at != null) add(element: element, from: element.start, to: at);
    } else if (notes.definitions.containsValue(element)) {
      final at = endOfWords(element.children);
      if (at != null) add(element: element, from: element.start, to: at);
    }
    if (containerTags.contains(name)) {
      var run = <XNode>[];
      void flush() {
        if (run.isEmpty) return;
        final at = endOfWords(run);
        if (at != null) {
          add(nodes: run, container: element, from: run.first.start, to: at);
        }
        run = <XNode>[];
      }

      for (final child in element.children) {
        if (child is XEl && blockTags.contains(child.local)) {
          flush();
        } else {
          run.add(child);
        }
      }
      flush();
    }
  }
  return out;
}
