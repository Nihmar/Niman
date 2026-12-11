/// The Snowball French stemmer.
library;

import 'dart:typed_data';

import 'package:niman/src/search/tokens/elision.dart';
import 'package:niman/src/search/tokens/stem_buffer.dart';
import 'package:niman/src/search/tokens/suffix_set.dart';
import 'package:niman/src/search/tokens/word_stemmer.dart';

/// Snowball's French stemmer. While a word is stemmed, a `u`, `i` or `y`
/// between vowels is `U`, `I` or `Y` (a consonant), and a diaeresis is an
/// `H` in front of its vowel, as the algorithm has it.
final class SnowballFrench implements WordStemmer {
  final StemBuffer _w = StemBuffer();

  static final Uint8List _vowels = vowelTable('aeiouyâàëéêèïîôûù');

  static const Set<String> _elisions = {
    'z',
    'c',
    'd',
    'j',
    'l',
    'm',
    'n',
    'qu',
    's',
    't',
  };

  static final _standard = SuffixSet([
    [
      'ance', 'iqUe', 'isme', 'able', 'iste', 'eux', 'ances', 'iqUes', //
      'ismes', 'ables', 'istes',
    ],
    ['atrice', 'ateur', 'ation', 'atrices', 'ateurs', 'ations'],
    ['logie', 'logies'],
    ['usion', 'ution', 'usions', 'utions'],
    ['ence', 'ences'],
    ['ement', 'ements'],
    ['ité', 'ités'],
    ['if', 'ive', 'ifs', 'ives'],
    ['eaux'],
    ['aux'],
    ['euse', 'euses'],
    ['issement', 'issements'],
    ['amment'],
    ['emment'],
    ['ment', 'ments'],
    ['oux'],
  ]);

  static final _ementTail = SuffixSet([
    ['iv'],
    ['eus'],
    ['abl', 'iqU'],
    ['ièr', 'Ièr'],
  ]);

  static final _iteTail = SuffixSet([
    ['abil'],
    ['ic'],
    ['iv'],
  ]);

  static final _iVerbs = SuffixSet([
    [
      'îmes', 'ît', 'îtes', 'i', 'ie', 'ies', 'ir', 'ira', 'irai', //
      'iraIent', 'irais', 'irait', 'iras', 'irent', 'irez', 'iriez', //
      'irions', 'irons', 'iront', 'is', 'issaIent', 'issais', 'issait', //
      'issant', 'issante', 'issantes', 'issants', 'isse', 'issent', //
      'isses', 'issez', 'issiez', 'issions', 'issons', 'it',
    ],
  ]);

  static final _verbs = SuffixSet([
    ['ions'],
    [
      'é', 'ée', 'ées', 'és', 'èrent', 'er', 'era', 'erai', 'eraIent', //
      'erais', 'erait', 'eras', 'erez', 'eriez', 'erions', 'erons', //
      'eront', 'ez', 'iez',
    ],
    [
      'âmes', 'ât', 'âtes', 'a', 'ai', 'aIent', 'ait', 'ant', //
      'ante', 'antes', 'ants', 'as', 'asse', 'assent', 'asses', //
      'assiez', 'assions',
    ],
    ['ais', 'aise', 'aises'],
    ['eais'],
  ]);

  static final _residual = SuffixSet([
    ['ion'],
    ['ier', 'ière', 'Ier', 'Ière'],
    ['e'],
  ]);

  @override
  String stem(String word) {
    _w.load(stripElision(word, _elisions));
    _prelude();
    _markRegions();
    final stepOne = _standardSuffix() || _iVerbSuffix() || _verbSuffix();
    if (stepOne) {
      final n = _w.length;
      if (n > 0 && _w[n - 1] == 0x59) {
        _w[n - 1] = 0x69;
      } else if (n > 0 && _w[n - 1] == 0xE7) {
        _w[n - 1] = 0x63;
      }
    } else {
      _residualSuffix();
    }
    _unDouble();
    _unAccent();
    return _postlude();
  }

  bool _vowelAt(int i) => _w.vowelAt(_vowels, i);

