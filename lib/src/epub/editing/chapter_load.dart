/// A chapter of a book read to be edited (#1535), off the UI isolate: the
/// chapter's Markdown, which of its blocks cannot be edited and why, and its
/// pictures extracted where the editor can show them.
library;

import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:niman/src/core/disk_stamp.dart';
import 'package:niman/src/core/percent.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/edit/chapter_source.dart';
import 'package:niman/src/epub/edit/zip_entry_read.dart';
import 'package:niman/src/epub/edit/zip_layout.dart';
import 'package:niman/src/epub/epub_archive.dart' show epubMaxTextBytes;
import 'package:niman/src/epub/epub_document.dart' show pictureDirOf;
import 'package:niman/src/epub/epub_picture_cache.dart';
import 'package:path/path.dart' as p;

/// The most a picture the editor shows may weigh.
const int _maxPictureBytes = 64 << 20;

/// A chapter, as the editor opens it. Plain data: it crosses isolates.
final class ChapterToEdit {
  /// A chapter read.
  const new({
    required this.file,
    required this.markdown,
    required this.blocks,
    required this.lock,
    required this.pictures,
    required this.stamp,
  });

  /// The chapter's path in the book's zip.
  final String file;

  /// The chapter as Markdown, as the book has it.
  final String markdown;

  /// Its blocks, each with whether it can be edited.
  final List<ChapterBlock> blocks;

  /// Why no block can be edited; null when some can.
  final ChapterLock? lock;

  /// Where each picture the Markdown names is on disk, by the target the
  /// Markdown writes.
  final Map<String, String> pictures;

  /// The book as it was when the chapter was read.
  final DiskStamp stamp;
}

/// What came of reading a chapter.
sealed class ChapterLoad {
  const new();
}

/// The chapter was read.
final class ChapterLoaded extends ChapterLoad {
  /// The chapter.
  const new(this.chapter);

  /// What was read.
  final ChapterToEdit chapter;
}

/// The book is not the file the caller expected: it changed on disk.
final class ChapterBookChanged extends ChapterLoad {
  /// A changed book.
  const new();
}

/// The chapter could not be read.
final class ChapterUnreadable extends ChapterLoad {
  /// Why not.
  const new(this.detail);

  /// What, for the log.
  final String detail;
}

/// Reads [file] of the book at [path] for editing, on an isolate.
///
/// [expected] is the stamp the caller knows the book by: a book that is not
/// that file any more is [ChapterBookChanged]. The pictures go to the book's
/// folder of [cacheDir].
Future<ChapterLoad> loadChapterToEdit({
  required String path,
  required String file,
  required String cacheDir,
  DiskStamp? expected,
}) => runApart(
  () => loadChapterToEditNow(
    path: path,
    file: file,
    cacheDir: cacheDir,
    expected: expected,
  ),
);

/// [loadChapterToEdit], here: synchronous, for an isolate.
ChapterLoad loadChapterToEditNow({
  required String path,
  required String file,
  required String cacheDir,
  DiskStamp? expected,
}) {
  final before = DiskStamp.of(path);
  if (before == null) return const ChapterUnreadable('the book is gone');
  if (expected != null && !expected.sameAs(before)) {
    return const ChapterBookChanged();
  }
  RandomAccessFile? input;
  try {
    input = File(path).openSync();
    final layout = ZipLayout.read(input);
    final source = readChapterSource(input, layout, file);
    if (source == null) return ChapterUnreadable('no $file in the book');
    final pictures = _extract(
      input,
      layout,
      source.markdown,
      chapterPictureResolver(layout, file),
      pictureDirOf(path, cacheDir),
    );
    final after = DiskStamp.of(path);
    if (after == null || !before.sameAs(after)) {
      return const ChapterBookChanged();
    }
    final stamp = before.isAmbiguous
        ? before.withDigest(_digestOf(path))
        : before;
    return ChapterLoaded(
      ChapterToEdit(
        file: file,
        markdown: source.markdown,
        blocks: source.blocks,
        lock: source.lock,
        pictures: pictures,
        stamp: stamp,
      ),
    );
  } on Object catch (error) {
    return ChapterUnreadable('$error');
  } finally {
    input?.closeSync();
  }
}

/// The chapter [file] of the book open at [input], ready to be edited; null
/// when the book has none of that name.
EpubChapterSource? readChapterSource(
  RandomAccessFile input,
  ZipLayout layout,
  String file,
) {
  final entry = layout.named(file);
  if (entry == null) return null;
  final resolve = chapterPictureResolver(layout, file);
  return EpubChapterSource.read(
    fileName: file,
    bytes: readZipEntry(input, layout, entry, limit: epubMaxTextBytes),
    pictureInBook: (src) => resolve(src) != null,
  );
}

String _digestOf(String path) {
  final sink = _Sink();
  final input = sha256.startChunkedConversion(sink);
  final file = File(path).openSync();
  try {
    final buffer = List<int>.filled(1 << 20, 0);
    for (;;) {
      final got = file.readIntoSync(buffer);
      if (got <= 0) break;
      input.addSlice(buffer, 0, got, false);
    }
  } finally {
    file.closeSync();
  }
  input.close();
  return sink.value.toString();
}

final class _Sink implements Sink<Digest> {
  late Digest value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}

/// `![alt](<target>)`, the way the editor's Markdown writes a picture.
final RegExp _picture = RegExp(r'!\[[^\]]*\]\(<((?:[^>\\]|\\.)*)>\)');

/// Writes the pictures [markdown] names under [dir], each once, and says
/// where each is by the target the Markdown writes.
Map<String, String> _extract(
  RandomAccessFile input,
  ZipLayout layout,
  String markdown,
  String? Function(String src) resolve,
  String dir,
) {
  final out = <String, String>{};
  Directory? made;
  for (final match in _picture.allMatches(markdown)) {
    final target = match[1]!;
    if (out.containsKey(target)) continue;
    final src = target.replaceAllMapped(RegExp(r'\\(.)'), (m) => m[1]!);
    final name = resolve(src);
    final entry = name == null ? null : layout.named(name);
    if (name == null || entry == null) continue;
    made ??= Directory(dir)..createSync(recursive: true);
    final key = sha1.convert(name.codeUnits).toString();
    final stored = File(
      p.join(dir, 'e-$key${p.extension(name).toLowerCase()}'),
    );
    if (!stored.existsSync()) {
      try {
        writePictureWhole(
          stored,
          readZipEntry(input, layout, entry, limit: _maxPictureBytes),
        );
      } on Object {
        continue;
      }
    }
    out[target] = stored.path;
  }
  return out;
}

/// Which file of the zip a picture of the chapter [file] names by its `src`,
/// or null when the book has none.
String? Function(String src) chapterPictureResolver(
  ZipLayout layout,
  String file,
) {
  final dir = p.posix.dirname(file);
  return (src) {
    final decoded = percentDecoded(src.split('#').first);
    if (decoded.isEmpty) return null;
    final joined = dir == '.' || dir.isEmpty
        ? decoded
        : p.posix.join(dir, decoded);
    final name = p.posix.normalize(joined);
    return layout.named(name) == null ? null : name;
  };
}
