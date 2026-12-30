/// How many paragraphs of a chapter differ from the chapter as it was
/// (#1535): the alignment the review and the write-back are made from.
library;

import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/epub/edit/chapter_align.dart';
import 'package:niman/src/epub/edit/chapter_align_markdown.dart';

/// The blocks of [edited] that are not [original]'s, added, changed or
/// removed. A block that only moved does not count.
int changedParagraphsOf(String original, String edited) {
  if (original == edited) return 0;
  var count = 0;
  for (final entry in alignChapterMarkdown(original, edited).entries) {
    if (entry.kind != AlignKind.kept) count++;
  }
  return count;
}

/// [changedParagraphsOf] on an isolate.
Future<int> changedParagraphsInBackground(String original, String edited) =>
    runApart(() => changedParagraphsOf(original, edited));

/// The text of the blocks of [edited] that are changed or added: what a
/// chapter that cannot be written back keeps of what was written in it.
List<String> changedParagraphTexts(String original, String edited) {
  if (original == edited) return const [];
  final aligned = alignChapterMarkdown(original, edited);
  return [
    for (final entry in aligned.entries)
      if (entry.kind == AlignKind.changed || entry.kind == AlignKind.added)
        aligned.newBlocks[entry.newIndex].text,
  ];
}
