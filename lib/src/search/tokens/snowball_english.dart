/// The Porter2 ("english") Snowball stemmer.
library;

import 'dart:typed_data';

import 'package:niman/src/search/tokens/stem_buffer.dart';
import 'package:niman/src/search/tokens/suffix_set.dart';
import 'package:niman/src/search/tokens/word_stemmer.dart';

/// Porter2: the Snowball English stemmer.
final class SnowballEnglish implements WordStemmer {
  final StemBuffer _w = StemBuffer();

  static final Uint8List _vowels = vowelTable('aeiouy');

  static const Map<String, String> _exceptions = {
    'skis': 'ski',
    'skies': 'sky',
    'dying': 'die',
    'lying': 'lie',
    'tying': 'tie',
    'idly': 'idl',
    'gently': 'gentl',
    'ugly': 'ugli',
    'early': 'earli',
    'only': 'onli',
    'singly': 'singl',
    'sky': 'sky',
    'news': 'news',
    'howe': 'howe',
    'atlas': 'atlas',
    'cosmos': 'cosmos',
    'bias': 'bias',
    'andes': 'andes',
  };

  static const List<String> _r1Prefixes = [
    'gener',
    'commun',
    'arsen',
    'past',
    'univers',
    'later',
    'emerg',
    'organ',
    'inter',
  ];

  static final _step0 = SuffixSet([
    ["'s'", "'s", "'"],
  ]);

  static final _step1a = SuffixSet([
    ['sses'],
    ['ied', 'ies'],
    ['s'],
    ['us', 'ss'],
  ]);

  static final _step1b = SuffixSet([
    ['eed', 'eedly'],
    ['ed', 'edly', 'ing', 'ingly'],
  ]);

  static final _step2 = SuffixSet([
    ['tional'],
    ['enci'],
    ['anci'],
    ['abli'],
    ['entli'],
    ['izer', 'ization'],
    ['ational', 'ation', 'ator'],
    ['alism', 'aliti', 'alli'],
    ['fulness'],
    ['ousli', 'ousness'],
    ['iveness', 'iviti'],
    ['biliti', 'bli'],
    ['ogist'],
    ['ogi'],
    ['fulli'],
    ['lessli'],
    ['li'],
  ]);
  static const List<String> _step2To = [
    'tion',
    'ence',
    'ance',
    'able',
    'ent',
    'ize',
    'ate',
    'al',
    'ful',
    'ous',
    'ive',
    'ble',
    'og',
    'og',
    'ful',
    'less',
  ];

  static final _step3 = SuffixSet([
    ['tional'],
    ['ational'],
    ['alize'],
    ['icate', 'iciti', 'ical'],
    ['ful', 'ness'],
    ['ative'],
  ]);

  static final _step4 = SuffixSet([
    [
      'al', 'ance', 'ence', 'er', 'ic', 'able', 'ible', 'ant', 'ement', //
      'ment', 'ent', 'ism', 'ate', 'iti', 'ous', 'ive', 'ize',
    ],
    ['ion'],
  ]);

  @override
  String stem(String word) {
    final exceptional = _exceptions[word];
    if (exceptional != null) return exceptional;
    if (word.length < 3) return word;
    _w.load(word);
    _prelude();
    _markRegions();
    _step0Run();
    _step1aRun();
    _step1bRun();
    _step1cRun();
    _step2Run();
    _step3Run();
    _step4Run();
    _step5Run();
    for (var i = 0; i < _w.length; i++) {
      if (_w[i] == 0x59) _w[i] = 0x79;
    }
    return _w.toString();
  }

  void _prelude() {
    if (_w.length > 0 && _w[0] == 0x27) _w.removeAt(0);
    if (_w.length > 0 && _w[0] == 0x79) _w[0] = 0x59;
    for (var i = 1; i < _w.length; i++) {
      if (_w[i] == 0x79 && _w.vowelAt(_vowels, i - 1)) _w[i] = 0x59;
    }
  }

  bool _isVowel(int i) => _w.vowelAt(_vowels, i);

  void _markRegions() {
    for (final prefix in _r1Prefixes) {
      if (_w.startsWith(prefix)) {
        _w.p1 = prefix.length;
        _w.p2 = _afterFrom(_w.p1);
        return;
      }
    }
    _w.markR1R2(_vowels);
  }

  int _afterFrom(int from) {
    var i = from;
    while (i < _w.length && !_isVowel(i)) {
      i++;
    }
    while (i < _w.length && _isVowel(i)) {
      i++;
    }
    return i < _w.length ? i + 1 : _w.length;
  }

  void _step0Run() {
    if (_step0.find(_w, _w.length) >= 0) _w.length = _step0.start;
  }

  void _step1aRun() {
    switch (_step1a.find(_w, _w.length)) {
      case 0:
        _w.replaceFrom(_step1a.start, 'ss');
      case 1:
        _w.replaceFrom(_step1a.start, _step1a.start > 1 ? 'i' : 'ie');
      case 2:
        // A vowel that is not the letter just before the s.
        for (var i = 0; i < _w.length - 2; i++) {
          if (_isVowel(i)) {
            _w.length--;
            return;
          }
        }
    }
  }

  bool _containsVowelBefore(int end) {
    for (var i = 0; i < end; i++) {
      if (_isVowel(i)) return true;
    }
    return false;
  }

