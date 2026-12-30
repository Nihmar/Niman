/// The notes annotating a PDF or a book (#284): its **companion notes**.
///
/// A companion is a plain note that names its file in its frontmatter,
///
/// ```markdown
/// ---
/// annotates: "[[Books/Dune.epub]]"
/// ---
/// ```
///
/// the link, not the note's name or folder, saying what it annotates: it
/// can live anywhere, be renamed, and a file can have more than one. So
/// nothing about annotations is kept anywhere but in notes; the index only
/// answers which notes declare `annotates`, and their links are resolved
/// as any link is.
///
/// Annotating a file appends to its first companion, in path order, and
/// makes one when it has none: in the library's annotations folder, named
/// after the file — `Annotations/Dune - Annotation.md`.
library;

import 'dart:io';

import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/annotation_gather.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/core/files.dart' show toStoredSecond;
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/frontmatter/fields.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/markdown/note_load.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/markdown/text_escape.dart';
import 'package:path/path.dart' as p;

/// Where an annotation was written: the note, and the offset its text
/// starts at, for the note to open there.
typedef WrittenAnnotation = ({String path, int offset});

/// The companion notes of the open library's files.
final class CompanionNotes {
  /// Companions found through [fields] and [links], written through
  /// [ops].
  const new({required this.fields, required this.links, required this.ops})
    : _known = null;

  new _knowing(this._known, CompanionNotes from)
    : fields = from.fields,
      links = from.links,
      ops = from.ops;

  /// The frontmatter key naming the annotated file.
  static const String key = 'annotates';

  /// Answers which notes declare [key], and what.
  final FieldSource fields;

  /// Resolves what they declare.
  final LinkSource links;

  /// Writes the notes.
  final NoteOperations ops;

  /// Every file's companions, looked up once; null asks for them each time.
  final Map<String, List<String>>? _known;

  /// These with every file's companions looked up once, now, for a run of
  /// writes to many files: [of] resolves every declared link of the library
  /// each time it is asked. It knows the notes it makes; let go of it when
  /// the run ends.
  Future<CompanionNotes> lookedUp() async =>
      CompanionNotes._knowing(await all(), this);

  /// The companion notes of the file at library-relative [path], in path
  /// order.
  Future<List<String>> of(String path) async {
    if (_known case final known?) return known[path] ?? const [];
    final out = <String>[];
    for (final (:note, :value) in await fields.fieldValues(key)) {
      if (out.contains(note.path)) continue;
      final resolved = await _resolve(value, from: note.path);
      if (resolved is ResolvedNote && resolved.note.path == path) {
        out.add(note.path);
      }
    }
    return out;
  }

  /// Every companion by the path of the file it names (#717), in one
  /// pass: [of] resolves every declared link each time it is asked, and a
  /// delete asks about a whole folder at once.
  Future<Map<String, List<String>>> all() async {
    final out = <String, List<String>>{};
    for (final (:note, :value) in await fields.fieldValues(key)) {
      final resolved = await _resolve(value, from: note.path);
      if (resolved is! ResolvedNote) continue;
      final notes = out.putIfAbsent(resolved.note.path, () => <String>[]);
      if (!notes.contains(note.path)) notes.add(note.path);
    }
    return out;
  }