  void _prelude() {
    var i = 0;
    while (i < _w.length) {
      final c = _w[i];
      final hasNext = i + 1 < _w.length;
      if (hasNext && _vowelAt(i)) {
        final next = _w[i + 1];
        if (next == 0x75 && i + 2 < _w.length && _vowelAt(i + 2)) {
          _w[i + 1] = 0x55;
        } else if (next == 0x69 && i + 2 < _w.length && _vowelAt(i + 2)) {
          _w[i + 1] = 0x49;
        } else if (next == 0x79) {
          _w[i + 1] = 0x59;
        }
      }
      if (c == 0xEB || c == 0xEF) {
        // A diaeresis becomes an H before its plain vowel.
        final rest = <int>[for (var k = i + 1; k < _w.length; k++) _w[k]];
        _w
          ..length = i
          ..append('H')
          ..append(c == 0xEB ? 'e' : 'i')
          ..append(String.fromCharCodes(rest));
        i += 2;
        continue;
      }
      if (_w[i] == 0x79 && hasNext && _vowelAt(i + 1)) {
        _w[i] = 0x59;
      } else if (c == 0x71 && hasNext && _w[i + 1] == 0x75) {
        _w[i + 1] = 0x55;
      }
      i++;
    }
  }

  void _markRegions() {
    final n = _w.length;
    var pv = n;
    if (n >= 3 && _vowelAt(0) && _vowelAt(1)) {
      pv = 3;
    } else if (_w.startsWith('par') ||
        _w.startsWith('col') ||
        _w.startsWith('tap')) {
      pv = 3;
    } else if (n >= 3 && _w[0] == 0x6E && _w[1] == 0x69 && _vowelAt(2)) {
      pv = 3;
    } else {
      var i = 1;
      while (i < n && !_vowelAt(i)) {
        i++;
      }
      if (i < n) pv = i + 1;
    }
    _w.pv = pv;
    _w.markR1R2(_vowels);
  }

  bool _deleteIf(int start, int region) {
    if (start < region) return false;
    _w.length = start;
    return true;
  }

  bool _replaceIf(int start, int region, String text) {
    if (start < region) return false;
    _w.replaceFrom(start, text);
    return true;
  }

  /// [suffix] at the end of the word, deleted when in R2, else replaced
  /// by [instead].
  void _deleteOr(String suffix, String? instead) {
    final start = _w.length - suffix.length;
    if (start >= _w.p2) {
      _w.length = start;
    } else if (instead != null) {
      _w.replaceFrom(start, instead);
    }
  }

  bool _standardSuffix() {
    final group = _standard.find(_w, _w.length);
    if (group < 0) return false;
    final start = _standard.start;
    switch (group) {
      case 0:
        return _deleteIf(start, _w.p2);
      case 1:
        if (!_deleteIf(start, _w.p2)) return false;
        if (_w.endsWith('ic')) _deleteOr('ic', 'iqU');
        return true;
      case 2:
        return _replaceIf(start, _w.p2, 'log');
      case 3:
        return _replaceIf(start, _w.p2, 'u');
      case 4:
        return _replaceIf(start, _w.p2, 'ent');
      case 5:
        return _ement(start);
      case 6:
        if (!_deleteIf(start, _w.p2)) return false;
        switch (_iteTail.find(_w, _w.length)) {
          case 0:
            _deleteOr('abil', 'abl');
          case 1:
            _deleteOr('ic', 'iqU');
          case 2:
            _deleteIf(_iteTail.start, _w.p2);
        }
        return true;
      case 7:
        if (!_deleteIf(start, _w.p2)) return false;
        if (_w.endsWith('at') && _w.length - 2 >= _w.p2) {
          _w.length -= 2;
          if (_w.endsWith('ic')) _deleteOr('ic', 'iqU');
        }
        return true;
      case 8:
        _w.replaceFrom(start, 'eau');
        return true;
      case 9:
        return _replaceIf(start, _w.p1, 'al');
      case 10:
        if (start >= _w.p2) {
          _w.length = start;
          return true;
        }
        return _replaceIf(start, _w.p1, 'eux');
      case 11:
        if (start < _w.p1 || start == 0 || _vowelAt(start - 1)) return false;
        _w.length = start;
        return true;
      case 12:
        if (start >= _w.pv) _w.replaceFrom(start, 'ant');
        return false;
      case 13:
        if (start >= _w.pv) _w.replaceFrom(start, 'ent');
        return false;
      case 14:
        if (start > 0 && _vowelAt(start - 1) && start - 1 >= _w.pv) {
          _w.length = start;
        }
        return false;
      default:
        // Plural of bijou, chou, genou: after b, h, j, l, n or p only.
        if (start == 0 ||
            !'bhjlnp'.contains(String.fromCharCode(_w[start - 1]))) {
          return false;
        }
        _w.replaceFrom(start, 'ou');
        return true;
    }
  }

