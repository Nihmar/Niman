/// The walk and the pages of a folder export (#24), split from the
/// isolate's orchestration so a page can be built — and tested — without a
/// `TreeExport`.
///
/// Everything here works over the tree: which entries it holds, what a
/// note's page is called, and how a link or a picture inside the subtree
/// resolves. It reads the disk and builds strings; the zip, the isolate and
/// the progress are the caller's.
library;

import 'dart:io';

import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/export/export_anchors.dart';
import 'package:niman/src/export/export_sources.dart';
import 'package:niman/src/export/html_page.dart';
import 'package:niman/src/export/kanban_sheet.dart';
import 'package:niman/src/export/note_html.dart';
import 'package:niman/src/export/note_html_source.dart';
import 'package:niman/src/export/paper_size.dart';
import 'package:niman/src/export/pdf_printer.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/links/link_path.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/markdown/note_bytes.dart';
import 'package:niman/src/whiteboard/whiteboard_path.dart';
import 'package:path/path.dart' as p;

/// One entry of the subtree: its absolute path, its zip name, and whether
/// it is a folder.
typedef ExportTreeEntry = ({String abs, String rel, bool isDir});

/// The walked tree, its root, the lookups links and pictures resolve with,
/// and the page name each note gets inside the export.
typedef ExportTreeWalk = ({
  String root,
  List<ExportTreeEntry> entries,
  Set<String> files,
  Map<String, String> notes,
  Map<String, List<String>> stems,
  Map<String, String> names,
});

/// One subtree, walked once, and the pages built from it.
abstract final class ExportTreePages {
  /// The subtree of [dir] in name order: every file and folder whose name
  /// does not start with a dot (settings, trash and history are not part of
  /// an export).
  ///
  /// A folder's children — folders and files together — are listed by the
  /// name key the library's tree sorts names by (#1308): `Chapter 2` before
  /// `Chapter 10`, a capital with a small letter, an accent with its bare
  /// letter, and the name breaking a tie. Folders are not set apart (the
  /// tree itself lists them first): a book converted into notes numbers its
  /// parts and its loose chapters together (`01 Preface.md`,
  /// `02 Part One/`, `03 Epilogue.md`), and that is the order it reads in.
  /// The Markdown, HTML and PDF zips list their entries in it too: one
  /// order for every format.
  static ExportTreeWalk walk(String dir) {
    final entries = <ExportTreeEntry>[];
    _visit(Directory(dir), '', entries);
    return index(dir, entries);
  }

  /// The subtree of the library-relative [paths] under [root] (#1455): each
  /// note, and each folder with all it holds, named by where it is under the
  /// deepest folder that holds them all — a lone folder keeps its own name —
  /// in the order of its name. What is not on disk, or begins with a dot, is
  /// left out.
  static ExportTreeWalk walkSelection(String root, List<String> paths) {
    final wanted =
        <(String, FileSystemEntityType)>[
            for (final path in paths)
              if (!p.posix.basename(path).startsWith('.'))
                (
                  path,
                  FileSystemEntity.typeSync(
                    p.join(root, path),
                    followLinks: false,
                  ),
                ),
          ]
          ..sort((a, b) => nameSortKey(a.$1).compareTo(nameSortKey(b.$1)))
          ..removeWhere(
            (each) =>
                each.$2 != FileSystemEntityType.directory &&
                each.$2 != FileSystemEntityType.file,
          );
    final base = _commonParent([for (final each in wanted) each.$1]);
    final entries = <ExportTreeEntry>[];
    for (final (path, type) in wanted) {
      final abs = p.join(root, path);
      final rel = base.isEmpty ? path : path.substring(base.length + 1);
      entries.add((
        abs: abs,
        rel: rel,
        isDir: type == FileSystemEntityType.directory,
      ));
      if (type == FileSystemEntityType.directory) {
        _visit(Directory(abs), rel, entries);
      }
    }
    // The names are relative to the folder that holds them all, so that is
    // the walk's root: a picture or a linked note is read from under it.
    return index(p.join(root, base), entries);
  }

  /// The deepest folder that holds every one of [paths]: '' when they share
  /// none, or when one is itself a folder at the top.
  static String _commonParent(List<String> paths) {
    if (paths.isEmpty) return '';
    var common = p.posix.split(p.posix.dirname(paths.first));
    if (common.length == 1 && common.first == '.') common = [];
    for (final path in paths.skip(1)) {
      final parts = p.posix.split(p.posix.dirname(path));
      var shared = 0;
      while (shared < common.length &&
          shared < parts.length &&
          common[shared] == parts[shared]) {
        shared++;
      }
      common = common.sublist(0, shared);
    }
    return common.join('/');
  }