  /// What [folder]'s notes declare on disk (#717): for each note read,
  /// the files it names — none, for a note that names no file (any more).
  ///
  /// The index can lag a moment behind a companion just written, so the
  /// folder Niman writes them to is looked at too — but only the notes
  /// the index does not know, or holds an older row for: an up-to-date
  /// folder costs one listing and no reads. By note, not by file: a note
  /// read here answers for itself in place of its row, and a file keeps
  /// the companions the index knows elsewhere (#775).
  Future<Map<String, List<String>>> freshIn(
    String folder, {
    required String root,
  }) async {
    final listed = await ops.markdownOnDisk(folder);
    final stale = <String>[];
    for (final entry in listed) {
      final indexed = await ops.find(entry.path);
      // The index's own test of a row against the disk (`index_tree.dart`):
      // the same size, and the mtime in whole seconds — the precision the
      // row keeps it at. Against the stat's milliseconds, any file written
      // off a whole second read as newer than its row, and every delete
      // re-read the whole folder (#776).
      if (indexed != null &&
          indexed.size == entry.size &&
          indexed.modified == toStoredSecond(entry.modified)) {
        continue; // the index already answered for this note
      }
      stale.add(entry.path);
    }
    if (stale.isEmpty) return const {};
    // Read in the isolate: the notes are not in the index yet, so the
    // ops' own read (which goes through it) cannot find them.
    final texts = await runApart(
      () => [
        for (final path in stale)
          (path: path, text: File(p.join(root, path)).readAsStringSync()),
      ],
    );
    final out = <String, List<String>>{};
    for (final entry in texts) {
      final files = out[entry.path] = <String>[];
      final frontmatter = parseFrontmatter(entry.text);
      for (final value in frontmatter?.fields[key] ?? const <String>[]) {
        final resolved = await _resolve(value, from: entry.path);
        if (resolved is! ResolvedNote) continue;
        if (!files.contains(resolved.note.path)) files.add(resolved.note.path);
      }
    }
    return out;
  }

  /// Where the file at library-relative [path] was annotated (#285): every
  /// link of its companions to a place of it, in the companions' order and
  /// then their text's.
  Future<List<AnnotationMark>> marksOf(String path) async =>
      await marksIn(path, await of(path));

  /// [marksOf] over [notes], the companions of the file at [path] as [of]
  /// gave them: for a caller that has them already.
  Future<List<AnnotationMark>> marksIn(String path, List<String> notes) async {
    final out = <AnnotationMark>[];
    final pointsHere = <String, bool>{};
    for (final note in notes) {
      // The note as the editor opens it, which is the text its offsets are
      // for: a CRLF companion read as it is on disk put every mark one
      // character late per `\r` before it (#374).
      final text = normalizedLineEndings(await ops.readNote(note));
      final links = await runApart(() => annotationLinksIn(text));
      for (final link in links) {
        // A path is read from the note it is written in, so the answer is
        // that note's own.
        final key = '$note:${link.markdown}:${link.target}';
        final here = pointsHere[key] ??= await _pointsAt(
          link,
          path,
          from: note,
        );
        if (!here) continue;
        out.add(
          AnnotationMark(
            note: note,
            offset: link.offset,
            place: link.place,
            title: link.title,
            highlight: link.highlight,
            bookmark: link.bookmark,
            end: link.end,
            quote: link.quote,
            label: link.label,
            passage: link.passage,
            comment: link.comment,
          ),
        );
      }
    }
    return out;
  }

  /// Keeps [section], the gathering of the file at [path]'s marks
  /// (`gatherMarks`), in its companion note: in place of the gathering it
  /// already holds, else at the note's end; the companion is made in
  /// [folder] when the file has none. Resolves to the note's path.
  Future<String> keepGathered(
    String path,
    String section, {
    required String folder,
    required String suffix,
  }) async {
    final note = await edit(
      path,
      change: (text) async => withGatheredSection(text, section),
      create: (head) => '$head\n$section\n',
      folder: folder,
      suffix: suffix,
    );
    return note!;
  }

  /// Rewrites the first companion of the file at [path] with [change], given
  /// the note's text with its line endings made `\n` and answering the text
  /// to keep, which is written back in the note's own endings; a [change]
  /// that leaves the text as it is writes nothing, and one is asked again when
  /// the note is saved meanwhile ([NoteOperations.editNote]).
  ///
  /// A file with no companion gets one in [folder], named after the file and
  /// [suffix], holding what [create] makes of its head (`companionHead`): the
  /// frontmatter that names the file, which the text goes under. A [create]
  /// that answers null makes none. Resolves to the note's path, or null when
  /// there is none and none was made.
  Future<String?> edit(
    String path, {
    required Future<String> Function(String text) change,
    required String? Function(String head) create,
    required String folder,
    required String suffix,
  }) async {
    final companions = await of(path);
    if (companions.isNotEmpty) {
      final note = companions.first;
      await ops.editNote(note, (raw) async {
        final text = normalizedLineEndings(raw);
        final changed = await change(text);
        return changed == text ? null : _withEndingsOf(raw, changed);
      });
      return note;
    }
    final content = create(companionHead(path));
    if (content == null) return null;
    final parent = folder.isEmpty
        ? folder
        : (await ops.ensureFolder(folder)).path;
    final created = await ops.createNote(
      parentPath: parent,
      name: '${p.url.basenameWithoutExtension(path)} - $suffix',
      content: content,
    );
    _known?[path] = [created.path];
    return created.path;
  }

