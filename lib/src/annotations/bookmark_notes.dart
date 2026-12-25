/// What a bookmark's companion note is changed by (#1573): renaming it,
/// taking it out, and putting back one just taken out.
///
/// Adding one is writing it, as any mark is (`CompanionNotes.write`). Each of
/// these reads the note again and refuses, with a [StateError], when the
/// bookmark is not where it was said to be.
library;

import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/annotations/companion_notes.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/place_link.dart';
import 'package:niman/src/markdown/note_load.dart';

/// A bookmark taken out of its note: the note's text around it, line endings
/// `\n`, and the bookmark as it was written there.
typedef RemovedBookmark = ({
  String note,
  String before,
  String after,
  String section,
});

/// The bookmarks of the companion notes of a library.
final class BookmarkNotes {
  /// The bookmarks kept in the companion notes.
  const new(this.companions);

  /// Reads and writes the notes.
  final CompanionNotes companions;

  /// Names the bookmark [mark] [name], in its link's label. A name the note
  /// could not be read back with is refused, with a [StateError].
  Future<void> rename(AnnotationMark mark, String name) async {
    _check(mark);
    await companions.rewriteMark(
      mark,
      (text, start, end) => renamedBookmark(text, start, end, name),
    );
  }

  /// Takes the bookmark [mark] out of its note; the answer puts it back
  /// ([putBack]).
  Future<RemovedBookmark> remove(AnnotationMark mark) async {
    _check(mark);
    // Not final: the change is asked again when the note is saved meanwhile.
    late RemovedBookmark removed;
    await companions.rewriteMark(mark, (text, start, end) {
      final after = withoutMark(text, start, end);
      removed = (
        note: mark.note,
        before: text,
        after: after,
        section: text.substring(start, end),
      );
      return after;
    });
    return removed;
  }

  /// Puts [removed] back: where it was when its note was not changed since,
  /// else at the note's end, where a new one goes.
  Future<void> putBack(RemovedBookmark removed) async {
    final ops = companions.ops;
    final back = await ops.editNote(
      removed.note,
      (raw) => normalizedLineEndings(raw) != removed.after
          ? null
          : raw.contains('\r\n')
          ? removed.before.replaceAll('\n', '\r\n')
          : removed.before,
    );
    if (!back) await ops.appendToNote(removed.note, removed.section);
  }

  static void _check(AnnotationMark mark) {
    if (!mark.isBookmark) throw StateError('$mark is not a bookmark');
  }
}

/// [text], a note, with the bookmark over `[start, end)` named [name]. Throws
/// a [StateError] when the note would not read back as the same bookmark: a
/// name that is Markdown of its own (an odd backtick, a backslash at its end)
/// may take the link with it.
String renamedBookmark(String text, int start, int end, String name) {
  final section = text.substring(start, end);
  final was = annotationLinksIn(section);
  final links = [
    for (final link in parseLinks(section))
      if (_isBookmark(section, link)) link,
  ];
  if (was.length != 1 || links.length != 1) {
    throw StateError('not one bookmark in "$section"');
  }
  final link = links.single;
  final source = section.substring(link.start, link.end);
  final label = name.replaceAll(RegExp(r'\s+'), ' ').trim();
  final String renamed;
  switch (link) {
    case WikiLink():
      final pipe = source.indexOf('|');
      final target = source.substring(0, pipe == -1 ? source.length - 2 : pipe);
      renamed = '$target|${placeLinkLabel(label, LinkType.wikilink)}]]';
    case MarkdownLink():
      final target = source.substring(source.lastIndexOf(']('));
      renamed = '[${placeLinkLabel(label, LinkType.markdown)}$target';
  }
  final now = section.replaceRange(link.start, link.end, renamed);
  final read = annotationLinksIn(now);
  if (read.length != 1 ||
      !read.single.bookmark ||
      read.single.place != was.single.place ||
      read.single.target != was.single.target ||
      read.single.quote != was.single.quote) {
    throw StateError('"$name" cannot name a bookmark');
  }
  return text.replaceRange(start, end, now);
}

bool _isBookmark(String section, ParsedLink link) =>
    annotationLinksIn(section.substring(link.start, link.end))
        .any((found) => found.bookmark);
