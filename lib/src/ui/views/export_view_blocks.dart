import 'package:niman/src/export/printed_fence.dart';
import 'package:niman/src/export/printed_view.dart';
import 'package:niman/src/projects/project_overview.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/todo_block_text.dart';
import 'package:niman/src/ui/views/view_block_view.dart';
import 'package:niman/src/views/view_answer.dart';
import 'package:niman/src/views/view_block.dart';
import 'package:niman/src/views/view_reader.dart';

/// What the `view` fences among [sources] ([fenceSource]) show at this moment,
/// for the page of the note at library-relative [notePath] (#1599), asked of
/// [views]: an export builds its page without reading anything.
Future<PrintedFences> exportViewBlocks(
  ViewReader views,
  List<String> sources, {
  required String notePath,
}) async {
  final printed = <String, PrintedFence>{};
  for (final source in sources) {
    final (language, body) = readFenceSource(source);
    if (language != 'view') continue;
    final key = fenceKey(source);
    if (printed.containsKey(key)) continue;
    final block = ViewBlock.parse(body);
    if (block.errors.isNotEmpty) {
      printed[key] = PrintedView(
        head: viewBlockName(block),
        problems: [
          for (final error in block.errors)
            [
              todoBlockErrorText(error),
              AppStrings.todoBlockLine(error.line),
            ].join(' — '),
        ],
      );
    } else if (await views.read(notePath, body) case final answer?) {
      printed[key] = printedView(answer);
    }
  }
  return printed;
}

/// [answer] as words.
PrintedView printedView(ViewAnswer answer) => PrintedView(
  head: answer.head,
  labels: switch (answer.block.show) {
    ViewShow.projects => [
      AppStrings.shelfSortTitle,
      AppStrings.manuscriptWords,
    ],
    ViewShow.chapters => [
      AppStrings.manuscriptChapter,
      AppStrings.manuscriptWords,
    ],
    _ => answer.labels,
  },
  counts: answer.block.show == ViewShow.counts,
  empty: answer.isEmpty ? viewEmptyText(answer) : null,
  groups: switch (answer.overview) {
    final overview? => _ofProject(answer, overview),
    null => _groups(answer),
  },
);

List<PrintedViewGroup> _ofProject(
  ViewAnswer answer,
  ProjectOverview overview,
) => switch (answer.block.show) {
  ViewShow.progress => [
    (
      name: null,
      count: 1,
      rows: [
        [
          if (overview.goal case final goal?) ...[
            AppStrings.projectWordsOf(overview.words, goal),
            '${overview.words * 100 ~/ goal}%',
          ] else
            AppStrings.wordCount(overview.words),
        ],
      ],
    ),
  ],
  ViewShow.projects => [
    (
      name: null,
      count: overview.parts.length,
      rows: [
        for (final part in overview.parts) [part.project.name, '${part.words}'],
      ],
    ),
  ],
  ViewShow.chapters => [
    (
      name: null,
      count: overview.chapters.length,
      rows: [
        for (final (at, chapter) in overview.chapters.indexed)
          ['${at + 1}. ${chapter.name}', '${chapter.words}'],
      ],
    ),
  ],
  ViewShow.checks => [
    for (final check in overview.checks)
      (
        name: check.says,
        count: check.notes.length,
        rows: [
          for (final note in check.notes) [note.name],
        ],
      ),
  ],
  _ => _groups(answer),
};

List<PrintedViewGroup> _groups(ViewAnswer answer) => [
  for (final group in answer.groups)
    (
      name: answer.block.group == null
          ? null
          : group.name.isEmpty
          ? '—'
          : group.name,
      count: group.count,
      rows: [
        for (final row in group.rows) [for (final cell in row.cells) cell.text],
      ],
    ),
];
