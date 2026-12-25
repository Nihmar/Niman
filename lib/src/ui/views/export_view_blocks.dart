import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:niman/src/core/logging.dart';
import 'package:niman/src/export/pdf_raster_support.dart' show decodePicture;
import 'package:niman/src/export/printed_fence.dart';
import 'package:niman/src/export/printed_view.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/projects/project_overview.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/todo_block_text.dart';
import 'package:niman/src/ui/views/view_block_view.dart';
import 'package:niman/src/views/view_answer.dart';
import 'package:niman/src/views/view_block.dart';
import 'package:niman/src/views/view_picture_path.dart';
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
      printed[key] = printedView(
        answer,
        pictures: await _pictures(views.state.session, answer),
      );
    }
  }
  return printed;
}

/// How wide a picture of a table is, in pixels: enough for a sheet, and no more
/// than a list of fifty can carry.
const int _pictureWidth = 320;

/// The pictures of [answer], small. One that cannot be read is left out: its
/// name is printed.
Future<Map<ViewCell, Uint8List>> _pictures(
  LibrarySession session,
  ViewAnswer answer,
) async {
  final out = <ViewCell, Uint8List>{};
  for (final row in answer.rows) {
    for (final cell in row.cells) {
      if (cell.picture == null) continue;
      try {
        final path = await viewPicturePath(session, row, cell.picture!);
        if (path == null) continue;
        final picture = await decodePicture(
          await File(path).readAsBytes(),
          _pictureWidth,
        );
        final png = await picture.toByteData(format: ui.ImageByteFormat.png);
        picture.dispose();
        if (png != null) out[cell] = png.buffer.asUint8List();
      } on Object catch (error) {
        const AppLogger(name: 'views').warning('picture not printed: $error');
      }
    }
  }
  return out;
}

/// A row of words alone.
List<PrintedViewCell> _words(List<String> cells) => [
  for (final cell in cells) (text: cell, picture: null),
];

/// [answer] as it is printed, with its [pictures].
PrintedView printedView(
  ViewAnswer answer, {
  Map<ViewCell, Uint8List> pictures = const {},
}) => PrintedView(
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
    null => _groups(answer, pictures),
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
        _words([
          if (overview.goal case final goal?) ...[
            AppStrings.projectWordsOf(overview.words, goal),
            '${overview.words * 100 ~/ goal}%',
          ] else
            AppStrings.wordCount(overview.words),
        ]),
      ],
    ),
  ],
  ViewShow.projects => [
    (
      name: null,
      count: overview.parts.length,
      rows: [
        for (final part in overview.parts)
          _words([part.project.name, '${part.words}']),
      ],
    ),
  ],
  ViewShow.chapters => [
    (
      name: null,
      count: overview.chapters.length,
      rows: [
        for (final (at, chapter) in overview.chapters.indexed)
          _words(['${at + 1}. ${chapter.name}', '${chapter.words}']),
      ],
    ),
  ],
  ViewShow.checks => [
    for (final check in overview.checks)
      (
        name: check.says,
        count: check.notes.length,
        rows: [
          for (final note in check.notes) _words([note.name]),
        ],
      ),
  ],
  _ => _groups(answer, const {}),
};

List<PrintedViewGroup> _groups(
  ViewAnswer answer,
  Map<ViewCell, Uint8List> pictures,
) => [
  for (final group in answer.groups)
    (
      name: answer.block.group == null
          ? null
          : group.name.isEmpty
          ? '—'
          : group.name,
      count: group.count,
      rows: [
        for (final row in group.rows)
          [
            for (final cell in row.cells)
              (text: cell.text, picture: pictures[cell]),
          ],
      ],
    ),
];
