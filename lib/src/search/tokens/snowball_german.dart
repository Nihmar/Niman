/// The Snowball German stemmer.
library;

import 'dart:typed_data';

import 'package:niman/src/search/tokens/stem_buffer.dart';
import 'package:niman/src/search/tokens/suffix_set.dart';
import 'package:niman/src/search/tokens/word_stemmer.dart';

/// Snowball's German stemmer. While a word is stemmed, a `u` or `y` between
/// vowels is `U` or `Y` (a consonant), as the algorithm has it.
final class SnowballGerman implements WordStemmer {
  final StemBuffer _w = StemBuffer();

  static final Uint8List _vowels = vowelTable('aeiouyäöü');

  static final _step1 = SuffixSet([
    ['em'],
    ['ern', 'er'],
    ['e', 'en', 'es'],
    ['s'],
    ['erin', 'erinnen'],
    ['ln', 'lns'],
  ]);

  static final _step2 = SuffixSet([
    ['en', 'er', 'est'],
    ['st'],
    ['et'],
  ]);

  static final _step3 = SuffixSet([
    ['end', 'ung'],
    ['ig', 'ik', 'isch'],
    ['lich', 'heit'],
    ['keit'],
  ]);

  static const List<String> _notBeforeEt = [
    'geordn',
    'intern',
    'plan',
    'tick',
    'tr',
  ];

  @override
  String stem(String word) {
    _prelude(word);
    _w.markR1R2(_vowels);
    if (_w.p1 < 3) _w.p1 = 3;
    _stepOne();
    _stepTwo();
    _stepThree();
    _stepFour();
    return _postlude();
  }

  void _prelude(String word) {
    _w.load(word);
    for (var i = 1; i + 1 < _w.length; i++) {
      if ((_w[i] == 0x75 || _w[i] == 0x79) &&
          _w.vowelAt(_vowels, i - 1) &&
          _w.vowelAt(_vowels, i + 1)) {
        _w[i] = _w[i] == 0x75 ? 0x55 : 0x59;
      }
    }
    final spelled = _w.toString();
    _w.load('');
    var i = 0;
    while (i < spelled.length) {
      final c = spelled.codeUnitAt(i);
      final next = i + 1 < spelled.length ? spelled.codeUnitAt(i + 1) : 0;
      if (c == 0xDF) {
        _w.append('ss');
      } else if (c == 0x61 && next == 0x65) {
        _w.append('ä');
        i++;
      } else if (c == 0x6F && next == 0x65) {
        _w.append('ö');
        i++;
      } else if (c == 0x75 && next == 0x65) {
        _w.append('ü');
        i++;
      } else if (c == 0x71 && next == 0x75) {
        _w.append('qu');
        i++;
      } else {
        _w.append(spelled[i]);
      }
      i++;
    }
  }

  String _postlude() {
    for (var i = 0; i < _w.length; i++) {
      switch (_w[i]) {
        case 0x55:
          _w[i] = 0x75;
        case 0x59:
          _w[i] = 0x79;
        case 0xE4:
          _w[i] = 0x61;
        case 0xF6:
          _w[i] = 0x6F;
        case 0xFC:
          _w[i] = 0x75;
      }
    }
    return _w.toString();
  }

  static bool _sEnding(int c) => 'bdfghklmnrt'.contains(String.fromCharCode(c));

  static bool _stEnding(int c) => 'bdfghklmnt'.contains(String.fromCharCode(c));

  static bool _etEnding(int c) =>
      'dfgklmnrstzUä'.contains(String.fromCharCode(c));

  void _stepOne() {
    final group = _step1.find(_w, _w.length);
    if (group < 0) return;
    final start = _step1.start;
    if (start < _w.p1) return;
    switch (group) {
      case 0:
        if (!_w.endsWith('syst', start)) _w.length = start;
      case 1:
      case 4:
        _w.length = start;
      case 2:
        _w.length = start;
        if (_w.endsWith('niss')) _w.length--;
      case 3:
        if (start > 0 && _sEnding(_w[start - 1])) _w.length = start;
      default:
        _w.replaceFrom(start, 'l');
    }
  }

  void _stepTwo() {
    final group = _step2.find(_w, _w.length);
    if (group < 0) return;
    final start = _step2.start;
    if (start < _w.p1) return;
    switch (group) {
      case 0:
        _w.length = start;
      case 1:
        if (start >= 4 && _stEnding(_w[start - 1])) _w.length = start;
      default:
        if (start == 0 || !_etEnding(_w[start - 1])) return;
        for (final stem in _notBeforeEt) {
          if (_w.endsWith(stem, start)) return;
        }
        _w.length = start;
    }
  }

  /// Step 4: the apostrophe of a name (`marx'sch`, `joyce'`), when two
  /// letters remain.
  void _stepFour() {
    for (final tail in const ["'sch", "'s", "'"]) {
      if (_w.endsWith(tail)) {
        if (_w.length - tail.length >= 2) _w.length -= tail.length;
        return;
      }
    }
  }

  void _stepThree() {
    final group = _step3.find(_w, _w.length);
    if (group < 0) return;
    final start = _step3.start;
    if (start < _w.p2) return;
    switch (group) {
      case 0:
        _w.length = start;
        if (_w.endsWith('ig') &&
            _w.length - 2 >= _w.p2 &&
            !(_w.length >= 3 && _w[_w.length - 3] == 0x65)) {
          _w.length -= 2;
        }
      case 1:
        if (start > 0 && _w[start - 1] == 0x65) return;
        _w.length = start;
      case 2:
        _w.length = start;
        if ((_w.endsWith('er') || _w.endsWith('en')) &&
            _w.length - 2 >= _w.p1) {
          _w.length -= 2;
        }
      default:
        _w.length = start;
        if (_w.endsWith('lich') && _w.length - 4 >= _w.p2) {
          _w.length -= 4;
        } else if (_w.endsWith('ig') && _w.length - 2 >= _w.p2) {
          _w.length -= 2;
        }
    }
  }
}
