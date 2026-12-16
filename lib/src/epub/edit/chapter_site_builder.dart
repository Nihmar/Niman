/// The block of the XHTML a mark led to, as a [Site] (#1534).
library;

import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_old_inline.dart';
import 'package:niman/src/epub/edit/chapter_rules.dart';
import 'package:niman/src/epub/edit/chapter_site.dart';
import 'package:niman/src/epub/edit/chapter_trace.dart';

/// Builds the sites of one chapter.
final class SiteBuilder {
  /// A builder over [doc] and its [notes]; [pictureInBook] says which
  /// pictures the book has.
  const new(this.doc, this.notes, this.pictureInBook);

  /// The chapter.
  final XDoc doc;

  /// Its notes.
  final NoteRules notes;

  /// Whether a picture is in the book, by its `src` as written.
  final bool Function(String src) pictureInBook;

  String get _source => doc.source;

  /// The site a marked candidate is.
  Site fromCandidate(TraceCandidate candidate) {
    final nodes = candidate.nodes;
    if (nodes != null) return _run(candidate.container!, nodes);
    final element = candidate.element!;
    final name = element.local;
    if (name == 'li') return item(element);
    if (headingTags.contains(name)) {
      return _words(SiteKind.heading, element, element.children, line: true);
    }
    if (notes.definitions.containsValue(element)) return note(element);
    return _words(SiteKind.paragraph, element, element.children);
  }

  /// The site of a list item.
  Site item(XEl li) {
    final firstList = li.children.indexWhere(
      (n) => n is XEl && (n.local == 'ul' || n.local == 'ol'),
    );
    final own = firstList < 0 ? li.children : li.children.sublist(0, firstList);
    final after = firstList < 0
        ? const <XNode>[]
        : li.children.sublist(firstList);
    final trailing = after.any(
      (n) =>
          !(n is XEl && (n.local == 'ul' || n.local == 'ol')) &&
          hasVisible(n, _source),
    );
    final found = descend(li, own, _source);
    final holder = found.inner;
    return Site(
        SiteKind.item,
        start: li.start,
        end: li.end,
        element: li,
        inner: holder,
        content: found.nodes,
        contentStart: holder?.openEnd ?? li.openEnd,
        contentEnd:
            holder?.closeStart ??
            (firstList < 0 ? li.closeStart : li.children[firstList].start),
        flatten: true,
      )
      ..lock = trailing
          ? const ChapterLock(
              ChapterLockReason.textAfterList,
              'it has text after its nested list',
            )
          : contentLock(found.nodes, flatten: true);
  }

  /// The site of a note.
  Site note(XEl definition) {
    final found = descend(definition, definition.children, _source);
    final holder = found.inner;
    return Site(
      SiteKind.note,
      start: definition.start,
      end: definition.end,
      element: definition,
      inner: holder,
      content: found.nodes,
      contentStart: holder?.openEnd ?? definition.openEnd,
      contentEnd: holder?.closeStart ?? definition.closeStart,
      flatten: true,
    )..lock = contentLock(found.nodes, flatten: true);
  }

  Site _words(
    SiteKind kind,
    XEl element,
    List<XNode> content, {
    bool line = false,
  }) {
    return Site(
      kind,
      start: element.start,
      end: element.end,
      element: element,
      content: content,
      contentStart: element.openEnd,
      contentEnd: element.closeStart,
      line: line,
    )..lock = contentLock(content);
  }

  Site _run(XEl container, List<XNode> run) {
    final whole =
        const {'div', 'dd', 'figcaption'}.contains(container.local) &&
        !container.selfClosed &&
        container.children.every(
          (n) => run.contains(n) || (!hasVisible(n, _source) && n is! XEl),
        );
    if (whole) return _words(SiteKind.paragraph, container, container.children);
    return Site(
      SiteKind.paragraph,
      start: run.first.start,
      end: run.last.end,
      container: container,
      content: run,
      contentStart: run.first.start,
      contentEnd: run.last.end,
    )..lock = contentLock(run);
  }

  /// The site of a table, a code block or a rule found by its `id`.
  Site byId(XEl element) {
    switch (element.local) {
      case 'table':
        return Site(
          SiteKind.table,
          start: element.start,
          end: element.end,
          element: element,
          lock: _tableLock(element),
        );
      case 'pre':
        return Site(
          SiteKind.code,
          start: element.start,
          end: element.end,
          element: element,
        );
      case 'hr':
        return Site(
          SiteKind.rule,
          start: element.start,
          end: element.end,
          element: element,
        );
      case 'dt':
        return Site(
          SiteKind.other,
          start: element.start,
          end: element.end,
          element: element,
          lock: const ChapterLock(
            ChapterLockReason.term,
            'it is a term of a definition list',
          ),
        );
      default:
        return Site(
          SiteKind.other,
          start: element.start,
          end: element.end,
          element: element,
          lock: const ChapterLock(
            ChapterLockReason.diagram,
            'it is a callout or a diagram',
          ),
        );
    }
  }

  ChapterLock? _tableLock(XEl table) {
    final rows = table.descendants.where((e) => e.local == 'tr').toList();
    if (table.descendants.any((e) => e.local == 'table')) {
      return const ChapterLock(
        ChapterLockReason.nestedTable,
        'it holds a table in a table',
      );
    }
    for (final row in rows) {
      for (final cell in row.children.whereType<XEl>()) {
        if (cell.local != 'td' && cell.local != 'th') continue;
        final span = (cell.attr('colspan') ?? '1').trim();
        final down = (cell.attr('rowspan') ?? '1').trim();
        if (span != '1' || down != '1') {
          return const ChapterLock(
            ChapterLockReason.mergedCells,
            'it has merged cells',
          );
        }
        final lock = contentLock(cell.children);
        if (lock != null) return lock;
      }
    }
    final widths = {
      for (final row in rows)
        row.children
            .whereType<XEl>()
            .where((c) => c.local == 'td' || c.local == 'th')
            .length,
    };
    if (widths.length > 1) {
      return const ChapterLock(
        ChapterLockReason.unevenRows,
        'its rows have not all the same cells',
      );
    }
    return null;
  }

  /// Why the words in [nodes] cannot be edited; null when they can.
  ChapterLock? contentLock(List<XNode> nodes, {bool flatten = false}) {
    ChapterLock? lock;
    void scan(XNode node, {bool top = false}) {
      if (lock != null || node is! XEl) return;
      final name = node.local;
      if (name == 'br' || name == 'input') {
        return;
      }
      if (name == 'img' || name == 'image') {
        if (pictureKey(node, pictureInBook) == null) {
          lock = const ChapterLock(
            ChapterLockReason.missingPicture,
            'it holds a picture the book does not have',
          );
        }
        return;
      }
      if (name == 'svg') {
        if ((mathKey(node) ?? pictureKey(node, pictureInBook)) == null) {
          lock = const ChapterLock(ChapterLockReason.svg, 'it holds an SVG');
        }
        return;
      }
      if (name == 'a' && notes.backlinks.contains(node)) return;
      final allowed =
          dressTags.contains(name) ||
          (top && flatten && blockTags.contains(name));
      if (!allowed) {
        lock = name == 'math'
            ? const ChapterLock(ChapterLockReason.mathml, 'it holds MathML')
            : ChapterLock(
                ChapterLockReason.foreignElement,
                'it holds a <${node.name}>',
              );
        return;
      }
      node.children.forEach(scan);
    }

    for (final node in nodes) {
      scan(node, top: true);
    }
    return lock;
  }
}
