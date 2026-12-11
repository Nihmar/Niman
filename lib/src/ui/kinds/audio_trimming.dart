/// What trimming a clip does to the library (#1478): the trimmed clip written
/// as a clip of its own, or in the original's place with the old one in the
/// trash.
library;

import 'dart:io';

import 'package:niman/src/core/files.dart';
import 'package:niman/src/library/audio_import.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/library/wav_trim.dart';
import 'package:path/path.dart' as p;

/// What a trim does to the library: the seam the flow works through.
abstract interface class AudioTrimmer {
  /// Whether the original may be replaced: the library keeps a trash to put
  /// the old clip in.
  Future<bool> canReplace();

  /// Writes the clip at [absolute] trimmed to [start]..[end] into the
  /// library as a clip of its own, as an imported one is; resolves to its
  /// library-relative path.
  Future<String> saveCopy(String absolute, Duration start, Duration end);

  /// Puts the clip at [absolute] trimmed to [start]..[end] in its place,
  /// under its name; the old clip goes to the trash under its own.
  Future<void> replace(String absolute, Duration start, Duration end);
}

/// Trims the clips of the library at [libraryRoot], through [session].
final class AudioTrimming implements AudioTrimmer {
  /// A trimming over the library at [libraryRoot]; [attachmentsFolder] is
  /// where a copy goes, as an imported clip does. [session] is read when
  /// a clip is replaced: the library's operations keep the trash.
  const new({
    required this.libraryRoot,
    required this.attachmentsFolder,
    required this.session,
  });

  /// The library's absolute path.
  final String libraryRoot;

  /// The library's attachments folder.
  final String attachmentsFolder;

  /// The open library, null when none is.
  final LibrarySession? Function() session;

  @override
  Future<bool> canReplace() async =>
      await session()?.ops?.trashEnabled ?? false;

  /// The trimmed WAV at [absolute], [start] to [end]; throws when it cannot
  /// be cut.
  Future<List<int>> _cut(String absolute, Duration start, Duration end) async {
    final bytes = await trimWavFile(absolute, start, end);
    if (bytes == null) throw const FormatException('the clip cannot be cut');
    return bytes;
  }

  @override
  Future<String> saveCopy(String absolute, Duration start, Duration end) async {
    final bytes = await _cut(absolute, start, end);
    final temp = File(
      p.join(
        Directory.systemTemp.path,
        'niman_trim_${DateTime.now().microsecondsSinceEpoch}.wav',
      ),
    );
    await temp.writeAsBytes(bytes, flush: true);
    try {
      return await importAudioToLibrary(
        libraryRoot: libraryRoot,
        sourcePath: temp.path,
        attachmentsFolder: attachmentsFolder,
      );
    } finally {
      if (await temp.exists()) await temp.delete();
    }
  }

  @override
  Future<void> replace(String absolute, Duration start, Duration end) async {
    final ops = session()?.ops;
    if (ops == null) throw StateError('no library is open');
    final bytes = await _cut(absolute, start, end);
    await ops.replaceFile(relPath(absolute, libraryRoot), bytes);
  }
}