  /// Adds what is under [current], at [rel], to [entries].
  static void _visit(
    Directory current,
    String rel,
    List<ExportTreeEntry> entries,
  ) {
    // No link is followed: a symbolic link inside the folder is listed as
    // a `Link`, which is neither a `Directory` nor a `File`, so it adds
    // nothing and is never walked into — content outside the exported
    // tree stays out, and a link cycle cannot recurse (every other walker
    // sets this too).
    for (final (child, name) in _inTreeOrder(
      current.listSync(followLinks: false),
    )) {
      if (name.startsWith('.')) continue;
      final childRel = rel.isEmpty ? name : '$rel/$name';
      if (child is Directory) {
        entries.add((abs: child.path, rel: childRel, isDir: true));
        _visit(child, childRel, entries);
      } else if (child is File) {
        entries.add((abs: child.path, rel: childRel, isDir: false));
      }
    }
  }

  /// [children] with their names, by `name_key` then `name` as `notes_tree`
  /// orders them (#1070), folders among the files. Each key is made once,
  /// not at every comparison, and names compare by code unit — SQLite's byte
  /// order but for the characters above the Basic Multilingual Plane.
  static List<(FileSystemEntity, String)> _inTreeOrder(
    List<FileSystemEntity> children,
  ) {
    final keyed =
        [
          for (final child in children)
            (
              entity: child,
              name: p.basename(child.path),
              key: nameSortKey(p.basename(child.path)),
            ),
        ]..sort((a, b) {
          final keys = a.key.compareTo(b.key);
          return keys != 0 ? keys : a.name.compareTo(b.name);
        });
    return [for (final item in keyed) (item.entity, item.name)];
  }

  /// The tree of [entries] under [root], in the order given: the lookups
  /// and the page names, built without touching the disk — so a tree with
  /// names the host's file system refuses (`a.md` beside `a.MD` on Windows
  /// or macOS, a `?` on Windows) can still be tested.
  static ExportTreeWalk index(String root, List<ExportTreeEntry> entries) {
    final files = <String>{
      for (final entry in entries)
        if (!entry.isDir) entry.rel,
    };
    final noteFiles = [
      for (final file in files)
        if (isNote(file)) file,
    ];
    final notes = <String, String>{
      for (final file in noteFiles) file.toLowerCase(): file,
    };
    final stems = <String, List<String>>{};
    for (final file in noteFiles) {
      (stems[_stem(file).toLowerCase()] ??= <String>[]).add(file);
    }
    // The page name a note gets inside the export: its stem when that is
    // free, a numbered one when two notes would land on one entry. Names
    // are kept unique case-insensitively: `a.md` and `a.MD` are two notes
    // on Linux and one file name on Windows (E7).
    final names = <String, String>{};
    final used = <String>{};
    for (final file in noteFiles) {
      final wanted = _stem(file);
      var name = wanted;
      for (var n = 2; !used.add(name.toLowerCase()); n++) {
        name = '$wanted-$n';
      }
      names[file] = name;
    }
    return (
      root: root,
      entries: entries,
      files: files,
      notes: notes,
      stems: stems,
      names: names,
    );
  }

  /// Whether [rel] becomes a page: a Markdown note.
  static bool isNote(String rel) => p.extension(rel).toLowerCase() == '.md';

  /// The note at [abs] as the app reads it: decoded leniently — a note with
  /// a broken byte is still a note (`NoteOps.readNote`) — and without its
  /// BOM. A strict decode would turn one bad byte anywhere in the tree into
  /// a failed export of the whole folder (E9).
  static String readNote(String abs) {
    final bytes = File(abs).readAsBytesSync();
    final text = decodeNoteText(bytes);
    return text.isNotEmpty && text.codeUnitAt(0) == 0xFEFF
        ? text.substring(1)
        : text;
  }

  /// The whole page for [text], the note at [rel] of [tree].
  ///
  /// [linkExtension] is what a note link points at — the page the zip
  /// holds, `.html` or `.pdf` — and [embedPictures] is the printed page's
  /// own picture form, a `file:` URL the engine fetches. [kanban] says the
  /// Kanban feature is on (#1170): a board is then drawn as one.
  static String page(
    String text,
    String rel,
    ExportTreeWalk tree,
    String language,
    String linkExtension, {
    bool embedPictures = false,
    bool kanban = false,
  }) => built(
    text,
    rel,
    tree,
    language,
    linkExtension,
    embedPictures: embedPictures,
    kanban: kanban,
  ).html;

