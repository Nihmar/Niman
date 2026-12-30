/// The EPUB glue of a folder export (#303), split from the isolate's
/// orchestration: what a book takes from `index.md`, and one note as a
/// chapter.
library;

import 'dart:io';
import 'dart:isolate';

import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/export/epub_book.dart';
import 'package:niman/src/export/epub_web_pictures.dart';
import 'package:niman/src/export/export_sources.dart';
import 'package:niman/src/export/export_tree_pages.dart';
import 'package:niman/src/export/export_tree_whiteboards.dart';
import 'package:niman/src/export/note_html.dart';
import 'package:niman/src/export/note_html_source.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:path/path.dart' as p;

/// What a folder's book takes from the frontmatter, and the lines to log
/// when there is none to take (#303, E3).
typedef ExportTreeFrontmatter = ({
  EpubMetadata metadata,
  List<String> warnings,
});

/// Why an exported folder has no metadata for its book (#303, E3).
enum EpubMetadataProblem {
  /// No `index.md` at the folder's root.
  missingIndex,

  /// `index.md` is there but carries no frontmatter.
  missingFrontmatter,
}

/// A folder's book: its metadata source and its chapters.
abstract final class ExportTreeBook {
  /// The problem an exported folder's metadata source has, found before the
  /// export starts: no `index.md` at [folder]'s root, or one with nothing
  /// in it (E3). Null when the folder has a source.
  ///
  /// It reads the folder's own listing and, when there is one, `index.md` —
  /// never the tree — so a caller can ask before the export does its work;
  /// the read runs off the UI isolate.
  static Future<EpubMetadataProblem?> problemOf(String folder) async {
    try {
      return await runApart(() {
        File? index;
        for (final entry in Directory(folder).listSync(followLinks: false)) {
          if (entry is! File) continue;
          if (p.basename(entry.path).toLowerCase() != 'index.md') continue;
          index = entry;
          break;
        }
        final file = index;
        if (file == null) return EpubMetadataProblem.missingIndex;
        return parseFrontmatter(ExportTreePages.readNote(file.path)) == null
            ? EpubMetadataProblem.missingFrontmatter
            : null;
      });
    } on FileSystemException {
      // A folder that is not there is the export's failure to report, not
      // the pre-flight's.
      return null;
    }
  }

  /// The frontmatter a folder's book takes: `index.md`'s, when the exported
  /// folder has one at its root (#303).
  ///
  /// A folder has no frontmatter of its own, and a book's metadata belongs
  /// to the book, not to whichever note sorts first: `index.md` is the note
  /// the author writes it in.
  ///
  /// A book without one — or with one that says nothing — is not a failure,
  /// but it is silent: the package carries the folder's name and nothing
  /// else. Why travels in the answer's `warnings`, for the caller to log
  /// where its logger lives (E3).
  static ExportTreeFrontmatter frontmatter(ExportTreeWalk tree) {
    final rel = _rootIndex(tree);
    if (rel == null) {
      const warning =
          'the exported folder has no index.md at its root: the book carries '
          "the folder's name and no metadata";
      return (metadata: const EpubMetadata(), warnings: <String>[warning]);
    }
    final text = ExportTreePages.readNote(p.join(tree.root, rel));
    final warnings = <String>[];
    if (parseFrontmatter(text) == null) {
      warnings.add(
        "the book's index.md has no frontmatter: the package carries the "
        "folder's name and no metadata",
      );
    }
    return (metadata: epubMetadataOf(text), warnings: warnings);
  }

  /// The notes of [tree] a book holds, in reading order (#1308): name order
  /// with the folders among the notes, as the walk lists them — a folder's
  /// notes together, a part between the chapters that number around it —
  /// with `index.md` at the exported folder's root first. That page is the
  /// book's title, its cover and its contents: a book converted into notes
  /// and exported again opens on it, wherever its name sorts.
  static List<ExportTreeEntry> chapters(ExportTreeWalk tree) {
    final notes = [
      for (final entry in tree.entries)
        if (!entry.isDir && ExportTreePages.isNote(entry.rel)) entry,
    ];
    final index = _rootIndex(tree);
    final at = index == null
        ? -1
        : notes.indexWhere((entry) => entry.rel == index);
    if (at <= 0) return notes;
    return [notes[at], ...notes.sublist(0, at), ...notes.sublist(at + 1)];
  }

  /// The `index.md` at the exported folder's root, or null: the book's
  /// metadata source, and its first page.
  static String? _rootIndex(ExportTreeWalk tree) {
    final rel = tree.notes['index.md'];
    return rel == null || p.dirname(rel) != '.' ? null : rel;
  }

  /// Adds one note of [tree] to [book] as a chapter (#303), answering how
  /// many formulas its page drew and how many it left as source — an
  /// ad-hoc diagnostic for math that never shows. Its pictures of the web
  /// come through [web], which throws [EpubPicturesStopped] on a cancel.
  static Future<({int formulas, int sources})> addChapter(
    EpubBook book,
    ExportTreeWalk tree,
    ExportTreeEntry entry, {
    required EpubWebPictures web,
    required SendPort events,
    bool kanban = false,
  }) async {
    final rel = entry.rel;
    final noteDir = p.dirname(rel);
    final href = 'OEBPS/text/${tree.names[rel]}.xhtml';
    final text = ExportTreePages.readNote(entry.abs);
    final images = <String, String>{};
    final targets = ExportSources.pictureTargets(text);
    for (final target in targets) {
      final picture = ExportTreePages.fileIn(target, noteDir, tree.files);
      if (picture == null) continue;
      final url = await book.imageHref(
        p.posix.dirname(href),
        p.join(tree.root, picture),
      );
      if (url != null) images[target] = url;
    }
    final drawn = await drawnWhiteboards(text, noteDir, tree, events);
    for (final MapEntry(key: target, value: picture) in drawn.entries) {
      final url = await book.imageHref(p.posix.dirname(href), picture);
      if (url != null) images[target] = url;
    }
    // What is on the web is downloaded into the book (#1309); what did not
    // come is the page's alt text, linked.
    images.addAll(await web.carry(book, p.posix.dirname(href), targets));
    final title = ExportTreePages.pageTitle(text, rel);
    final source = NoteHtmlSource(
      text: text,
      title: title,
      images: images,
      // A book's chapters link to each other, as the HTML zip's pages do.
      links: ExportTreePages.linkUrls(text, noteDir, tree, '.xhtml'),
      anchors: ExportTreePages.linkAnchors(text, noteDir, tree),
      kanban: kanban,
      epub: true,
    );
    final html = NoteHtml(source);
    final body = html.body();
    book.addChapter(
      href: href,
      title: title,
      body: body,
      fontFaces: html.fontFaces,
      hasSvg: html.usesSvg,
      hasBoard: html.boardSheet != null,
      folder: noteDir == '.' ? '' : noteDir,
      opensFolder: _ownPage.hasMatch(p.basenameWithoutExtension(rel)),
    );
    return (
      formulas: _count(body, '<svg'),
      sources: _count(body, 'class="math-source"'),
    );
  }
}

/// A folder's own page, the note a part opens on: its number is zero
/// (`00 Part One.md`), as a converted book names it (#1138).
final RegExp _ownPage = RegExp('^0+(?![0-9])');

/// How many times [needle] appears in [text]; a diagnostic count, not a
/// parser.
int _count(String text, String needle) {
  var count = 0;
  var at = 0;
  while (true) {
    final found = text.indexOf(needle, at);
    if (found < 0) return count;
    count++;
    at = found + needle.length;
  }
}
