/// The files read and compared for the duplicates (#1582), each in pieces on
/// an isolate that hears a stop between two of them.
library;

import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:niman/src/attachments/duplicates/duplicate_stop.dart';
import 'package:niman/src/core/run_apart.dart';

/// A file as the disk has it: its length and when it was last changed, in
/// microseconds.
typedef FileMark = ({int size, int modified});

/// What was read of a file while it was [FileMark]: the digest of its two ends
/// and of the whole of it, each null until it was needed.
typedef KnownFile = ({FileMark mark, String? ends, String? whole});

/// Files of one length, absolute paths, to be told apart.
typedef SameSize = ({int size, List<String> paths});

/// What came of reading some [SameSize]: the paths with the same content,
/// what is now known of the files, how many could not be read, and whether
/// the reading was stopped.
typedef SameSizeRead = ({
  List<List<String>> same,
  Map<String, KnownFile> known,
  int unread,
  bool stopped,
});

/// Whether two files are the same content in two places, and what each was
/// while it was read.
typedef ContentCheck = ({bool same, FileMark? kept, FileMark? copy});

/// Reads [sets] and says which of their files are identical, [known] sparing
/// the ones read before; [onFile] hears of each file done with.
Future<SameSizeRead> readSameSize(
  List<SameSize> sets, {
  required Map<String, KnownFile> known,
  required DuplicateStop stop,
  void Function()? onFile,
}) => _apart(_sameSizeJob(sets, known), stop, onFile);

/// Whether the file at [copy] is another file than the one at [kept], with the
/// same content byte by byte; null when [stop] came first. A file that cannot
/// be read, or changes meanwhile, is not the same.
Future<ContentCheck?> compareFiles(
  String kept,
  String copy, {
  required DuplicateStop stop,
}) => _apart(_compareJob(kept, copy), stop, null);

/// The file at [path] as the disk has it; null when there is none, or it is a
/// link to one.
Future<FileMark?> fileMarkOf(String path) async {
  try {
    if (await FileSystemEntity.isLink(path)) return null;
    final stat = await FileStat.stat(path);
    return stat.type == FileSystemEntityType.file
        ? (size: stat.size, modified: stat.modified.microsecondsSinceEpoch)
        : null;
  } on FileSystemException {
    return null;
  }
}

/// The sha256 (hex) of the file at [path], read on an isolate.
Future<String> fileDigestOf(String path) => runApart(() async {
  final digest = await sha256.bind(File(path).openRead()).first;
  return digest.toString();
});

/// How much of a file is read at each of its ends before the whole of it is.
const int _end = 4 * 1024;

/// A file up to this long is read whole at once.
const int _short = 64 * 1024;

typedef _Job<T> = Future<T> Function(SendPort out);

// Made here, so that a job holds its arguments and nothing of who asks.
_Job<SameSizeRead> _sameSizeJob(
  List<SameSize> sets,
  Map<String, KnownFile> known,
) =>
    (out) => _readSameSize(sets, known, out);

_Job<ContentCheck?> _compareJob(String kept, String copy) =>
    (out) => _compare(kept, copy, out);

Future<T> _run<T>(_Job<T> job, SendPort out) => runApart(() => job(out));

/// Runs [job] on an isolate and hands it [stop]; [onFile] hears its ticks.
Future<T> _apart<T>(
  _Job<T> job,
  DuplicateStop stop,
  void Function()? onFile,
) async {
  final told = ReceivePort();
  SendPort? stopper;
  told.listen((message) {
    if (message is SendPort) {
      stopper = message;
      if (stop.isAsked) message.send(null);
    } else {
      onFile?.call();
    }
  });
  unawaited(stop.whenAsked.then((_) => stopper?.send(null)));
  try {
    return await _run(job, told.sendPort);
  } finally {
    told.close();
  }
}

/// The stop, on the isolate that reads.
final class _Heard {
  new(this._out) {
    _in.listen((_) => stopped = true);
    _out.send(_in.sendPort);
  }

  final SendPort _out;
  final ReceivePort _in = ReceivePort();
  bool stopped = false;

  /// Throws when the stop has come.
  void check() {
    if (stopped) throw const _Stopped();
  }

  /// Says that a file is done with.
  void tick() => _out.send(null);

  void close() => _in.close();
}

final class _Stopped implements Exception {
  const new();
}

