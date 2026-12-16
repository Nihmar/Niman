// Writing a book back (#1533): one chapter replaced in a book of tens to
// hundreds of megabytes, every other record copied as it is, a chunk at a
// time. The study's prototype did a 300 MB book in 1.1 s on a Windows PC;
// the bar sits above that. The book is generated in a temp folder and
// removed afterwards.
//
// Every run holds the patch to ten times the bar, a backstop the hardware
// cannot fail; NIMAN_PERF=1 to the bar itself, and the 300 MB book. The
// default book is small enough not to burden CI.
//
// NIMAN_PERF_BIG=1 adds a zip past 2^31 bytes, whose records after the big
// one sit at offsets a signed 32-bit number cannot hold (2.5 GB), and a zip
// that fills what the 32-bit offsets hold, whose result does not fit (4 GB).
//
// Printing the measure is the point of a perf test.
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart' show getCrc32;
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/edit/epub_edit_verify.dart';
import 'package:niman/src/epub/edit/zip_entry_read.dart';
import 'package:niman/src/epub/edit/zip_layout.dart';
import 'package:niman/src/epub/edit/zip_patch.dart';
import 'package:niman/src/epub/edit/zip_unsupported.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_zip.dart';
import '../fakes/zip_builder.dart';

const int _mebi = 1 << 20;

/// A zip written a record at a time, so that a book of hundreds of
/// megabytes is never held whole.
final class _BookWriter {
  new(String path) : _file = File(path).openSync(mode: FileMode.write);

  final RandomAccessFile _file;
  final BytesBuilder _rows = BytesBuilder();
  int _count = 0;

  /// A small entry, [deflate]d or stored.
  void add(String name, List<int> content, {bool deflate = true}) {
    final data = deflate ? rawDeflate(content) : Uint8List.fromList(content);
    _record(name, data, getCrc32(content), content.length, deflate ? 8 : 0, () {
      _file.writeFromSync(data);
    });
  }

  /// A stored entry of [blocks] copies of [block].
  void addBlocks(String name, Uint8List block, int blocks, int crc) {
    _record(name, block, crc, block.length * blocks, 0, () {
      for (var i = 0; i < blocks; i++) {
        _file.writeFromSync(block);
      }
    });
  }

  /// A stored entry of [size] bytes nothing is written for: a hole in the
  /// file, whose CRC is not the content's.
  void addHole(String name, int size) {
    _record(name, Uint8List(0), 0, size, 0, () {
      _file.setPositionSync(_file.positionSync() + size);
    });
  }

  void _record(
    String name,
    List<int> sample,
    int crc,
    int size,
    int method,
    void Function() write,
  ) {
    final nameBytes = utf8.encode(name);
    final offset = _file.positionSync();
    final stored = method == 0 ? size : sample.length;
    final header = ByteData(30)
      ..setUint32(0, 0x04034b50, Endian.little)
      ..setUint16(4, 20, Endian.little)
      ..setUint16(8, method, Endian.little)
      ..setUint32(14, crc, Endian.little)
      ..setUint32(18, stored, Endian.little)
      ..setUint32(22, size, Endian.little)
      ..setUint16(26, nameBytes.length, Endian.little);
    _file
      ..writeFromSync(header.buffer.asUint8List())
      ..writeFromSync(nameBytes);
    write();
    final row = ByteData(46)
      ..setUint32(0, 0x02014b50, Endian.little)
      ..setUint16(4, 20, Endian.little)
      ..setUint16(6, 20, Endian.little)
      ..setUint16(10, method, Endian.little)
      ..setUint32(16, crc, Endian.little)
      ..setUint32(20, stored, Endian.little)
      ..setUint32(24, size, Endian.little)
      ..setUint16(28, nameBytes.length, Endian.little)
      ..setUint32(42, offset, Endian.little);
    _rows
      ..add(row.buffer.asUint8List())
      ..add(nameBytes);
    _count++;
  }

