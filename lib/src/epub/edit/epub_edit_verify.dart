/// The check a written book passes before it takes the old one's place: it
/// is the old book with the changes and nothing else.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart' show InputFileStream;
import 'package:niman/src/epub/edit/epub_save_failure.dart';
import 'package:niman/src/epub/edit/zip_entry.dart';
import 'package:niman/src/epub/edit/zip_entry_read.dart';
import 'package:niman/src/epub/edit/zip_layout.dart';
import 'package:niman/src/epub/edit/zip_local.dart';
import 'package:niman/src/epub/edit/zip_unsupported.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/epub_text_bytes.dart';
import 'package:xml/xml.dart';

/// Opens the written book at [patched] as a book, whose entries named in
/// [replaced], the added ones among them, hold what they map to. Throws
/// whatever says it does not.
///
/// A function with no state, so that a caller can pass its own to
/// `saveEpubEdits`; it runs in the save's isolate.
typedef EpubVerifier = void Function(
  String patched,
  Map<String, Uint8List> replaced,
);

const int _chunk = 1 << 20;

/// The extensions of files that are XML, and must stay well-formed.
const Set<String> _xmlExtensions = {'.xhtml', '.opf', '.ncx', '.xml'};

/// Holds the zip at [patched] to the one at [original]: every entry that was
/// not replaced is the same bytes from its header to its descriptor and its
/// directory row differs only in where the record is; every replaced entry
/// reads back as what it was given; the entries of [removed] are gone, those
/// of [added] are the last and hold what they were given; the end of the zip,
/// its comment too, is the same. Throws [EpubSaveUnverified].
void verifyPatchedZip(
  String original,
  String patched,
  Map<String, Uint8List> replacements, {
  Map<String, Uint8List> added = const {},
  Set<String> removed = const {},
}) {
  final before = File(original).openSync();
  final after = File(patched).openSync();
  try {
    _verify(before, after, replacements, added, removed);
  } on ZipUnsupported catch (error) {
    throw EpubSaveUnverified('the written zip is not sound: ${error.detail}');
  } finally {
    after.closeSync();
    before.closeSync();
  }
}

void _verify(
  RandomAccessFile before,
  RandomAccessFile after,
  Map<String, Uint8List> replacements,
  Map<String, Uint8List> added,
  Set<String> removed,
) {
  final a = ZipLayout.read(before);
  final b = ZipLayout.read(after);
  void sameOrder(List<ZipEntry> was, List<ZipEntry> now) {
    final expected = [
      for (final entry in was)
        if (!removed.contains(entry.name)) entry.name,
      ...added.keys,
    ];
    if (expected.length != now.length) {
      throw const EpubSaveUnverified('the number of entries is not as asked');
    }
    for (final (i, name) in expected.indexed) {
      if (name != now[i].name) {
        throw EpubSaveUnverified('"$name" is not where it should be');
      }
    }
  }

  sameOrder(a.entries, b.entries);
  sameOrder(a.byPlace, b.byPlace);
  final buffer = Uint8List(_chunk);
  final other = Uint8List(_chunk);
  var j = 0;
  for (final (i, entry) in a.byPlace.indexed) {
    if (removed.contains(entry.name)) continue;
    final at = j++;
    final now = b.byPlace[at];
    final changed = replacements.containsKey(entry.name);
    _sameRow(a, b, entry, now, changed);
    if (changed) {
      _replaced(before, after, a, b, i, at, replacements[entry.name]!);
    } else {
      _sameBytes(
        before,
        after,
        (entry.localOffset, a.recordEnd(i)),
        (now.localOffset, b.recordEnd(at)),
        buffer,
        other,
        entry.name,
      );
    }
  }
  for (final MapEntry(key: name, value: content) in added.entries) {
    final read = readZipEntry(after, b, b.named(name)!, limit: content.length);
    if (!_equal(read, content)) {
      throw EpubSaveUnverified('"$name" does not read back as given');
    }
  }
  _sameEnd(
    before,
    after,
    a,
    b,
    sameDirectory: added.isEmpty && removed.isEmpty,
  );
}

/// The directory row of [was] and of [now] are the same bytes, but the
/// offset of the record and, for a replaced entry, what the content sets.
void _sameRow(
  ZipLayout a,
  ZipLayout b,
  ZipEntry was,
  ZipEntry now,
  bool changed,
) {
  if (was.length != now.length) {
    throw EpubSaveUnverified('the row of "${was.name}" changed its length');
  }
  final old = Uint8List.fromList(
    a.directory.sublist(was.at, was.at + was.length),
  );
  final row = Uint8List.fromList(
    b.directory.sublist(now.at, now.at + now.length),
  );
  for (final copy in [old, row]) {
    copy.fillRange(42, 46, 0);
    if (changed) {
      // Version needed, flags, method, CRC and the two sizes.
      copy
        ..fillRange(6, 12, 0)
        ..fillRange(16, 28, 0);
    }
  }
  for (var i = 0; i < old.length; i++) {
    if (old[i] != row[i]) {
      throw EpubSaveUnverified('the row of "${was.name}" differs at byte $i');
    }
  }
}

