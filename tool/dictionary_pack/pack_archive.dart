// A pack is published as one `.tar.gz` of its four files: one download per
// pack, one size and one SHA-256 to pin. A tar and not a zip because the app
// can unpack it as a stream, header by header, with no central directory to
// find at the far end of a 300 MB file and no dependency: each member is a
// 512-byte header and the file's bytes, padded to 512. The whole tar is
// gzipped, since `.dict.dz` is compressed already but the `.syn` and the
// `.idx` are not, and they are a third of a big pack (the Finnish `.syn`
// alone was 597 MB).
//
// The members are flat (`niman-it.ifo`, not `niman-it/niman-it.ifo`): the app
// chooses the folder, so no name in a download can leave it.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:niman/src/dictionary/chunk_reader.dart';
import 'package:path/path.dart' as p;

import 'gzip_file_writer.dart';

const int _block = 512;

/// The members of a pack, in the order they are written: the `.ifo` first, so
/// a reader knows what it has before it reads the rest.
const List<String> packMemberExtensions = ['ifo', 'idx', 'syn', 'dict.dz'];

/// Writes the files of the pack [id] in [packDir] into the gzipped tar
/// [target]. A pack without dictzip (a plain `.dict`) is archived with that
/// instead.
void writePackArchive(Directory packDir, String id, File target) {
  final out = GzipFileWriter(target);
  try {
    for (final extension in packMemberExtensions) {
      var file = File(p.join(packDir.path, '$id.$extension'));
      if (!file.existsSync() && extension == 'dict.dz') {
        file = File(p.join(packDir.path, '$id.dict'));
      }
      _writeMember(out, p.basename(file.path), file);
    }
    out.write(Uint8List(_block * 2));
  } finally {
    out.close();
  }
}

void _writeMember(GzipFileWriter out, String name, File file) {
  final size = file.lengthSync();
  if (name.length > 99) throw StateError('A tar name holds 99 bytes: $name');
  out.write(_header(name, size));
  final input = file.openSync();
  try {
    final buffer = Uint8List(1 << 20);
    for (;;) {
      final read = input.readIntoSync(buffer);
      if (read == 0) break;
      out.write(buffer, 0, read);
    }
  } finally {
    input.closeSync();
  }
  final padding = (_block - size % _block) % _block;
  if (padding > 0) out.write(Uint8List(padding));
}

/// A ustar header for a regular file: fixed times and owners, so the same
/// pack always archives to the same tar.
Uint8List _header(String name, int size) {
  final header = Uint8List(_block);
  void put(int offset, String text) =>
      header.setRange(offset, offset + text.length, ascii.encode(text));
  put(0, name);
  put(100, '0000644\u0000');
  put(108, '0000000\u0000');
  put(116, '0000000\u0000');
  put(124, '${size.toRadixString(8).padLeft(11, '0')}\u0000');
  put(136, '00000000000\u0000');
  put(148, '        ');
  put(156, '0');
  put(257, 'ustar\u0000');
  put(263, '00');
  final sum = header.fold<int>(0, (a, b) => a + b);
  put(148, '${sum.toRadixString(8).padLeft(6, '0')}\u0000 ');
  return header;
}

/// The members of the gzipped tar [archive], read through the gzip stream: a
/// map from name to bytes for the members [wanted] says yes to (all of them
/// by default), the others skipped. It stops after [limit] wanted members,
/// which is how a reader takes the `.ifo` of a big pack without inflating it
/// all. The members are held in memory: ask for the small ones.
Future<Map<String, Uint8List>> readPackArchive(
  File archive, {
  bool Function(String name)? wanted,
  int? limit,
}) async {
  final reader = ChunkReader(archive.openRead().transform(gzip.decoder));
  final found = <String, Uint8List>{};
  try {
    for (;;) {
      final header = await reader.read(_block);
      if (header.length < _block || header.every((b) => b == 0)) break;
      final name = ascii.decode(header.sublist(0, header.indexOf(0)));
      final size = int.parse(ascii.decode(header.sublist(124, 135)), radix: 8);
      final padded = (size + _block - 1) ~/ _block * _block;
      if (wanted == null || wanted(name)) {
        final bytes = await reader.read(padded);
        found[name] = Uint8List.sublistView(bytes, 0, size);
        if (limit != null && found.length >= limit) break;
      } else {
        await reader.skip(padded);
      }
    }
  } finally {
    await reader.close();
  }
  return found;
}

/// The names of the members of the gzipped tar [archive], in order.
Future<List<String>> readPackMemberNames(File archive) async {
  final reader = ChunkReader(archive.openRead().transform(gzip.decoder));
  final names = <String>[];
  try {
    for (;;) {
      final header = await reader.read(_block);
      if (header.length < _block || header.every((b) => b == 0)) break;
      names.add(ascii.decode(header.sublist(0, header.indexOf(0))));
      final size = int.parse(ascii.decode(header.sublist(124, 135)), radix: 8);
      await reader.skip((size + _block - 1) ~/ _block * _block);
    }
  } finally {
    await reader.close();
  }
  return names;
}