  void close() {
    final at = _file.positionSync();
    final directory = _rows.toBytes();
    final end = ByteData(22)
      ..setUint32(0, 0x06054b50, Endian.little)
      ..setUint16(8, _count, Endian.little)
      ..setUint16(10, _count, Endian.little)
      ..setUint32(12, directory.length, Endian.little)
      ..setUint32(16, at, Endian.little);
    _file
      ..writeFromSync(directory)
      ..writeFromSync(end.buffer.asUint8List())
      ..closeSync();
  }
}

/// Writes a book to `path`: chapters, then [pictures] stored pictures of
/// [pictureMebi] MiB each, then the package's other files.
void _writeBook(
  String path, {
  required int pictures,
  required int pictureMebi,
}) {
  final parts = epubParts(
    chapters: {
      for (var i = 0; i < 200; i++)
        'c$i.xhtml': '<h1>Chapter $i</h1>${'<p>Some text of it.</p>' * 40}',
    },
  );
  final writer = _BookWriter(path);
  for (final part in parts) {
    if (part.name == 'OEBPS/picture.png') continue;
    writer.add(part.name, part.content, deflate: part.deflate);
  }
  final block = Uint8List(_mebi);
  for (var i = 0; i < block.length; i++) {
    block[i] = (i * 31 + (i >> 8)) & 0xFF;
  }
  final crc = _repeatedCrc(block, pictureMebi);
  for (var i = 0; i < pictures; i++) {
    writer.addBlocks('OEBPS/images/p$i.png', block, pictureMebi, crc);
  }
  writer
    ..add('OEBPS/zz-last.xhtml', utf8.encode(chapterXhtml('<p>end</p>')))
    ..close();
}

int _repeatedCrc(Uint8List block, int times) {
  var crc = 0;
  for (var i = 0; i < times; i++) {
    crc = getCrc32(block, crc);
  }
  return crc;
}