/// A replaced entry holds what it was given, with a header that says so,
/// and the bytes after its data are what they were.
void _replaced(
  RandomAccessFile before,
  RandomAccessFile after,
  ZipLayout a,
  ZipLayout b,
  int index,
  int newIndex,
  Uint8List content,
) {
  final was = a.byPlace[index];
  final now = b.byPlace[newIndex];
  final read = readZipEntry(after, b, now, limit: content.length);
  if (!_equal(read, content)) {
    throw EpubSaveUnverified('"${was.name}" does not read back as given');
  }
  _stillXml(before, a, was, content);
  final oldLocal = ZipLocal.read(
    before,
    was,
    _nameBytes(a, was),
    a.recordEnd(index),
  );
  final newLocal = ZipLocal.read(
    after,
    now,
    _nameBytes(b, now),
    b.recordEnd(newIndex),
  );
  if (newLocal.hasDescriptor) {
    throw EpubSaveUnverified('"${was.name}" still has a data descriptor');
  }
  final tail = (
    oldLocal.dataEnd(was) +
        oldLocal.descriptorLength(before, was, a.recordEnd(index)),
    a.recordEnd(index),
  );
  _sameBytes(
    before,
    after,
    tail,
    (newLocal.dataEnd(now), b.recordEnd(newIndex)),
    Uint8List(1 << 16),
    Uint8List(1 << 16),
    was.name,
  );
}

/// A replaced XML file is well-formed, unless it was not to begin with.
void _stillXml(
  RandomAccessFile before,
  ZipLayout a,
  ZipEntry was,
  Uint8List content,
) {
  final lower = was.name.toLowerCase();
  if (!_xmlExtensions.any(lower.endsWith)) return;
  bool wellFormed(Uint8List bytes) {
    try {
      XmlDocument.parse(decodeEpubText(bytes));
      return true;
    } on XmlException {
      return false;
    }
  }

  if (wellFormed(content)) return;
  final old = readZipEntry(before, a, was, limit: epubMaxTextBytes);
  if (wellFormed(old)) {
    throw EpubSaveUnverified('"${was.name}" is not XML any more');
  }
}

Uint8List _nameBytes(ZipLayout layout, ZipEntry entry) => Uint8List.sublistView(
  layout.directory,
  entry.at + zipRowFixed,
  entry.at + zipRowFixed + entry.nameLength,
);

/// What follows the directory, but for where the directory starts and, unless
/// it is the [sameDirectory], how many rows and bytes it has.
void _sameEnd(
  RandomAccessFile before,
  RandomAccessFile after,
  ZipLayout a,
  ZipLayout b, {
  required bool sameDirectory,
}) {
  final one = readExactly(before, a.directoryEnd, a.length - a.directoryEnd);
  final two = readExactly(after, b.directoryEnd, b.length - b.directoryEnd);
  if (one.length != two.length) {
    throw const EpubSaveUnverified('the end of the zip changed its length');
  }
  final record = a.endAt - a.directoryEnd;
  final from = record + (sameDirectory ? 16 : 8);
  for (var i = 0; i < one.length; i++) {
    if ((i < from || i >= record + 20) && one[i] != two[i]) {
      throw EpubSaveUnverified('the end of the zip differs at byte $i');
    }
  }
}

bool _equal(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

void _sameBytes(
  RandomAccessFile before,
  RandomAccessFile after,
  (int, int) was,
  (int, int) now,
  Uint8List one,
  Uint8List two,
  String name,
) {
  final length = was.$2 - was.$1;
  if (length != now.$2 - now.$1) {
    throw EpubSaveUnverified('the record of "$name" has another length');
  }
  before.setPositionSync(was.$1);
  after.setPositionSync(now.$1);
  var left = length;
  while (left > 0) {
    final want = left < one.length ? left : one.length;
    final got = before.readIntoSync(one, 0, want);
    final got2 = after.readIntoSync(two, 0, want);
    if (got != want || got2 != want) {
      throw EpubSaveUnverified('the record of "$name" is short');
    }
    for (var i = 0; i < got; i++) {
      if (one[i] != two[i]) {
        throw EpubSaveUnverified('the record of "$name" is not as it was');
      }
    }
    left -= got;
  }
}

/// Opens [patched] as a book: its container and package document read, the
/// package lists a spine, and each file of [replaced] reads back, through
/// the reader's own decoder, as the bytes it was given.
///
/// A [EpubVerifier]; the one `saveEpubEdits` uses unless it is given
/// another. Throws [EpubSaveUnverified].
void verifyEpubReads(String patched, Map<String, Uint8List> replaced) {
  final input = InputFileStream(patched);
  try {
    final archive = EpubArchive.open(input);
    final opf = archive.xml(archive.packagePath());
    if (!opf.descendantElements.any((e) => e.localName == 'itemref')) {
      throw const EpubSaveUnverified('the package lists no chapters');
    }
    for (final MapEntry(key: name, value: bytes) in replaced.entries) {
      final read = archive.bytes(name);
      if (read == null || !_equal(read, bytes)) {
        throw EpubSaveUnverified('"$name" does not read back as given');
      }
    }
  } on EpubRefused catch (error) {
    throw EpubSaveUnverified('it does not open as a book: ${error.detail}');
  } finally {
    input.closeSync();
  }
}
