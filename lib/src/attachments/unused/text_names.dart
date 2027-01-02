/// The names a text has in it, kept small enough to keep for every text of
/// the library that the word index does not hold (#1581).
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:niman/src/attachments/unused/name_needle.dart';
import 'package:niman/src/attachments/unused/names_in_text.dart';
import 'package:niman/src/attachments/unused/unicode_forms.dart';
import 'package:niman/src/core/percent.dart';

/// Which files a text may name: a digest of every name that could be written
/// in it, eight bytes each, instead of the text.
///
/// Two names of one digest are a file more to check first; a name that is in
/// the text is always found.
final class TextNames {
  const new _(this._digests);

  /// The names of a text with none.
  static final TextNames none = TextNames._(Int64List(0));

  /// In order.
  final Int64List _digests;

  /// How many digests are kept.
  int get length => _digests.length;

  /// Whether the text may name [file]: its whole name, a link to its name
  /// without the extension, `folder/name` without it.
  bool mayName(SoughtName file) =>
      file._words ? file._digests.every(_holds) : file._digests.any(_holds);

  bool _holds(int digest) {
    var low = 0;
    var high = _digests.length - 1;
    while (low <= high) {
      final middle = (low + high) >> 1;
      final there = _digests[middle];
      if (there == digest) return true;
      if (there < digest) {
        low = middle + 1;
      } else {
        high = middle - 1;
      }
    }
    return false;
  }
}

/// The name of a file as it is looked for in every [TextNames].
final class SoughtName {
  /// The name of the file at library-relative [path].
  factory(String path) {
    final slash = path.lastIndexOf('/');
    final name = comparable(path.substring(slash + 1));
    int digest(_Digest kind, String text) =>
        _forwards(kind, text, 0, text.length);
    final stem = _plainName.firstMatch(name)?[1];
    // Where the extension is not one, or there is none, no place in the text
    // says a name ends there: its words are looked for, wherever they are.
    if (stem == null || _startsIn(stem) > _mostStarts) {
      return SoughtName._([
        for (final word in _wordsOf(name)) digest(_Digest.word, word),
      ], words: true);
    }
    return SoughtName._([
      _backwards(name, name.length, 0),
      digest(_Digest.linked, stem),
      if (slash > 0)
        digest(
          _Digest.path,
          '${_lastWord(comparable(path.substring(0, slash)))}/$stem',
        ),
    ], words: false);
  }

  const new _(this._digests, {required this._words});

  final List<int> _digests;

  /// Whether every one of [_digests] is needed, each a word of the name; else
  /// one is enough.
  final bool _words;

  /// Whether the name is looked for as it is written, from its first character
  /// to its last, and not by its words.
  bool get isWhole => !_words;
}

/// Reads the names of a text, a piece at a time.
final class TextNamesReader {
  /// Reads all the names; with [_near], only those around the one it is of.
  new([this._near]);

  final NameNeedle? _near;

  final Set<int> _digests = {};
  String _before = '';

  /// How much of a piece is read again with the next: a name, each of its
  /// characters escaped.
  static const int _overlap = 4096;

  /// Reads [piece], what follows of the text.
  void add(String piece) {
    // A UTF-16 file with nothing to say it is one has a NUL by each letter.
    final whole = _before + piece.replaceAll('\u0000', '');
    if (_before.isEmpty) {
      propertyValuesIn(whole).forEach(_addLinked);
    }
    final parts = switch (_near) {
      final near? => stretchesWith(near, whole, around: _overlap),
      null => [whole],
    };
    for (final part in parts) {
      for (final read in readingsOf(part)) {
        _addFrom(comparable(read));
      }
    }
    _before = whole.length <= _overlap
        ? whole
        : whole.substring(whole.length - _overlap);
  }

  /// What was read.
  TextNames get names =>
      TextNames._(Int64List.fromList(_digests.toList(growable: false))..sort());

  void _addFrom(String text) {
    namesLinkedIn(text).forEach(_addLinked);
    for (final match in _extension.allMatches(text)) {
      _addEndingAt(text, match.start, match.end);
    }
    for (final word in _wordsOf(text)) {
      _digests.add(_forwards(_Digest.word, word, 0, word.length));
    }
    for (var at = text.indexOf('/'); at != -1; at = text.indexOf('/', at + 1)) {
      _addPathsAround(text, at);
    }
  }

  void _addLinked(String name) {
    final whole = comparable(name);
    _digests.add(_forwards(_Digest.linked, whole, 0, whole.length));
  }

