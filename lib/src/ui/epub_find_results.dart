/// Every hit of a book's find, as a list from its bar (#1498): the hits
/// grouped under the chapter they are in, each with the words around it, a
/// tap going to it.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/epub/book_find.dart';
import 'package:niman/src/epub/book_text.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/epub_find.dart';
import 'package:niman/src/ui/panel_sheet.dart';
import 'package:niman/src/ui/reader_find_bar.dart';
import 'package:niman/src/ui/strings.dart';

/// How many characters of the paragraph show either side of the hit.
const int epubFindContext = 40;

/// The words around a hit: the hit's `match`, with what comes `before` and
/// `after` it in its paragraph, cut at a word where the paragraph goes on.
typedef EpubFindSnippet = ({String before, String match, String after});

/// The snippet of [hit] in [book].
EpubFindSnippet epubFindSnippet(BookText book, BookHit hit) =>
    epubSnippetOf(book.paragraph(hit.paragraph), hit.start, hit.end);

/// The snippet of the hit `[start, end)` of the paragraph [text].
EpubFindSnippet epubSnippetOf(String text, int start, int end) {
  var from = start - epubFindContext;
  var to = end + epubFindContext;
  var head = '';
  var tail = '';
  if (from > 0) {
    // Cut at a space, not through a word.
    final space = text.indexOf(' ', from);
    from = space == -1 || space >= start ? from : space + 1;
    head = '…';
  } else {
    from = 0;
  }
  if (to < text.length) {
    final space = text.lastIndexOf(' ', to);
    to = space <= end ? to : space;
    tail = '…';
  } else {
    to = text.length;
  }
  return (
    before: '$head${text.substring(from, start)}',
    match: text.substring(start, end),
    after: '${text.substring(end, to)}$tail',
  );
}

/// The title of the part of [document] that line [line] is in: the contents
/// entry it falls under, else the chapter's number.
String epubChapterTitleAt(EpubDocument document, int line) {
  final entry = document.entryAt(line);
  if (entry != -1) return document.contents[entry].title;
  final chapter = document.chapters.lastIndexWhere((c) => c.line <= line);
  return AppStrings.convertChapterName.replaceAll('{n}', '${chapter + 1}');
}

/// Shows every hit of [find] and resolves to the one picked, from 0, or
/// null when the list was dismissed — for [action], where the bar had no room
/// for it, which then runs.
Future<int?> showEpubFindResults(
  BuildContext context,
  EpubFind find, {
  ReaderFindAction? action,
}) => showPanelSheet<int>(
  context,
  sheetKey: 'epub-find-results',
  panel: EpubFindResults(find: find, action: action),
);

/// The title and the list.
final class EpubFindResults extends StatelessWidget {
  /// The list of [find]'s hits.
  const new({required this.find, this.action, super.key});

  /// The search listed.
  final EpubFind find;

  /// What else is done with the hits, in the list's head.
  final ReaderFindAction? action;

  @override
  Widget build(BuildContext context) {
    final book = find.book;
    final hits = find.hits;
    // A row is a chapter's title, or the number of a hit.
    final rows = <Object>[];
    String? chapter;
    if (book != null) {
      for (final (i, hit) in hits.indexed) {
        final title = epubChapterTitleAt(
          find.document,
          book.lines[hit.paragraph],
        );
        if (title != chapter) rows.add(chapter = title);
        rows.add(i);
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: ActionSheetTitle(
                '${AppStrings.readerFindListTooltip} '
                '(${hits.length}${find.truncated ? '+' : ''})',
              ),
            ),
            if (action case final action?) ...[
              ReaderFindActionButton((
                key: action.key,
                icon: action.icon,
                tooltip: action.tooltip,
                run: switch (action.run) {
                  null => null,
                  final run => () {
                    Navigator.of(context).pop();
                    run();
                  },
                },
              )),
              const SizedBox(width: 8),
            ],
          ],
        ),
        Expanded(
          child: ListView.builder(
            itemCount: rows.length,
            itemBuilder: (context, row) => switch (rows[row]) {
              final String title => _Heading(title),
              final int i => _Hit(
                key: Key('epub-find-hit-$i'),
                index: i,
                snippet: epubFindSnippet(book!, hits[i]),
                current: i == find.index,
              ),
              _ => const SizedBox.shrink(),
            },
          ),
        ),
      ],
    );
  }
}

/// A chapter's title over its hits.
final class _Heading extends StatelessWidget {
  const new(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

/// One hit: the words around it, the hit itself in bold.
final class _Hit extends StatelessWidget {
  const new({
    required this.index,
    required this.snippet,
    required this.current,
    super.key,
  });

  final int index;
  final EpubFindSnippet snippet;
  final bool current;

  @override
  Widget build(BuildContext context) => ListTile(
    dense: true,
    selected: current,
    title: Text.rich(
      TextSpan(
        children: [
          TextSpan(text: snippet.before),
          TextSpan(
            text: snippet.match,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          TextSpan(text: snippet.after),
        ],
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    ),
    onTap: () => Navigator.of(context).pop(index),
  );
}