  /// [page], with the paper a printer must print it on (#1170): each note
  /// of a PDF folder is printed on the sheet of its own, [paper] on its
  /// side for a board whose columns fit one row of it and standing up for
  /// any other note — A4 unless another is picked (#1285). [drawn] are the
  /// pictures of the whiteboards it embeds, by the target as written.
  static ({String html, PdfPaper paper}) built(
    String text,
    String rel,
    ExportTreeWalk tree,
    String language,
    String linkExtension, {
    bool embedPictures = false,
    bool kanban = false,
    PaperSize paper = PaperSize.a4,
    Map<String, String> drawn = const <String, String>{},
  }) {
    final noteDir = p.dirname(rel);
    final title = pageTitle(text, rel);
    // The zip holds the subtree's other files beside the pages, so a link
    // to one of them is a link too; a note's own link wins over a file's.
    final files = fileLinks(text, noteDir, tree);
    final source = NoteHtmlSource(
      text: text,
      title: title,
      images: {
        ...embedPictures
            ? imageFileUrls(text, noteDir, tree)
            : imageUrls(text, noteDir, tree),
        ...drawn,
      },
      links: {...files.links, ...linkUrls(text, noteDir, tree, linkExtension)},
      anchors: {...files.anchors, ...linkAnchors(text, noteDir, tree)},
      kanban: kanban,
    );
    return pageOf(source, language, paper);
  }

  /// The whole page for [source], and the paper a printer must print it on
  /// (#1170): what every export that has its source ready builds its pages
  /// with, the zip's and a loose file's alike.
  static ({String html, PdfPaper paper}) pageOf(
    NoteHtmlSource source,
    String language,
    PaperSize paper,
  ) {
    final html = NoteHtml(source);
    final board = html.boardSheetOn(paper);
    return (
      html: htmlPage(
        title: source.title,
        body: html.body(),
        fontFaces: html.fontFaces,
        language: language,
        board: board,
        paper: paper,
      ),
      paper: kanbanPaper(board, paper),
    );
  }

  /// The title a page or a chapter carries: the note's frontmatter title,
  /// or its file's own name.
  static String pageTitle(String text, String rel) =>
      parseFrontmatter(text)?.title ?? p.basenameWithoutExtension(rel);

  /// The pictures [text] shows, by the target as written, as URLs relative
  /// to the page.
  static Map<String, String> imageUrls(
    String text,
    String noteDir,
    ExportTreeWalk tree,
  ) {
    final out = <String, String>{};
    for (final target in ExportSources.pictureTargets(text)) {
      final picture = fileIn(target, noteDir, tree.files);
      if (picture == null || isWhiteboardPath(picture)) continue;
      out[target] = url(noteDir, picture);
    }
    return out;
  }

  /// The pictures [text] shows, by the target as written, as `file:` URLs.
  ///
  /// A PDF page is printed from the export's scratch directory, where the
  /// pictures the zip holds are not: left relative, every one of them is a
  /// broken image. A `file:` URL points at the tree itself, and the engine
  /// fetches it — the page stays the note's size, where embedding a
  /// library's photos as base64 built one no phone could hold.
  static Map<String, String> imageFileUrls(
    String text,
    String noteDir,
    ExportTreeWalk tree,
  ) {
    final out = <String, String>{};
    for (final target in ExportSources.pictureTargets(text)) {
      final picture = fileIn(target, noteDir, tree.files);
      if (picture == null || isWhiteboardPath(picture)) continue;
      out[target] = Uri.file(p.join(tree.root, picture)).toString();
    }
    return out;
  }

  /// The note links [text] writes, by the target as written, as URLs
  /// relative to the page. A target outside the subtree is left out: it
  /// becomes highlighted text on the page. [extension] is what a note link
  /// points at — the page the zip holds, `.html` or `.pdf`.
  static Map<String, String> linkUrls(
    String text,
    String noteDir,
    ExportTreeWalk tree,
    String extension,
  ) {
    final out = <String, String>{};
    for (final link in parseLinks(text)) {
      switch (link) {
        case WikiLink(:final ref):
          final note = noteIn(ref.target, noteDir, tree);
          if (note != null) {
            out[ref.target] = url(noteDir, '${tree.names[note]}$extension');
          }
        case MarkdownLink(:final href):
          if (!href.toLowerCase().endsWith('.md')) continue;
          final note = noteIn(href, noteDir, tree);
          if (note != null) {
            out[href] = url(noteDir, '${tree.names[note]}$extension');
          }
      }
    }
    return out;
  }