Future<SameSizeRead> _readSameSize(
  List<SameSize> sets,
  Map<String, KnownFile> known,
  SendPort out,
) async {
  final heard = _Heard(out);
  final found = {...known};
  final same = <List<String>>[];
  var unread = 0;
  var stopped = false;

  /// [path], still the file it was when it was found, with what [read] makes
  /// of it; null when it is not.
  Future<KnownFile?> kept(
    String path,
    FileMark mark,
    Future<KnownFile> Function(KnownFile file) read,
  ) async {
    try {
      final before = found[path];
      final file = await read(
        before != null && before.mark == mark
            ? before
            : (mark: mark, ends: null, whole: null),
      );
      if (await fileMarkOf(path) == mark) return found[path] = file;
    } on FileSystemException {
      // Counted below, as one that changed is.
    }
    return null;
  }

  try {
    for (final (:size, :paths) in sets) {
      final byEnds = <String, List<(String, FileMark)>>{};
      void leftOut() {
        unread++;
        heard.tick();
      }

      for (final path in paths) {
        heard.check();
        final mark = await fileMarkOf(path);
        final file = mark == null || mark.size != size
            ? null
            : await kept(path, mark, (file) => _withEnds(path, file, heard));
        if (file == null) {
          leftOut();
        } else {
          (byEnds[file.ends!] ??= []).add((path, mark!));
        }
      }
      for (final alike in byEnds.values) {
        if (alike.length == 1) {
          heard.tick();
          continue;
        }
        final byWhole = <String, List<(String, FileMark)>>{};
        for (final (path, mark) in alike) {
          final file = await kept(
            path,
            mark,
            (file) => _withWhole(path, file, heard),
          );
          if (file == null) {
            leftOut();
          } else {
            (byWhole[file.whole!] ??= []).add((path, mark));
            heard.tick();
          }
        }
        for (final group in byWhole.values) {
          final files = await _apartOnDisk(group, heard);
          if (files.length > 1) same.add(files);
        }
      }
    }
  } on _Stopped {
    stopped = true;
  } finally {
    heard.close();
  }
  return (same: same, known: found, unread: unread, stopped: stopped);
}

/// The paths of [files], identical ones, that are a file of their own: a second
/// name of the same file on the disk frees nothing when it goes. The first
/// name counts.
Future<List<String>> _apartOnDisk(
  List<(String, FileMark)> files,
  _Heard heard,
) async {
  final out = <String>[];
  // Two names of one file have one date: only those are asked about.
  final byDate = <int, List<String>>{};
  for (final (path, mark) in files) {
    heard.check();
    final alike = byDate[mark.modified] ??= [];
    var second = false;
    for (final other in alike) {
      if (await FileSystemEntity.identical(path, other)) {
        second = true;
        break;
      }
    }
    if (second) continue;
    alike.add(path);
    out.add(path);
  }
  return out;
}

Future<KnownFile> _withEnds(String path, KnownFile file, _Heard heard) async {
  if (file.ends != null) return file;
  final size = file.mark.size;
  if (size <= _short) {
    final whole = file.whole ?? await _digest(path, size, heard);
    return (mark: file.mark, ends: whole, whole: whole);
  }
  final input = await File(path).open();
  try {
    final head = await input.read(_end);
    await input.setPosition(size - _end);
    final tail = await input.read(_end);
    final ends = sha256.convert([...head, ...tail]).toString();
    return (mark: file.mark, ends: ends, whole: file.whole);
  } finally {
    await input.close();
  }
}

Future<KnownFile> _withWhole(String path, KnownFile file, _Heard heard) async {
  if (file.whole != null) return file;
  final whole = await _digest(path, file.mark.size, heard);
  return (mark: file.mark, ends: file.ends, whole: whole);
}

/// The sha256 (hex) of the file at [path], a piece at a time; it throws when
/// the file is not [size] bytes long.
Future<String> _digest(String path, int size, _Heard heard) async {
  var length = 0;
  Stream<List<int>> pieces() async* {
    await for (final piece in File(path).openRead()) {
      heard.check();
      length += piece.length;
      yield piece;
    }
  }

  final digest = await sha256.bind(pieces()).first;
  if (length != size) throw FileSystemException('changed while read', path);
  return digest.toString();
}

Future<ContentCheck?> _compare(String kept, String copy, SendPort out) async {
  const different = (same: false, kept: null, copy: null);
  final heard = _Heard(out);
  try {
    final keptMark = await fileMarkOf(kept);
    final copyMark = await fileMarkOf(copy);
    if (keptMark == null ||
        copyMark == null ||
        keptMark.size != copyMark.size ||
        // One file under two names: with the other gone it could be nowhere.
        await FileSystemEntity.identical(kept, copy) ||
        !await _sameBytes(kept, copy, heard) ||
        await fileMarkOf(kept) != keptMark ||
        await fileMarkOf(copy) != copyMark) {
      return different;
    }
    return (same: true, kept: keptMark, copy: copyMark);
  } on FileSystemException {
    return different;
  } on _Stopped {
    return null;
  } finally {
    heard.close();
  }
}

Future<bool> _sameBytes(String one, String other, _Heard heard) async {
  final a = await File(one).open();
  try {
    final b = await File(other).open();
    try {
      final left = Uint8List(256 * 1024);
      final right = Uint8List(left.length);
      while (true) {
        heard.check();
        final length = await _fill(a, left);
        if (length != await _fill(b, right)) return false;
        for (var i = 0; i < length; i++) {
          if (left[i] != right[i]) return false;
        }
        if (length < left.length) return true;
      }
    } finally {
      await b.close();
    }
  } finally {
    await a.close();
  }
}

/// Reads [input] into [buffer] until it is full or the file ends; how much
/// there was.
Future<int> _fill(RandomAccessFile input, Uint8List buffer) async {
  var filled = 0;
  while (filled < buffer.length) {
    final read = await input.readInto(buffer, filled);
    if (read == 0) break;
    filled += read;
  }
  return filled;
}
