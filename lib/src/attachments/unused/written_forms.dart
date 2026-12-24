/// The ways a file's name is found written in a text, as phrases of the word
/// index (#1581).
///
/// The index holds words: a space, a dot and a dash are the same nothing to
/// it, so `my photo.png` finds `my_photo.png` too, which is one false alarm
/// more and no file lost. What changes the words is an escape, which leaves
/// its digits or its name glued beside them — `my%20photo.png` is `my`,
/// `20photo`, `png` — so each way of escaping is a phrase of its own.
library;

import 'dart:convert';

import 'package:niman/src/attachments/unused/unicode_forms.dart';
import 'package:niman/src/markdown/inline/html5_entities.dart';
import 'package:niman/src/search/tokens/cjk_bigrams.dart';
import 'package:niman/src/search/tokens/unicode61_tokens.dart';

/// The FTS5 expression that finds [name], the name of a file, in whatever way
/// a text writes it; null when none of them has a word to look for.
String? writtenNameMatch(String name) {
  final dot = name.lastIndexOf('.');
  // What finds the extension alone finds every picture.
  final alone = dot <= 0 ? '' : _wordsOf(name.substring(dot));
  return _match(_phrasesOf(name)..remove(alone));
}

/// The FTS5 expression that finds the file [stem], without its extension, in
/// the folder named [folder]: `folder/stem`. Null when either has no word: a
/// word alone in a sentence is no mention.
String? writtenPathMatch(String folder, String stem) =>
    _wordsOf(folder).isEmpty || _wordsOf(stem).isEmpty
    ? null
    // The last ideogram of the name is one word with what follows it.
    : _match(_phrasesOf('$folder/$stem'), open: true);

/// Whether every way of writing [name] as it is, unescaped, has a word the
/// index would hold. An emoji is none, so a text naming `🎉.png` cannot be
/// found.
bool canBeFound(String name) {
  final dot = name.lastIndexOf('.');
  final stem = dot <= 0 ? name : name.substring(0, dot);
  return _wordsOf(stem).isNotEmpty;
}

/// The FTS5 expression that finds the extension of [name], whatever is before
/// it; null when it has none.
String? extensionMatch(String name) {
  final dot = name.lastIndexOf('.');
  final words = dot < 0 ? '' : _wordsOf(name.substring(dot));
  return words.isEmpty ? null : '"$words"';
}

/// The words the index reads in [text], with a space between.
String _wordsOf(String text) => tokensOf(cjkIndexText(text)).join(' ');

/// What an address inside another leaves glued to the first word of a name:
/// the `%2F`, `%5C`, `%3D`, `%5B`, `%22`, `%27` or `%28` before it.
const List<String> _afterEscape = ['2f', '5c', '3d', '5b', '22', '27', '28'];

/// What JSON and code leave: the slash as some write it, `\n`, `\t`.
const List<String> _afterCode = ['u002f', 'n', 't'];

/// The phrases as one expression; [open] takes what follows the last word
/// too.
String? _match(Set<String> phrases, {bool open = false}) => phrases.isEmpty
    ? null
    : [for (final words in phrases) '"$words"${open ? '*' : ''}'].join(' OR ');

/// The words of [name] in every way texts write it.
Set<String> _phrasesOf(String name) {
  final phrases = <String>{};
  void add(String form, [List<String> glued = const []]) {
    final words = _wordsOf(form);
    if (words.isEmpty) return;
    phrases.add(words);
    // The index parts a run of ideograms from what is before it.
    if (isCjkRune(words.runes.first)) return;
    for (final before in glued) {
      phrases.add('$before$words');
    }
  }

  for (final base in {name, composed(name), decomposed(name)}) {
    for (final form in _percentForms(base)) {
      _htmlForms(form).forEach(add);
    }
    // Inside another address nothing is left as it is, but what
    // `encodeURIComponent` leaves.
    for (final escaped in const [_escapable, _escapedInside]) {
      add(_percent(base, escaped, utf8.encode), _afterEscape);
      if (_isLatin(base)) {
        add(_percent(base, escaped, latin1.encode), _afterEscape);
      }
    }
    add(base, _afterEscape);
    add(base, _afterCode);
    for (final form in _jsonForms(base)) {
      add(form, _afterCode);
    }
    for (final letters in _letterEntities(base)) {
      _htmlForms(letters).forEach(add);
    }
  }
  return phrases;
}

bool _isLatin(String name) => name.runes.every((rune) => rune <= 0xFF);

