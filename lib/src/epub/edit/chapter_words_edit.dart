/// A block's words changed in the XHTML (#1534): patched between its tags
/// when only the words moved, its inside written again when the formatting
/// did.
library;

import 'package:niman/src/epub/edit/chapter_changes.dart';
import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/chapter_patch.dart';
import 'package:niman/src/epub/edit/chapter_rewrite.dart';
import 'package:niman/src/epub/edit/chapter_site.dart';
import 'package:niman/src/epub/edit/chapter_token_diff.dart';
import 'package:niman/src/epub/edit/chapter_tokens.dart';
import 'package:niman/src/epub/edit/chapter_write_context.dart';

/// Makes the words of the block at [site], which the chapter's Markdown
/// says as [was], those of [now]; [line] is the line of the edited Markdown
/// the block is on. Null when they are the same; else how they changed.
ChapterChangeKind? editInline(
  WriteContext c,
  Site site,
  List<Tok> was,
  List<Tok> now,
  int line, {
  bool breaksToSpaces = false,
  String? cutCore,
}) {
  final run = site.joined.isEmpty
      ? c.reader.read(site.content, flatten: site.flatten, line: site.line)
      : c.reader.readJoined(site.joined);
  if (run.lock != null) {
    throw c.fail(
      ChapterFailureReason.unreadable,
      line,
      'the block ${run.lock}',
      lock: run.lock,
    );
  }
  // What the XHTML says must be what the Markdown says it does: it is what
  // the trace and this reading both rest on.
  if (canonOfTokens(run.tokens) != canonOfTokens(was)) {
    throw c.fail(
      ChapterFailureReason.unreadable,
      line,
      'the block of the book cannot be read safely',
    );
  }
  if (breaksToSpaces) {
    // A heading's `<br/>` is a space in the Markdown: made a paragraph, it
    // is written as the space the edited Markdown says.
    for (var i = 0; i < run.tokens.length; i++) {
      final t = run.tokens[i];
      if (t.isSpace && !t.virtual && c.text.startsWith('<br', t.start)) {
        run.tokens[i] = OTok.char(0xE0FF, t.start, t.end, t.parent, t.fmt);
      }
    }
  } else if (canonOfTokens(now) == canonOfTokens(was) && cutCore == null) {
    return null;
  }
  final match = matchTokens(run.tokens, now);
  String write(Tok atom, List<OTok> gone) =>
      c.atoms.write(atom, gone, line: line);
  final patch = patchWords(
    source: c.text,
    site: site,
    old: run,
    neu: now,
    match: match,
    notes: c.source.notes!,
    writeAtom: write,
    cutCore: cutCore,
  );
  if (patch != null) {
    c.splices.addAll(patch);
  } else {
    final inside = rewriteWords(
      source: c.text,
      site: site,
      old: run,
      neu: now,
      match: match,
      notes: c.source.notes!,
      writeAtom: write,
      cutCore: cutCore,
    );
    if (inside == null) {
      throw c.fail(
        ChapterFailureReason.formatting,
        line,
        'the formatting of this block cannot be changed',
      );
    }
    c.splices.replace(site.contentStart, site.contentEnd, inside);
  }
  final sameWords =
      [for (final t in was) t.text].join() ==
      [for (final t in now) t.text].join();
  return sameWords ? ChapterChangeKind.reformatted : ChapterChangeKind.changed;
}