  /// Takes the highlight [mark] out of its note (#626): its quote, and the
  /// blank line that kept it apart. Throws a [StateError] when the note no
  /// longer has it where [mark] says — it was edited since.
  Future<void> removeHighlight(AnnotationMark mark) =>
      rewriteMark(mark, withoutMark);

  /// Turns the highlight [mark] into an annotation saying [comment], where
  /// it is: its quote gains the heading an annotation has, named [label],
  /// and the comment under it, and its link loses its colour. Throws a
  /// [StateError] when the note no longer has it where [mark] says.
  Future<void> annotateHighlight(
    AnnotationMark mark, {
    required String label,
    required String comment,
  }) => rewriteMark(mark, (text, start, end) {
    final quote = text
        .substring(start, end)
        .replaceFirstMapped(
          _highlightPair(mark.highlight!),
          // The pair goes with one `&` of the two around it; first in the
          // fragment, it leaves the `#` only when more follows.
          (m) => m[1] == '#' && m[2]!.isNotEmpty ? '#' : m[2]!,
        );
    final said = comment.trim();
    final heading = escapeMarkdownText(label.replaceAll(RegExp(r'\s+'), ' '));
    return '${text.substring(0, start)}## ${heading.trim()}\n\n$quote'
        '${said.isEmpty ? '' : '\n$said\n'}${text.substring(end)}';
  });

  /// Gives the highlight [mark] the colour [colour]. Throws a [StateError]
  /// when the note no longer has it where [mark] says.
  Future<void> recolour(AnnotationMark mark, HighlightColour colour) =>
      rewriteMark(
        mark,
        (text, start, end) =>
            text.substring(0, start) +
            text
                .substring(start, end)
                .replaceFirstMapped(
                  _highlightPair(mark.highlight!),
                  (m) => '${m[1]}highlight=${colour.id}${m[2]}',
                ) +
            text.substring(end),
      );

  /// Rewrites the note of [mark], a highlight or a bookmark, with [change],
  /// given its text and where the mark is in it; the note's line endings are
  /// kept. Throws a [StateError] when the note no longer has it where [mark]
  /// says.
  Future<void> rewriteMark(
    AnnotationMark mark,
    String Function(String text, int start, int end) change,
  ) async {
    final end = mark.end;
    if (end == null) {
      throw StateError('$mark is not a highlight or a bookmark');
    }
    await ops.editNote(
      mark.note,
      (raw) => _markChanged(raw, mark, end, change),
    );
  }

  /// The note [raw] with [change] made to [mark], which ends at [end].
  static Future<String> _markChanged(
    String raw,
    AnnotationMark mark,
    int end,
    String Function(String text, int start, int end) change,
  ) async {
    final text = normalizedLineEndings(raw);
    final links = await runApart(() => annotationLinksIn(text));
    final still = links.any(
      (link) =>
          link.highlight == mark.highlight &&
          link.bookmark == mark.bookmark &&
          link.offset == mark.offset &&
          link.end == end &&
          link.place == mark.place,
    );
    if (!still) throw StateError('${mark.note} changed under $mark');
    return _withEndingsOf(raw, change(text, mark.offset, end));
  }

  /// [text], its line endings `\n`, with the ones [raw] has.
  static String _withEndingsOf(String raw, String text) =>
      raw.contains('\r\n') ? text.replaceAll('\n', '\r\n') : text;

