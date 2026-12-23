/// What changing a book's contents list changes in its zip: the documents
/// the list is in, and an `id` in a chapter where an entry needs one.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive_io.dart' show InputFileStream;
import 'package:crypto/crypto.dart';
import 'package:niman/src/epub/contents/chapter_anchors.dart';
import 'package:niman/src/epub/contents/contents_blank.dart';
import 'package:niman/src/epub/contents/contents_documents.dart';
import 'package:niman/src/epub/contents/contents_entry.dart';
import 'package:niman/src/epub/contents/contents_lists.dart';
import 'package:niman/src/epub/contents/contents_markup.dart';
import 'package:niman/src/epub/contents/contents_node.dart';
import 'package:niman/src/epub/contents/contents_tree.dart';
import 'package:niman/src/epub/contents/nav_writer.dart';
import 'package:niman/src/epub/contents/ncx_writer.dart';
import 'package:niman/src/epub/edit/epub_edit_verify.dart';
import 'package:niman/src/epub/edit/epub_save_failure.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/epub_text_bytes.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_plan.dart';

/// Plans the book at [path], whose contents list was the one [digest] tells
/// when it was read, having [now], as changed [at]. Synchronous, for an
/// isolate.
///
/// Throws an [EpubRefused] when the book is damaged, a `ContentsDamaged` when
/// its list cannot be edited in place, an [EpubChangedOnDisk] when it is not
/// the one that was read, and an [EpubSaveUnverified] when the new one would
/// not read back as asked.
EpubRewritePlan planEpubContents(
  String path,
  String digest,
  List<ContentsEntry> now,
  DateTime at,
) {
  if (now.isEmpty || !nestsWell(now)) {
    throw ArgumentError.value(now, 'now', 'not a list a book can have');
  }
  final input = InputFileStream(path);
  try {
    return _plan(path, EpubArchive.open(input), digest, now, at);
  } finally {
    input.closeSync();
  }
}

EpubRewritePlan _plan(
  String path,
  EpubArchive archive,
  String digest,
  List<ContentsEntry> now,
  DateTime at,
) {
  final documents = ContentsDocuments.of(archive);
  if (documents.digest != digest) throw EpubChangedOnDisk(path);
  final package = documents.package;
  final marks = _marked(path, archive, now);
  final nodes = contentsNodes(
    now,
    anchor: (place) => marks.fragments[(place.file, place.line)] ?? '',
    first: package.spine.firstOrNull ?? '',
  );

  final replaced = {...marks.replaced};
  final added = <String, Uint8List>{};
  var nav = documents.nav;
  var ncx = documents.ncx;
  if (nav != null || ncx != null) {
    if (nav != null) {
      if (writtenNav(nav, nodes) case final now?) replaced[nav.path] = now;
    }
    if (ncx != null) {
      if (writtenNcx(ncx, nodes) case final now?) replaced[ncx.path] = now;
    }
  } else if (package.isEpub3) {
    // One the package lists and the zip lacks is put where it should be.
    final listed = package.nav;
    final place = listed ?? package.freePath('nav', '.xhtml', archive.names);
    nav = NavMarkup.read(
      place,
      blankNav(title: package.title, language: package.language),
    );
    added[place] = writtenNav(nav, nodes)!;
    if (listed == null) package.addNav(place);
  } else {
    final listed = package.ncx;
    final place = listed ?? package.freePath('toc', '.ncx', archive.names);
    ncx = NcxMarkup.read(
      place,
      blankNcx(
        title: package.title,
        identifier: package.identifier,
        language: package.language,
      ),
    );
    added[place] = writtenNcx(ncx, nodes)!;
    if (listed == null) package.addNcx(place);
  }
  if (replaced.isEmpty && added.isEmpty) {
    return const EpubRewritePlan(replaced: {});
  }
  package.setModified(at);
  final opf = package.written;
  if (opf != null || replaced.isEmpty) {
    replaced[package.path] = opf ?? archive.bytes(package.path)!;
  }

  final asked = <String, List<EpubTocEntry>>{
    if (nav != null) nav.path: ContentsNode.listed(nodes, ncx: false),
    if (ncx != null) ncx.path: ContentsNode.listed(nodes, ncx: true),
  };
  for (final MapEntry(key: file, value: entries) in asked.entries) {
    final bytes = added[file] ?? replaced[file] ?? archive.bytes(file)!;
    _mustSay(file, decodeEpubText(bytes), entries, isNav: file == nav?.path);
  }
  return EpubRewritePlan(
    replaced: replaced,
    added: added,
    verify: _verifier(asked, nav?.path, marks.chapters),
  );
}