/// The characters that encoders of addresses escape or leave, in the groups
/// they agree on. Letters, digits, `-`, `_` and `.` none of them escapes; a
/// slash, only one that escapes everything.
const List<String> _groups = [
  ' ', '%', '#', '()', r'&=+$@:', ',;?', "!'*~", r'[]{}|\^`"<>', //
];

/// All of them, and all but what `encodeURIComponent` leaves.
const String _escapable = "$_escapedInside()!'*~";
const String _escapedInside = r' %#&=+$@:/,;?[]{}|\^`"<>';

/// [name] percent-encoded by every encoder there is: each group of characters
/// escaped or not, the letters outside ASCII as they are, in UTF-8 or, as old
/// programs do, in Latin-1. The first is [name] itself.
Iterable<String> _percentForms(String name) sync* {
  final groups = [
    for (final group in _groups)
      if (group.split('').any(name.contains)) group,
  ];
  // Each doubles the forms: past five, the others go together.
  while (groups.length > 5) {
    groups.add(groups.removeLast() + groups.removeLast());
  }
  final wide = name.runes.any((rune) => rune > 0x7F);
  final latin = wide && _isLatin(name);
  for (var some = 0; some < 1 << groups.length; some++) {
    final escaped = [
      for (final (at, group) in groups.indexed)
        if (some & (1 << at) != 0) group,
    ].join();
    yield _percent(name, escaped, null);
    if (wide) yield _percent(name, escaped, utf8.encode);
    if (latin) yield _percent(name, escaped, latin1.encode);
  }
}

String _percent(
  String name,
  String escaped,
  List<int> Function(String)? letters,
) {
  final out = StringBuffer();
  for (final rune in name.runes) {
    final character = String.fromCharCode(rune);
    final bytes = rune > 0x7F
        ? letters?.call(character)
        : escaped.contains(character)
        ? [rune]
        : null;
    if (bytes == null) {
      out.write(character);
      continue;
    }
    for (final byte in bytes) {
      out.write('%${byte.toRadixString(16).padLeft(2, '0')}');
    }
  }
  return out.toString();
}

/// [form] in a page of the web: as it is, and with the characters that mean
/// something there escaped, the apostrophe in each of the ways in use.
Iterable<String> _htmlForms(String form) sync* {
  yield form;
  if (!form.contains(_markup)) return;
  for (final apostrophe in const ["'", '&#39;', '&#039;', '&apos;', '&#x27;']) {
    yield form.replaceAllMapped(
      _markup,
      (match) => switch (match[0]) {
        '&' => '&amp;',
        '<' => '&lt;',
        '>' => '&gt;',
        '"' => '&quot;',
        _ => apostrophe,
      },
    );
  }
  yield form.replaceAllMapped(_markup, (m) => '&#${m[0]!.codeUnitAt(0)};');
  yield form.replaceAllMapped(
    _markup,
    (m) => '&#x${m[0]!.codeUnitAt(0).toRadixString(16)};',
  );
}

final RegExp _markup = RegExp('''[&<>"']''');

/// [name] with its letters outside ASCII as character references: by number,
/// in hexadecimal, by name.
Iterable<String> _letterEntities(String name) sync* {
  String written(String Function(int rune) reference) => [
    for (final rune in name.runes)
      if (rune > 0x7F) reference(rune) else String.fromCharCode(rune),
  ].join();
  if (name.runes.every((rune) => rune <= 0x7F)) return;
  yield written((rune) => '&#$rune;');
  yield written((rune) => '&#x${rune.toRadixString(16)};');
  yield written((rune) {
    final entity = _entityOf[rune];
    return entity == null ? String.fromCharCode(rune) : '&$entity;';
  });
}

final Map<int, String> _entityOf = () {
  final names = <int, String>{};
  for (final MapEntry(key: name, value: characters) in html5Entities.entries) {
    if (characters.runes.length != 1) continue;
    final rune = characters.runes.single;
    final before = names[rune];
    if (before == null || name.length < before.length) names[rune] = name;
  }
  return names;
}();

/// [name] in the JSON of the programs that escape its letters, and of those
/// that escape what means something in a page too.
Iterable<String> _jsonForms(String name) sync* {
  String written(bool Function(int unit) escaped) => [
    for (final unit in name.codeUnits)
      if (escaped(unit))
        '\\u${unit.toRadixString(16).padLeft(4, '0')}'
      else
        String.fromCharCode(unit),
  ].join();
  yield written((unit) => unit > 0x7F);
  yield written(
    (unit) => unit > 0x7F || _markup.hasMatch(String.fromCharCode(unit)),
  );
}