  /// Every name that ends in the extension from [dot] to [end].
  void _addEndingAt(String text, int dot, int end) {
    var digest = _backwards(text, end, dot);
    var starts = 0;
    for (var at = dot - 1; at >= 0 && dot - at <= _longestName; at--) {
      if (endsName(text[at])) break;
      digest = _step(digest, text.codeUnitAt(at));
      if (isInsideWord(text, at)) continue;
      _digests.add(digest);
      if (++starts > _mostStarts) break;
    }
  }

  /// Every `word/name` around the slash at [slash], the name ending wherever
  /// a word does.
  void _addPathsAround(String text, int slash) {
    final before = slash > _longestName ? slash - _longestName : 0;
    final folder = _lastWord(text.substring(before, slash));
    var digest = _forwards(_Digest.path, '$folder/', 0, folder.length + 1);
    var ends = 0;
    for (var at = slash + 1; at < text.length; at++) {
      if (at - slash > _longestName || endsName(text[at])) break;
      digest = _step(digest, text.codeUnitAt(at));
      if (isInsideWord(text, at + 1)) continue;
      _digests.add(digest);
      if (++ends > _mostStarts) break;
    }
  }
}

/// What a digest is of, beside the whole names.
enum _Digest { word, linked, path }

const int _longestName = 255;

/// How many places in a name one can start at, before its words are looked
/// for instead: a line of names with commas would be a square of them.
const int _mostStarts = 32;

final RegExp _extension = RegExp(r'\.[a-z0-9]{1,16}(?![a-z0-9])');

/// A name [TextNamesReader] can find by where it ends: nothing in it that is
/// the end of one elsewhere.
final RegExp _plainName = RegExp(r'^([^\n\r\t/\\:*?"<>|]+)\.[a-z0-9]{1,16}$');

/// [text] as both sides are compared: lowercase, letters and marks apart.
String comparable(String text) => decomposed(text.toLowerCase());

int _startsIn(String stem) {
  var starts = 0;
  for (var at = 0; at < stem.length; at++) {
    if (!isInsideWord(stem, at)) starts++;
  }
  return starts;
}

String _lastWord(String text) => _wordsOf(text).lastOrNull ?? '';

/// The words of [text], each ideogram one: what is of no word goes.
Iterable<String> _wordsOf(String text) sync* {
  var from = 0;
  for (var at = 1; at <= text.length; at++) {
    if (at < text.length && isInsideWord(text, at)) continue;
    if (isInWord(text.codeUnitAt(from))) yield text.substring(from, at);
    from = at;
  }
}

/// [text] as it is, and as what may have written it reads it.
Set<String> readingsOf(String text) {
  final page = entitiesRead(text);
  final address = percentDecoded(page);
  return {
    text.replaceAll(r'\', '/'),
    page.replaceAll(r'\', '/'),
    address.replaceAll(r'\', '/'),
    if (address != page) ...[
      _latinDecoded(page),
      if (address.contains('+')) address.replaceAll('+', ' '),
    ],
    if (text.contains(r'\')) _unescaped(text),
  };
}

/// [text] with its `%XX` read as Latin-1, as old programs write them.
String _latinDecoded(String text) => text.replaceAllMapped(
  _latinEscape,
  (match) => latin1.decode([int.parse(match[1]!, radix: 16)]),
);

final RegExp _latinEscape = RegExp('%([0-9A-Fa-f]{2})');

/// [text] with the escapes of JSON, of code and of a command line read.
String _unescaped(String text) => text.replaceAllMapped(_escape, (match) {
  if (match[1] case final code?) {
    return String.fromCharCode(int.parse(code, radix: 16));
  }
  return switch (match[2]!) {
    'n' || 'r' || 't' => '\n',
    r'\' => '/',
    final character => character,
  };
});

final RegExp _escape = RegExp(r'\\(?:u([0-9A-Fa-f]{4})|([^\n]))');

/// The digest of a whole name is taken from its end: one walk back from an
/// extension has those of all the names that end there.
int _backwards(String text, int end, int start) {
  var digest = _seed;
  for (var at = end - 1; at >= start; at--) {
    digest = _step(digest, text.codeUnitAt(at));
  }
  return digest;
}

int _forwards(_Digest kind, String text, int start, int end) {
  var digest = _step(_seed, 0x10000 + kind.index);
  for (var at = start; at < end; at++) {
    digest = _step(digest, text.codeUnitAt(at));
  }
  return digest;
}

/// FNV-1a over the units, in the 64 bits of an integer.
const int _seed = (-0x340d631c << 32) | 0x84222325;
const int _prime = (1 << 40) + 0x1b3;

int _step(int digest, int unit) => (digest ^ unit) * _prime;