  void _step1bRun() {
    final group = _step1b.find(_w, _w.length);
    final start = _step1b.start;
    if (group == 0) {
      // proceed, exceed and succeed are left alone: the whole stem is the
      // prefix.
      if (start >= _w.p1 &&
          !_isStem(start, 'proc') &&
          !_isStem(start, 'exc') &&
          !_isStem(start, 'succ')) {
        _w.replaceFrom(start, 'ee');
      }
    } else if (group == 1) {
      // Inning, outing and the like are left alone, and only with "ing".
      if (_w.endsWith('ing')) {
        for (final keep in const [
          'inn',
          'out',
          'cann',
          'herr',
          'earr',
          'even',
        ]) {
          if (_isStem(start, keep)) return;
        }
      }
      // A lone consonant and y before "ing": dying, hying.
      if (start == 2 && _w.endsWith('ing') && _w[1] == 0x79 && !_isVowel(0)) {
        _w.replaceFrom(0, '${String.fromCharCode(_w[0])}ie');
        return;
      }
      if (!_containsVowelBefore(start)) return;
      _w.length = start;
      if (_w.endsWith('at') || _w.endsWith('bl') || _w.endsWith('iz')) {
        _w.append('e');
      } else if (_endsDouble() && !_isVowelDouble()) {
        _w.length--;
      } else if (_w.length == _w.p1 && _endsShortSyllable(_w.length)) {
        _w.append('e');
      }
    }
  }

  /// A double letter after exactly one of a, e, o: add, egg, off.
  bool _isVowelDouble() =>
      _w.length == 3 && (_w[0] == 0x61 || _w[0] == 0x65 || _w[0] == 0x6F);

  /// Whether the word up to [end] is exactly [stem].
  bool _isStem(int end, String stem) =>
      end == stem.length && _w.startsWith(stem);

  bool _endsDouble() {
    final n = _w.length;
    if (n < 2) return false;
    final c = _w[n - 1];
    if (c != _w[n - 2]) return false;
    switch (c) {
      case 0x62: // b
      case 0x64: // d
      case 0x66: // f
      case 0x67: // g
      case 0x6D: // m
      case 0x6E: // n
      case 0x70: // p
      case 0x72: // r
      case 0x74: // t
        return true;
    }
    return false;
  }

  /// Whether the word, up to [end], ends in a short syllable.
  bool _endsShortSyllable(int end) {
    // The words that begin past are the one short syllable of four letters
    // (pasted, pasting).
    if (_w.endsWith('past', end)) return true;
    if (end < 2) return false;
    final last = _w[end - 1];
    if (_isVowel(end - 1)) return false;
    if (end == 2) return _isVowel(end - 2);
    final plain = last != 0x77 && last != 0x78 && last != 0x59;
    return plain && _isVowel(end - 2) && !_isVowel(end - 3);
  }

  void _step1cRun() {
    final n = _w.length;
    if (n < 3) return;
    final c = _w[n - 1];
    if ((c == 0x79 || c == 0x59) && !_isVowel(n - 2)) _w[n - 1] = 0x69;
  }

  void _step2Run() {
    final group = _step2.find(_w, _w.length);
    if (group < 0 || _step2.start < _w.p1) return;
    final start = _step2.start;
    switch (group) {
      case 13: // ogi, after an l
        if (start > 0 && _w[start - 1] == 0x6C) _w.replaceFrom(start, 'og');
      case 16: // li, after a valid ending
        if (start > 0) {
          switch (_w[start - 1]) {
            case 0x63: // c
            case 0x64: // d
            case 0x65: // e
            case 0x67: // g
            case 0x68: // h
            case 0x6B: // k
            case 0x6D: // m
            case 0x6E: // n
            case 0x72: // r
            case 0x74: // t
              _w.length = start;
          }
        }
      default:
        _w.replaceFrom(start, _step2To[group]);
    }
  }

  void _step3Run() {
    final group = _step3.find(_w, _w.length);
    if (group < 0 || _step3.start < _w.p1) return;
    final start = _step3.start;
    switch (group) {
      case 0:
        _w.replaceFrom(start, 'tion');
      case 1:
        _w.replaceFrom(start, 'ate');
      case 2:
        _w.replaceFrom(start, 'al');
      case 3:
        _w.replaceFrom(start, 'ic');
      case 4:
        _w.length = start;
      case 5:
        if (start >= _w.p2) _w.length = start;
    }
  }

  void _step4Run() {
    final group = _step4.find(_w, _w.length);
    if (group < 0 || _step4.start < _w.p2) return;
    final start = _step4.start;
    if (group == 1) {
      if (start > 0 && (_w[start - 1] == 0x73 || _w[start - 1] == 0x74)) {
        _w.length = start;
      }
    } else {
      _w.length = start;
    }
  }

  void _step5Run() {
    final n = _w.length;
    if (n == 0) return;
    final last = _w[n - 1];
    if (last == 0x65) {
      if (n - 1 >= _w.p2 || (n - 1 >= _w.p1 && !_endsShortSyllable(n - 1))) {
        _w.length = n - 1;
      }
    } else if (last == 0x6C && n - 1 >= _w.p2 && n >= 2 && _w[n - 2] == 0x6C) {
      _w.length = n - 1;
    }
  }
}
