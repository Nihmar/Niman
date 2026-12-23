/// Where the pictures an imported page keeps are put: in the hidden folder a
/// note of the library is staged in, or in memory, for a page made a file
/// (#1548), which leaves nothing in the library.
library;

import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:niman/src/links/held_pictures.dart';
import 'package:path/path.dart' as p;

/// Takes the pictures a page keeps, each once.
abstract interface class HtmlPictureSink {
  /// Takes the picture named [name] in the attachments folder. A name is made
  /// of the bytes, so one already taken is the same picture.
  void put(String name, Uint8List bytes);
}

/// The pictures of a note of the library, written into the hidden folder it
/// is staged in.
final class StagedPictures implements HtmlPictureSink {
  /// Writes into `<staging>/<attachments>/`.
  const new({required this.staging, required this.attachments});

  /// The hidden folder everything is written in first, absolute.
  final String staging;

  /// The library's attachments folder's name.
  final String attachments;

  @override
  void put(String name, Uint8List bytes) {
    final file = File(p.join(staging, attachments, name));
    if (file.existsSync()) return;
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(bytes);
  }
}

/// The pictures of a page made a file, kept in memory.
///
/// Each is moved out of the isolate's own heap as it comes, ready to be
/// handed to another: the page never has two copies of all of them.
final class PicturesInMemory implements HtmlPictureSink {
  /// Keeps pictures a note names in the folder [attachments].
  new({required this.attachments});

  /// The attachments folder the note's text names.
  final String attachments;

  final Map<String, TransferableTypedData> _bytes = {};

  @override
  void put(String name, Uint8List bytes) => _bytes.putIfAbsent(
    p.posix.join(p.posix.normalize(attachments), name),
    () => TransferableTypedData.fromList([bytes]),
  );

  /// What was put, to hand over with the note's text.
  HeldPictures get held => HeldPictures(_bytes);
}