/// What a marked chapter has to read as: its text, and the line of each new
/// `id`.
typedef _MarkedChapter = ({String text, Map<String, int> ids});

typedef _Marks = ({
  Map<(String, int), String> fragments,
  Map<String, Uint8List> replaced,
  Map<String, _MarkedChapter> chapters,
});

/// The places of [entries] that have no `id` yet, given one.
_Marks _marked(String path, EpubArchive archive, List<ContentsEntry> entries) {
  final wanted = <String, List<ContentsPlace>>{};
  for (final entry in entries) {
    if (entry.place case final place?) {
      (wanted[place.file] ??= []).add(place);
    }
  }
  final fragments = <(String, int), String>{};
  final replaced = <String, Uint8List>{};
  final chapters = <String, _MarkedChapter>{};
  for (final MapEntry(key: file, value: places) in wanted.entries) {
    final chapter = ChapterAnchors.of(archive, file);
    final lines = chapter?.source.document.lines ?? const <String>[];
    if (chapter == null ||
        places.any((p) => p.line >= lines.length || lines[p.line] != p.text)) {
      throw EpubChangedOnDisk(path);
    }
    final marked = chapter.marked([for (final place in places) place.line]);
    for (final (file: _, :line, text: _) in places) {
      final fragment = chapter.fragmentAt(line) ?? marked.ids[line];
      if (fragment == null) {
        throw EpubSaveUnverified('nothing at line $line of "$file" has an id');
      }
      fragments[(file, line)] = fragment;
    }
    if (marked.ids.isEmpty) continue;
    replaced[file] = marked.bytes;
    chapters[file] = (
      text: _digestOf(chapter.source.markdown),
      ids: {
        for (final MapEntry(key: line, value: id) in marked.ids.entries)
          id: line,
      },
    );
  }
  return (fragments: fragments, replaced: replaced, chapters: chapters);
}

String _digestOf(String text) => '${sha1.convert(utf8.encode(text))}';

/// The check of the written book: that it reads as one, that its list says
/// what was [asked] in every document, and that the [chapters] given an `id`
/// have the text they had. A function of its own: the closure goes to an
/// isolate.
EpubVerifier _verifier(
  Map<String, List<EpubTocEntry>> asked,
  String? nav,
  Map<String, _MarkedChapter> chapters,
) => (patched, replaced) {
  verifyEpubReads(patched, replaced);
  final input = InputFileStream(patched);
  try {
    final archive = EpubArchive.open(input);
    for (final MapEntry(key: file, value: entries) in asked.entries) {
      _mustSay(file, archive.text(file) ?? '', entries, isNav: file == nav);
    }
    for (final MapEntry(key: file, value: was) in chapters.entries) {
      final source = ChapterAnchors.of(archive, file)?.source;
      if (source == null || _digestOf(source.markdown) != was.text) {
        throw EpubSaveUnverified('the text of "$file" is not as it was');
      }
      for (final MapEntry(key: id, value: line) in was.ids.entries) {
        if (source.anchors[id] != line) {
          throw EpubSaveUnverified('"$id" of "$file" is not where it should');
        }
      }
    }
  } finally {
    input.closeSync();
  }
};

/// Throws an [EpubSaveUnverified] unless the reader reads [entries] in
/// [text], the document [file].
void _mustSay(
  String file,
  String text,
  List<EpubTocEntry> entries, {
  required bool isNav,
}) {
  final read = isNav ? navContents(text, file) : ncxContents(text, file);
  if (read.length != entries.length) {
    throw EpubSaveUnverified(
      '"$file" lists ${read.length} entries, not ${entries.length}',
    );
  }
  for (final (index, entry) in entries.indexed) {
    final now = read[index];
    if (now.title != entry.title ||
        now.depth != entry.depth ||
        !sameTarget(
          (file: now.file, fragment: now.fragment),
          (file: entry.file, fragment: entry.fragment),
        )) {
      throw EpubSaveUnverified('entry $index of "$file" is $now, not $entry');
    }
  }
}
