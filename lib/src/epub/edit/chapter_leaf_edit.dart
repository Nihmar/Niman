/// One block of the chapter made another (#1534), whatever it is.
library;

import 'package:niman/src/epub/edit/chapter_changes.dart';
import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/edit/chapter_md.dart';
import 'package:niman/src/epub/edit/chapter_site.dart';
import 'package:niman/src/epub/edit/chapter_table_edit.dart';
import 'package:niman/src/epub/edit/chapter_words_edit.dart';
import 'package:niman/src/epub/edit/chapter_write_context.dart';
import 'package:niman/src/epub/edit/chapter_write_shapes.dart';

/// Makes the leaf [o] of the chapter, whose block is [site], the leaf [n] of
/// the edited Markdown; how it changed.
ChapterChangeKind editLeaf(WriteContext c, MdLeaf o, MdLeaf n, Site site) {
  switch (o.kind) {
    case MdKind.table:
      return editTable(c, o, n) ? tableChange : ChapterChangeKind.reformatted;
    case MdKind.code:
      throw c.fail(
        ChapterFailureReason.readOnly,
        n.line,
        'code is not edited',
        lock: const ChapterLock(ChapterLockReason.code),
      );
    case MdKind.paragraph || MdKind.heading || MdKind.item || MdKind.note:
      var kind = retag(c, o, n, site);
      final words = editInline(
        c,
        site,
        c.oldReading.tokens(o),
        c.newReading.tokens(n),
        n.line,
        breaksToSpaces: o.kind == MdKind.heading && n.kind == MdKind.paragraph,
      );
      kind = words ?? kind;
      final task = taskEdit(c, o, n, site);
      return kind ?? task ?? ChapterChangeKind.reformatted;
    case MdKind.rule || MdKind.opaque:
      throw c.fail(
        ChapterFailureReason.readOnly,
        n.line,
        'the block is not edited',
      );
  }
}