  /// The links [text] writes to files of the subtree that are not notes —
  /// a PDF, a book, an attachment (#1278, #1279) — as URLs relative to the
  /// page, at the copy the zip holds beside it: `links` by the target as
  /// written, `anchors` the fragment a wikilink carries, kept as written
  /// (`#page=34` is the page a browser's PDF viewer opens on).
  ///
  /// A target outside the subtree, or one that names a note, is left out:
  /// a note is [linkUrls]'s, and a file the zip does not hold stays as the
  /// note wrote it.
  static ({Map<String, String> links, Map<String, String> anchors}) fileLinks(
    String text,
    String noteDir,
    ExportTreeWalk tree,
  ) {
    final links = <String, String>{};
    final anchors = <String, String>{};
    String? fileFor(String target) {
      final file = fileIn(target, noteDir, tree.files);
      return file == null || isNote(file) ? null : file;
    }

    for (final link in parseLinks(text)) {
      switch (link) {
        case WikiLink(:final ref):
          final file = fileFor(ref.target);
          if (file == null) continue;
          links[ref.target] = url(noteDir, file);
          final heading = ref.heading;
          if (heading != null) {
            anchors[ExportAnchors.keyOf(ref.target, heading)] = heading;
          }
        case MarkdownLink(:final href):
          final written = href.trim();
          if (LinkPaths.hasScheme(written) || written.startsWith('#')) {
            continue;
          }
          final read = LinkPaths.markdownTarget(written);
          if (read == null) continue;
          final file = fileFor(read.path);
          if (file == null) continue;
          final fragment = read.fragment;
          links[href] =
              '${url(noteDir, file)}${fragment == null ? '' : '#$fragment'}';
      }
    }
    return (links: links, anchors: anchors);
  }

  /// The ids the links of [text] with a `#` in their heading land on, read
  /// from the notes they point at ([ExportAnchors]).
  static Map<String, String> linkAnchors(
    String text,
    String noteDir,
    ExportTreeWalk tree,
  ) => ExportAnchors.of(text, (target) {
    final note = noteIn(target, noteDir, tree);
    return note == null ? null : readNote(p.join(tree.root, note));
  });

  /// The file [target] names inside the tree, from [noteDir]: the subtree
  /// root first, then the note's own folder, then a unique file name — the
  /// read view's own order, over the tree instead of the index. The name
  /// matches case-insensitively when exactly one file answers, as a note
  /// target does (E7).
  static String? fileIn(String target, String noteDir, Set<String> files) {
    var clean = target.trim().replaceAll(r'\', '/');
    while (clean.startsWith('./')) {
      clean = clean.substring(2);
    }
    if (clean.isEmpty) return null;
    if (files.contains(clean)) return clean;
    final beside = p.posix.normalize(p.posix.join(noteDir, clean));
    if (files.contains(beside)) return beside;
    if (clean.contains('%')) {
      try {
        final decoded = Uri.decodeFull(clean);
        if (decoded != clean) return fileIn(decoded, noteDir, files);
      } on FormatException {
        // A stray `%` is taken as written.
      }
    }
    final base = p.posix.basename(clean);
    final matches = [
      for (final file in files)
        if (p.posix.basename(file) == base) file,
    ];
    if (matches.length == 1) return matches.single;
    if (matches.isEmpty) {
      final lower = base.toLowerCase();
      final caseless = [
        for (final file in files)
          if (p.posix.basename(file).toLowerCase() == lower) file,
      ];
      if (caseless.length == 1) return caseless.single;
    }
    return null;
  }

  /// The note [target] names inside the tree: an exact path first (with
  /// `.md`), then the note's own folder, then a unique stem, then the stem
  /// under the target's own folder — the index's own order.
  static String? noteIn(String target, String noteDir, ExportTreeWalk tree) {
    var clean = target.trim().replaceAll(r'\', '/');
    while (clean.startsWith('./')) {
      clean = clean.substring(2);
    }
    if (clean.isEmpty) return null;
    var lower = clean.toLowerCase();
    if (!lower.endsWith('.md')) lower = '$lower.md';
    final atRoot = tree.notes[lower];
    if (atRoot != null) return atRoot;
    final beside = tree.notes[p.posix.join(noteDir, lower)];
    if (beside != null) return beside;
    final stem = p.withoutExtension(p.posix.basename(lower));
    final candidates = tree.stems[stem] ?? const <String>[];
    if (candidates.length == 1) return candidates.single;
    final prefix = p.posix.dirname(lower);
    if (candidates.isEmpty || prefix == '.') return null;
    final filtered = [
      for (final candidate in candidates)
        if (p.posix.dirname(candidate.toLowerCase()) == prefix) candidate,
    ];
    return filtered.length == 1 ? filtered.single : null;
  }

  /// Where [target] sits, from the page in [fromDir] (both tree-relative):
  /// a URL a browser reads, one path segment at a time.
  ///
  /// `Uri.encodeFull` would leave `#` and `?` alone — they are URI
  /// delimiters, not path characters — so a picture named `a#b.png` would
  /// export as a fragment of a path that does not exist.
  static String url(String fromDir, String target) {
    final relative = fromDir.isEmpty || fromDir == '.'
        ? target
        : p.posix.relative(target, from: fromDir);
    return relative.split('/').map(Uri.encodeComponent).join('/');
  }
}

/// [rel] without its Markdown extension: the page beside the note.
String _stem(String rel) => p.withoutExtension(rel);