  bool _ement(int start) {
    if (start < _w.pv) return false;
    _w.length = start;
    final tail = _ementTail.find(_w, _w.length);
    if (tail < 0) return true;
    final at = _ementTail.start;
    switch (tail) {
      case 0:
        if (_deleteIf(at, _w.p2) &&
            _w.endsWith('at') &&
            _w.length - 2 >= _w.p2) {
          _w.length -= 2;
        }
      case 1:
        if (at >= _w.p2) {
          _w.length = at;
        } else if (at >= _w.p1) {
          _w.replaceFrom(at, 'eux');
        }
      case 2:
        _deleteIf(at, _w.p2);
      default:
        _replaceIf(at, _w.pv, 'i');
    }
    return true;
  }

  bool _iVerbSuffix() {
    if (_iVerbs.find(_w, _w.length, _w.pv) < 0) return false;
    final start = _iVerbs.start;
    if (start - 1 < _w.pv || _vowelAt(start - 1) || _w[start - 1] == 0x48) {
      return false;
    }
    _w.length = start;
    return true;
  }

  bool _verbSuffix() {
    final group = _verbs.find(_w, _w.length, _w.pv);
    if (group < 0) return false;
    final start = _verbs.start;
    switch (group) {
      case 0:
        return _deleteIf(start, _w.p2);
      case 2:
        // An e before it, in RV, goes with it.
        _w.length = start;
        if (_w.endsWith('e') && _w.length - 1 >= _w.pv) _w.length--;
      case 3:
        // Kept after al (one letter before it), auv and épl: calais,
        // mauvais, déplais.
        if (_w.endsWith('auv', start) ||
            _w.endsWith('épl', start) ||
            (start == 3 && _w.endsWith('al', start))) {
          return false;
        }
        _w.length = start;
      default:
        _w.length = start;
    }
    return true;
  }

  void _residualSuffix() {
    var n = _w.length;
    if (n >= 2 && _w[n - 1] == 0x73) {
      final before = _w[n - 2];
      const keep = [0x61, 0x6F, 0x75, 0xE8, 0x73];
      final plainI = before == 0x69 && !(n >= 3 && _w[n - 3] == 0x48);
      if (!keep.contains(before) && !plainI) {
        _w.length = n - 1;
        n--;
      }
    }
    final group = _residual.find(_w, _w.length, _w.pv);
    if (group < 0) return;
    final start = _residual.start;
    switch (group) {
      case 0:
        if (start >= _w.p2 &&
            start > 0 &&
            (_w[start - 1] == 0x73 || _w[start - 1] == 0x74)) {
          _w.length = start;
        }
      case 1:
        _w.replaceFrom(start, 'i');
      default:
        _w.length = start;
    }
  }

  void _unDouble() {
    if (_w.endsWith('enn') ||
        _w.endsWith('onn') ||
        _w.endsWith('ett') ||
        _w.endsWith('ell') ||
        _w.endsWith('eill')) {
      _w.length--;
    }
  }

  void _unAccent() {
    var i = _w.length;
    while (i > 0 && !_vowelAt(i - 1)) {
      i--;
    }
    // At least one non-vowel closes the word, and é or è stands before it.
    if (i == _w.length || i == 0) return;
    final c = _w[i - 1];
    if (c == 0xE9 || c == 0xE8) _w[i - 1] = 0x65;
  }

  String _postlude() {
    final out = StringBuffer();
    var i = 0;
    while (i < _w.length) {
      final c = _w[i];
      if (c == 0x48) {
        if (i + 1 < _w.length && _w[i + 1] == 0x65) {
          out.writeCharCode(0xEB);
          i += 2;
          continue;
        }
        if (i + 1 < _w.length && _w[i + 1] == 0x69) {
          out.writeCharCode(0xEF);
          i += 2;
          continue;
        }
        i++;
        continue;
      }
      out.writeCharCode(switch (c) {
        0x49 => 0x69,
        0x55 => 0x75,
        0x59 => 0x79,
        _ => c,
      });
      i++;
    }
    return out.toString();
  }
}