  /// Whether [link], written in the note at [from], resolves to the file at
  /// [path].
  Future<bool> _pointsAt(
    AnnotationLink link,
    String path, {
    required String from,
  }) async {
    final resolved = link.markdown
        ? await links.resolveMarkdown(link.target, from: from)
        : await links.resolveWiki(link.target, from: from);
    return resolved is ResolvedNote && resolved.note.path == path;
  }

  /// What a frontmatter [value] of the note at [from] names: a wikilink
  /// (`[[Books/Dune.epub]]`, as Obsidian writes a link in a property), a
  /// Markdown link, or a bare path.
  Future<ResolveResult> _resolve(String value, {required String from}) {
    final query = queryOf(value, from: from);
    return query.markdown
        ? links.resolveMarkdown(query.target, from: from)
        : links.resolveWiki(query.target, from: from);
  }

  /// What a value of [key], written in the note at [from], asks the index
  /// for: a wikilink, a Markdown link or a bare path.
  static LinkQuery queryOf(String value, {required String from}) {
    final text = value.trim();
    if (text.startsWith('[[') && text.endsWith(']]')) {
      final ref = parseWikiRef(text.substring(2, text.length - 2));
      return (target: ref.target, from: from, markdown: false);
    }
    final markdown = _markdownLink.firstMatch(text);
    return markdown == null
        ? (target: text, from: from, markdown: false)
        : (target: markdown[1]!, from: from, markdown: true);
  }

  static final RegExp _markdownLink = RegExp(r'^\[[^\]]*\]\(([^)]+)\)$');

  /// Writes [annotation] into the file's first companion, or into a new
  /// one in [folder] named after the file and [suffix]; links written as
  /// [linkType] says.
  Future<WrittenAnnotation> write(
    Annotation annotation, {
    required String folder,
    required String suffix,
    required LinkType linkType,
  }) async {
    final companions = await of(annotation.path);
    final String path;
    final String text;
    if (companions.isNotEmpty) {
      path = companions.first;
      text = annotation.toMarkdown(linkType: linkType, note: path);
      await ops.appendToNote(path, text);
    } else {
      // The folder as the library spells it (#904).
      final parent = folder.isEmpty
          ? folder
          : (await ops.ensureFolder(folder)).path;
      final name =
          '${p.url.basenameWithoutExtension(annotation.path)} - $suffix';
      // The note's folder is what a Markdown embed is written from; its
      // name is not, and a taken one only gets a number.
      text = annotation.toMarkdown(
        linkType: linkType,
        note: parent.isEmpty ? '$name.md' : '$parent/$name.md',
      );
      final note = await ops.createNote(
        parentPath: parent,
        name: name,
        content: '${companionHead(annotation.path)}\n$text',
      );
      path = note.path;
    }
    // The same text the editor opens the note with, so the offset is where
    // its caret goes: the raw file's would be one character late per `\r`
    // before the annotation when the companion is CRLF (#374).
    final written = normalizedLineEndings(await ops.readNote(path));
    final at = written.lastIndexOf(text);
    return (path: path, offset: at == -1 ? written.length : at);
  }

  /// The frontmatter of a new companion of the file at library-relative
  /// [path].
  static String companionHead(String path) {
    final link = '[[$path]]'.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
    return '---\n$key: "$link"\n---\n';
  }
}

/// [text] without the mark over `[start, end)`: its quote, and the blank line
/// that kept it apart.
String withoutMark(String text, int start, int end) {
  var before = text.substring(0, start);
  var after = text.substring(end);
  if (after.isEmpty) {
    before = before.replaceFirst(RegExp(r'\n+$'), '\n');
  } else if (before.isEmpty || before.endsWith('\n\n')) {
    after = after.replaceFirst(RegExp(r'^\n+'), '');
  }
  return '$before$after';
}

/// The `highlight=` pair of [colour] in a link's fragment, with the `#` or
/// `&` before it and the `&` after it, if any: in any case and anywhere in
/// the fragment, as `annotationLinksIn` reads it.
RegExp _highlightPair(HighlightColour colour) =>
    RegExp('([#&])highlight=${colour.id}\\b(&?)', caseSensitive: false);
