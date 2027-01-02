/// A piece of a file's name that every way of writing it keeps, looked for in
/// the bytes of a text before the text is read for its names (#1582): reading
/// for the names is a hundred times the work, and a library can have hundreds
/// of megabytes of saved pages none of which has the name.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:niman/src/attachments/unused/unicode_forms.dart';

/// The longest run of ASCII letters and digits in the name of the file at
/// [path], its extension left out, lowercase; null when it has none.
///
/// An escape changes everything around such a run and never the run: no
/// encoder escapes a letter or a digit of ASCII. A letter with a mark is none:
/// it may be one character in the text, or two.
String? needleOf(String path) {
  final name = path.substring(path.lastIndexOf('/') + 1);
  final dot = name.lastIndexOf('.');
  final stem = composed(dot <= 0 ? name : name.substring(0, dot));
  String? longest;
  for (final match in _run.allMatches(stem)) {
    final run = match[0]!;
    if (run.length > (longest?.length ?? 0)) longest = run;
  }
  return longest?.toLowerCase();
}

final RegExp _run = RegExp('[A-Za-z0-9]+');

/// How much of a file is looked at together.
const int _piece = 1 << 20;

/// Whether the bytes of [file] have [needle], whatever its case: in UTF-8, in
/// a code page or in UTF-16, which has a NUL between its letters.
Future<bool> hasNeedle(File file, String needle) async {
  final searches = [
    _Search(needle.codeUnits),
    _Search([
      for (final (at, unit) in needle.codeUnits.indexed) ...[
        if (at > 0) 0,
        unit,
      ],
    ]),
  ];
  // What may be the start of the needle goes before the next piece.
  final overlap = needle.length * 2;
  final buffer = Uint8List(_piece + overlap);
  final input = await file.open();
  try {
    var kept = 0;
    while (true) {
      final read = await input.readInto(buffer, kept);
      if (read == 0) return false;
      final end = kept + read;
      if (searches.any((search) => search.isIn(buffer, end))) return true;
      kept = end < overlap ? end : overlap;
      buffer.setRange(0, kept, buffer, end - kept);
    }
  } finally {
    await input.close();
  }
}

/// Horspool's search for [_pattern], lowercase, in bytes of any case.
final class _Search {
  new(this._pattern) : _skip = Uint16List(256) {
    final last = _pattern.length - 1;
    _skip.fillRange(0, 256, _pattern.length);
    for (var at = 0; at < last; at++) {
      _skip[_pattern[at]] = last - at;
    }
  }

  final List<int> _pattern;
  final Uint16List _skip;

  static final Uint8List _lower = Uint8List.fromList([
    for (var byte = 0; byte < 256; byte++)
      if (byte >= 0x41 && byte <= 0x5A) byte + 0x20 else byte,
  ]);

  bool isIn(Uint8List bytes, int end) {
    final last = _pattern.length - 1;
    for (var at = last; at < end; at += _skip[_lower[bytes[at]]]) {
      var back = 0;
      while (back <= last &&
          _lower[bytes[at - back]] == _pattern[last - back]) {
        back++;
      }
      if (back > last) return true;
    }
    return false;
  }
}