void main() {
  final measured = Platform.environment['NIMAN_PERF'] == '1';
  final big = Platform.environment['NIMAN_PERF_BIG'] == '1';
  const bar = 1500;
  const manyBar = 1500;
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('niman_zip_perf_'));
  tearDown(() => tmp.deleteSync(recursive: true));

  final mebi = measured ? 300 : 48;

  test('one chapter of a book of $mebi MB is written back in its bar', () {
    final book = p.join(tmp.path, 'big.epub');
    final pictureMebi = mebi ~/ 12;
    _writeBook(book, pictures: 12, pictureMebi: pictureMebi);
    final size = File(book).lengthSync();
    final replacement = Uint8List.fromList(
      utf8.encode(chapterXhtml('<p>Changed.</p>')),
    );
    final out = p.join(tmp.path, 'out.epub');

    var best = 1 << 62;
    var rss = 0;
    for (var round = 0; round < 3; round++) {
      final before = ProcessInfo.currentRss;
      final watch = Stopwatch()..start();
      patchZip(book, {'OEBPS/c100.xhtml': replacement}, out);
      if (watch.elapsedMilliseconds < best) best = watch.elapsedMilliseconds;
      rss = ProcessInfo.currentRss - before;
    }
    final check = Stopwatch()..start();
    verifyPatchedZip(book, out, {'OEBPS/c100.xhtml': replacement});
    final checked = check.elapsedMilliseconds;
    expect(File(out).lengthSync(), lessThan(size));
    print(
      '${size >> 20} MB, 200 chapters, 12 pictures: patch $best ms, check '
      '$checked ms, resident +${rss >> 20} MB '
      '(bar $bar ms${measured ? '' : ', held to ten times it'})',
    );
    expect(best, lessThan(measured ? bar : bar * 10));
    // A chunk at a time: the book is never held whole.
    expect(rss, lessThan(size ~/ 2));
  });

  test('a book of 20000 files is written back in its bar', () {
    final book = p.join(tmp.path, 'many.epub');
    final writer = _BookWriter(book);
    for (final part in epubParts()) {
      if (part.name == 'OEBPS/picture.png') continue;
      writer.add(part.name, part.content, deflate: part.deflate);
    }
    for (var i = 0; i < 20000; i++) {
      writer.add('OEBPS/f/$i.xhtml', utf8.encode(chapterXhtml('<p>$i</p>')));
    }
    writer.close();
    final replacement = Uint8List.fromList(
      utf8.encode(chapterXhtml('<p>Changed.</p>')),
    );
    final out = p.join(tmp.path, 'out.epub');
    final watch = Stopwatch()..start();
    patchZip(book, {'OEBPS/f/10000.xhtml': replacement}, out);
    final patched = watch.elapsedMilliseconds;
    watch.reset();
    verifyPatchedZip(book, out, {'OEBPS/f/10000.xhtml': replacement});
    print(
      '20000 files: patch $patched ms, check ${watch.elapsedMilliseconds} ms '
      '(bar $manyBar ms${measured ? '' : ', held to ten times it'})',
    );
    expect(patched, lessThan(measured ? manyBar : manyBar * 10));
  });

  test(
    'a zip past 2^31 bytes: records after it keep their offsets right',
    () {
      final book = p.join(tmp.path, 'huge.epub');
      final writer = _BookWriter(book);
      for (final part in epubParts()) {
        if (part.name == 'OEBPS/picture.png') continue;
        writer.add(part.name, part.content, deflate: part.deflate);
      }
      writer
        ..addHole('OEBPS/hole.bin', 2300 * _mebi)
        ..add('OEBPS/after.xhtml', utf8.encode(chapterXhtml('<p>after</p>')))
        ..close();
      final out = p.join(tmp.path, 'out.epub');
      final replacement = Uint8List.fromList(
        utf8.encode(chapterXhtml('<p>replaced after</p>')),
      );
      final watch = Stopwatch()..start();
      patchZip(book, {'OEBPS/after.xhtml': replacement}, out);
      print(
        '${File(out).lengthSync() >> 20} MB patched in '
        '${watch.elapsedMilliseconds} ms',
      );
      verifyPatchedZip(book, out, {'OEBPS/after.xhtml': replacement});
      final file = File(out).openSync();
      try {
        final layout = ZipLayout.read(file);
        final entry = layout.named('OEBPS/after.xhtml')!;
        expect(entry.localOffset, greaterThan(1 << 31));
        expect(readZipEntry(file, layout, entry, limit: 1 << 20), replacement);
      } finally {
        file.closeSync();
      }
      expect(File(out).lengthSync(), greaterThan(1 << 31));
    },
    skip: big ? null : 'NIMAN_PERF_BIG=1 writes 2.5 GB',
    timeout: const Timeout(Duration(minutes: 10)),
  );

  test('a result past 4 GiB is refused, not written wrong', () {
    // A zip that fills what the 32-bit offsets hold, and a replacement that
    // does not fit in what is left.
    final book = p.join(tmp.path, 'wide.epub');
    final writer = _BookWriter(book);
    for (final part in epubParts()) {
      if (part.name == 'OEBPS/picture.png') continue;
      writer.add(part.name, part.content, deflate: part.deflate);
    }
    writer
      ..addHole('OEBPS/hole.bin', 0xFFFFFFFE - 3000 - 2 * _mebi)
      ..add('OEBPS/after.xhtml', utf8.encode(chapterXhtml('<p>after</p>')))
      ..close();
    final out = p.join(tmp.path, 'out.epub');
    var seed = 12345;
    final noise = Uint8List.fromList([
      for (var i = 0; i < 4 * _mebi; i++)
        (seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF) >> 16 & 0xFF,
    ]);
    expect(
      () => patchZip(book, {'OEBPS/after.xhtml': noise}, out),
      throwsA(
        isA<ZipUnsupported>().having((e) => e.problem, 'p', ZipProblem.zip64),
      ),
    );
  }, skip: big ? null : 'NIMAN_PERF_BIG=1 writes 4 GB');
}
