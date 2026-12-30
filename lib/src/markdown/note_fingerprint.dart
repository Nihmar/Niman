/// What a note's file says it is, for telling the same text from another one
/// without comparing the two (#1406).
library;

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/run_apart.dart';

/// The size of a file and a 64-bit hash of its bytes.
///
/// The hash is FNV-1a over the bytes in order, so it does not depend on how
/// the bytes were cut into chunks: a loader that has the whole file and a
/// reader that streams it agree. It is not a defence against anyone, only a
/// way to tell a changed file from an unchanged one.
///
/// O(bytes), so it is only ever worked out off the UI isolate: by the loader
/// that has the bytes in hand ([NoteFingerprint.ofBytes]), or by an isolate
/// that reads the file ([ofFile]).
@immutable
final class NoteFingerprint {
  /// The fingerprint of a file of [size] bytes that hashes to [hash].
  const new(this.size, this.hash);

  /// The fingerprint of [bytes].
  factory ofBytes(List<int> bytes) {
    var hash = _offset;
    for (var i = 0; i < bytes.length; i++) {
      hash = (hash ^ bytes[i]) * _prime;
    }
    return NoteFingerprint(bytes.length, hash);
  }

  /// The fingerprint of the file at [path], read a chunk at a time in an
  /// isolate of its own; null when it cannot be read.
  static Future<NoteFingerprint?> ofFile(String path) async {
    try {
      return await runApart(() => _ofFile(path));
    } on Object {
      return null;
    }
  }

  static Future<NoteFingerprint> _ofFile(String path) async {
    var hash = _offset;
    var size = 0;
    await for (final chunk in File(path).openRead()) {
      for (var i = 0; i < chunk.length; i++) {
        hash = (hash ^ chunk[i]) * _prime;
      }
      size += chunk.length;
    }
    return NoteFingerprint(size, hash);
  }

  static const int _offset = (0xcbf29ce4 << 32) | 0x84222325;
  static const int _prime = 0x100000001b3;

  /// The file's size in bytes.
  final int size;

  /// The hash of its bytes.
  final int hash;

  @override
  bool operator ==(Object other) =>
      other is NoteFingerprint && other.size == size && other.hash == hash;

  @override
  int get hashCode => Object.hash(size, hash);

  @override
  String toString() => 'NoteFingerprint($size bytes, $hash)';
}
