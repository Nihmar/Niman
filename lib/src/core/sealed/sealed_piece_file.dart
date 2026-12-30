import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:niman/src/core/sealed/sealed_format.dart';

/// An encrypted file read and written anywhere in it, a piece at a time.
///
/// What is asked in a future is done at once all the same: it is a piece or
/// two, unless a great deal is asked in one call.
// ponytail: so the save of a huge note and the upload of a file block the
// interface a couple of milliseconds every 64 KB; an isolate that keeps the
// file open would not.
final class SealedPieceFile implements RandomAccessFile {
  new _(this._raw, this.path, this._cipher, this._length, {this._at = -1});

  /// Over [raw], the encrypted file, opened to be read too; the content is
  /// [path]'s.
  factory over(
    RandomAccessFile raw, {
    required String path,
    required List<int> key,
    required FileMode mode,
  }) {
    final length = raw.lengthSync();
    if (length == 0) {
      if (mode == FileMode.read) {
        return SealedPieceFile._(raw, path, null, 0, at: 0);
      }
      final cipher = PieceCipher.fresh(key);
      raw.writeFromSync(cipher.header);
      return SealedPieceFile._(raw, path, cipher, 0, at: 0).._dirty = true;
    }
    raw.setPositionSync(0);
    final cipher = PieceCipher.of(key, raw.readSync(sealedHeader), path);
    final file = SealedPieceFile._(raw, path, cipher, openedLength(length));
    if (mode == FileMode.append || mode == FileMode.writeOnlyAppend) {
      file._position = file._length;
    }
    return file;
  }

  final RandomAccessFile _raw;
  final PieceCipher? _cipher;

  @override
  final String path;

  int _length;
  int _position = 0;

  /// The piece in [_data], or -1 for none yet.
  int _at;
  final Uint8List _data = Uint8List(sealedPiece);
  bool _dirty = false;

  int _sizeOf(int piece) =>
      math.min(sealedPiece, _length - piece * sealedPiece);

  void _load(int piece) {
    if (piece == _at) return;
    _store(last: _at == lastPiece(_length));
    _raw.setPositionSync(pieceOffset(piece));
    final last = piece == lastPiece(_length);
    final open = _cipher!.open(
      _raw.readSync(_sizeOf(piece) + sealedExtra),
      piece,
      last: last,
      path: path,
    );
    _data.setAll(0, open);
    _at = piece;
  }

  void _store({required bool last}) {
    if (!_dirty) return;
    final data = Uint8List.sublistView(_data, 0, last ? _sizeOf(_at) : null);
    _raw
      ..setPositionSync(pieceOffset(_at))
      ..writeFromSync(_cipher!.seal(data, _at, last: last));
    _dirty = false;
  }

  @override
  int readIntoSync(List<int> buffer, [int start = 0, int? end]) {
    final until = math.min(end ?? buffer.length, start + _length - _position);
    var to = start;
    while (to < until) {
      final piece = _position ~/ sealedPiece;
      _load(piece);
      final from = _position - piece * sealedPiece;
      final count = math.min(until - to, sealedPiece - from);
      buffer.setRange(to, to + count, _data, from);
      to += count;
      _position += count;
    }
    return math.max(0, to - start);
  }

  @override
  Uint8List readSync(int count) {
    final out = Uint8List(math.max(0, math.min(count, _length - _position)));
    readIntoSync(out);
    return out;
  }

  @override
  int readByteSync() {
    final one = readSync(1);
    return one.isEmpty ? -1 : one.first;
  }

  @override
  void writeFromSync(List<int> buffer, [int start = 0, int? end]) {
    if (_position > _length) _grow(_position);
    _write(buffer, start, end ?? buffer.length);
  }

  void _write(List<int> buffer, int start, int end) {
    var from = start;
    while (from < end) {
      final piece = _position ~/ sealedPiece;
      if (piece > lastPiece(_length)) {
        // What was the last piece no longer is, and says so.
        _load(piece - 1);
        _dirty = true;
        _store(last: false);
        _at = piece;
      } else {
        _load(piece);
      }
      final to = _position - piece * sealedPiece;
      final count = math.min(end - from, sealedPiece - to);
      _data.setRange(to, to + count, buffer, from);
      _dirty = true;
      from += count;
      _position += count;
      _length = math.max(_length, _position);
    }
  }

  void _grow(int length) {
    final there = _position;
    _position = _length;
    final zeros = Uint8List(sealedPiece);
    while (_length < length) {
      _write(zeros, 0, math.min(sealedPiece, length - _length));
    }
    _position = there;
  }

  @override
  void truncateSync(int length) {
    if (length > _length) return _grow(length);
    if (length == _length) return;
    final last = lastPiece(length);
    _load(last);
    _length = length;
    _dirty = true;
    _raw.truncateSync(pieceOffset(last));
    _store(last: true);
  }

  @override
  void writeStringSync(String string, {Encoding encoding = utf8}) =>
      writeFromSync(encoding.encode(string));

  @override
  int writeByteSync(int value) {
    writeFromSync([value]);
    return 1;
  }

  @override
  void flushSync() {
    _store(last: _at == lastPiece(_length));
    _raw.flushSync();
  }

  @override
  void closeSync() {
    try {
      _store(last: _at == lastPiece(_length));
    } finally {
      _raw.closeSync();
    }
  }

  @override
  int lengthSync() => _length;

  @override
  int positionSync() => _position;

  @override
  void setPositionSync(int position) => _position = position;

  @override
  void lockSync([
    FileLock mode = FileLock.exclusive,
    int start = 0,
    int end = -1,
  ]) => _raw.lockSync(mode);

  @override
  void unlockSync([int start = 0, int end = -1]) => _raw.unlockSync();

  Future<RandomAccessFile> _then(void Function() work) => Future.sync(() {
    work();
    return this;
  });

  @override
  Future<Uint8List> read(int count) => Future.sync(() => readSync(count));

  @override
  Future<int> readInto(List<int> buffer, [int start = 0, int? end]) =>
      Future.sync(() => readIntoSync(buffer, start, end));

  @override
  Future<int> readByte() => Future.sync(readByteSync);

  @override
  Future<RandomAccessFile> writeFrom(
    List<int> buffer, [
    int start = 0,
    int? end,
  ]) => _then(() => writeFromSync(buffer, start, end));

  @override
  Future<RandomAccessFile> writeString(
    String string, {
    Encoding encoding = utf8,
  }) => _then(() => writeStringSync(string, encoding: encoding));

  @override
  Future<RandomAccessFile> writeByte(int value) =>
      _then(() => writeByteSync(value));

  @override
  Future<int> position() async => _position;

  @override
  Future<RandomAccessFile> setPosition(int position) =>
      _then(() => _position = position);

  @override
  Future<RandomAccessFile> truncate(int length) =>
      _then(() => truncateSync(length));

  @override
  Future<int> length() async => _length;

  @override
  Future<RandomAccessFile> flush() async {
    _store(last: _at == lastPiece(_length));
    await _raw.flush();
    return this;
  }

  @override
  Future<void> close() async {
    try {
      _store(last: _at == lastPiece(_length));
    } finally {
      await _raw.close();
    }
  }

  @override
  Future<RandomAccessFile> lock([
    FileLock mode = FileLock.exclusive,
    int start = 0,
    int end = -1,
  ]) async {
    await _raw.lock(mode);
    return this;
  }

  @override
  Future<RandomAccessFile> unlock([int start = 0, int end = -1]) async {
    await _raw.unlock();
    return this;
  }

  @override
  String toString() => "SealedPieceFile: '$path'";
}
