/// Writing an edited picture into the library (#1480): beside the original as
/// a file of its own, or in its place with the old one in the trash.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/picture_changes.dart';
import 'package:niman/src/library/session.dart';
import 'package:path/path.dart' as p;

/// Saves the pictures of [session]'s library, edited.
final class PictureSaver {
  /// A saver for the library [session] has open.
  const new(this.session);

  /// The open library.
  final LibrarySession session;

  /// Whether the edited picture may take the original's place: the old one
  /// goes to the trash, so the library has to keep one.
  Future<bool> canReplace() async => await session.ops?.trashEnabled ?? false;

  /// Writes [bytes] beside the picture at [path] (absolute) under a name of
  /// its own, the original's first free one (`photo_1.png`; a PNG where the
  /// original is of a format that is not written, `photo.png`), and tells
  /// the index. Resolves to the new file's name.
  Future<String> saveCopy(
    String path,
    Uint8List bytes,
    String extension,
  ) async {
    final root = session.root;
    if (root == null) throw StateError('no library is open');
    final name = await uniqueFileName(
      Directory(p.dirname(path)),
      p.basenameWithoutExtension(path),
      extension,
    );
    final target = p.join(p.dirname(path), name);
    await writeFileAtomically(File(target), bytes);
    await session.wrote(root: root, files: [target]);
    return name;
  }

  /// Puts [bytes] in the place of the picture at [path] (absolute), a path
  /// inside the library: the old picture goes to the trash under its own
  /// name (a restore brings it back where it was), the new one is written
  /// whole under the same name, so every link to the picture stays, and every
  /// view that was showing the old one draws the new.
  Future<void> replace(String path, Uint8List bytes) async {
    final root = session.root;
    final ops = session.ops;
    if (root == null || ops == null) throw StateError('no library is open');
    await ops.replaceFile(relPath(path, root), bytes);
    PictureChanges.changed(path);
  }
}
