/// The Snowball Italian stemmer.
library;

import 'dart:typed_data';

import 'package:niman/src/search/tokens/elision.dart';
import 'package:niman/src/search/tokens/stem_buffer.dart';
import 'package:niman/src/search/tokens/suffix_set.dart';
import 'package:niman/src/search/tokens/word_stemmer.dart';

/// Snowball's Italian stemmer.
final class SnowballItalian implements WordStemmer {
  final StemBuffer _w = StemBuffer();

  static final Uint8List _vowels = vowelTable('aeiouàèìòù');

  static const Set<String> _elisions = {
    'all', 'd', 'dall', 'dell', 'gl', 'l', 'm', 'nell', 'quell', 'quest', //
    's', 'sull', 't', 'tutt', 'un', 'v',
  };

  static final _pronouns = SuffixSet([
    [
      'ci', 'gli', 'la', 'le', 'li', 'lo', 'mi', 'ne', 'si', 'ti', 'vi', //
      'sene', 'gliela', 'gliele', 'glieli', 'glielo', 'gliene', //
      'mela', 'mele', 'meli', 'melo', 'mene', //
      'tela', 'tele', 'teli', 'telo', 'tene', //
      'cela', 'cele', 'celi', 'celo', 'cene', //
      'vela', 'vele', 'veli', 'velo', 'vene',
    ],
  ]);

  static final _beforePronoun = SuffixSet([
    ['ando', 'endo'],
    ['ar', 'er', 'ir'],
  ]);

  static final _standard = SuffixSet([
    [
      'anza', 'anze', 'ico', 'ici', 'ica', 'ice', 'iche', 'ichi', 'ismo', //
      'ismi', 'abile', 'abili', 'ibile', 'ibili', 'ista', 'iste', 'isti', //
      'istà', 'istè', 'istì', 'oso', 'osi', 'osa', 'ose', 'mente', //
      'atrice', 'atrici', 'ante', 'anti',
    ],
    ['azione', 'azioni', 'atore', 'atori'],
    ['logia', 'logie'],
    ['uzione', 'uzioni', 'usione', 'usioni'],
    ['enza', 'enze'],
    ['amento', 'amenti', 'imento', 'imenti'],
    ['amente'],
    ['ità'],
    ['ivo', 'ivi', 'iva', 'ive'],
  ]);

  static final _amenteTail = SuffixSet([
    ['iv'],
    ['os', 'ic', 'abil'],
  ]);

  static final _itaTail = SuffixSet([
    ['abil', 'ic', 'iv'],
  ]);

  static final _verbs = SuffixSet([
    [
      'ammo', 'ando', 'ano', 'are', 'arono', 'asse', 'assero', 'assi', //
      'assimo', 'ata', 'ate', 'ati', 'ato', 'ava', 'avamo', 'avano', //
      'avate', 'avi', 'avo', 'emmo', 'enda', 'ende', 'endi', 'endo', //
      'erà', 'erai', 'eranno', 'ere', 'erebbe', 'erebbero', 'erei', //
      'eremmo', 'eremo', 'ereste', 'eresti', 'erete', 'erò', 'erono', //
      'essero', 'ete', 'eva', 'evano', 'evate', 'evi', 'evo', 'Yamo', //
      'evamo',
      'ivamo',
      'iamo',
      'immo',
      'irà',
      'irai',
      'iranno',
      'ire',
      'irebbe', //
      'irebbero', 'irei', 'iremmo', 'iremo', 'ireste', 'iresti', //
      'irete', 'irò', 'irono', 'isca', 'iscano', 'isce', 'isci', //
      'isco', 'iscono', 'issero', 'ita', 'ite', 'iti', 'ito', 'iva', //
      'ivano', 'ivate', 'ivi', 'ivo', 'ono', 'uta', 'ute', 'uti', //
      'uto', 'ar', 'ir',
    ],
  ]);

  @override
  String stem(String word) {
    _w.load(stripElision(word, _elisions));
    _prelude();
    _markRegions();
    _attachedPronoun();
    if (!_standardSuffix()) _verbSuffix();
    _vowelSuffix();
    for (var i = 0; i < _w.length; i++) {
      if (_w[i] == 0x49) {
        _w[i] = 0x69;
      } else if (_w[i] == 0x55) {
        _w[i] = 0x75;
      }
    }
    return _w.toString();
  }

  bool _vowelAt(int i) => _w.vowelAt(_vowels, i);

  void _prelude() {
    final n = _w.length;
    for (var i = 0; i < n; i++) {
      switch (_w[i]) {
        case 0xE1:
          _w[i] = 0xE0;
        case 0xE9:
          _w[i] = 0xE8;
        case 0xED:
          _w[i] = 0xEC;
        case 0xF3:
          _w[i] = 0xF2;
        case 0xFA:
          _w[i] = 0xF9;
        case 0x71:
          if (i + 1 < n && _w[i + 1] == 0x75) _w[i + 1] = 0x55;
      }
    }
    for (var i = 0; i + 2 < n; i++) {
      if (!_vowelAt(i) || !_vowelAt(i + 2)) continue;
      if (_w[i + 1] == 0x75) {
        _w[i + 1] = 0x55;
      } else if (_w[i + 1] == 0x69) {
        _w[i + 1] = 0x49;
      }
    }
  }

  void _markRegions() {
    _w.pv = _w.startsWith('divan') ? 5 : _w.markRv(_vowels);
    _w.markR1R2(_vowels);
  }

  void _attachedPronoun() {
    if (_pronouns.find(_w, _w.length) < 0) return;
    final start = _pronouns.start;
    final group = _beforePronoun.find(_w, start, _w.pv);
    if (group == 0) {
      _w.length = start;
    } else if (group == 1) {
      _w.replaceFrom(start, 'e');
    }
  }

  /// Deletes the suffix of the word at [start] when it is in [region].
  bool _deleteIf(int start, int region) {
    if (start < region) return false;
    _w.length = start;
    return true;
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
        if (_w.endsWith('ic') && _w.length - 2 >= _w.p2) _w.length -= 2;
        return true;
      case 2:
        if (start < _w.p2) return false;
        _w.replaceFrom(start, 'log');
        return true;
      case 3:
        if (start < _w.p2) return false;
        _w.replaceFrom(start, 'u');
        return true;
      case 4:
        if (start < _w.p2) return false;
        _w.replaceFrom(start, 'ente');
        return true;
      case 5:
        return _deleteIf(start, _w.pv);
      case 6:
        if (!_deleteIf(start, _w.p1)) return false;
        final tail = _amenteTail.find(_w, _w.length);
        if (tail < 0 || !_deleteIf(_amenteTail.start, _w.p2)) return true;
        if (tail == 0 && _w.endsWith('at') && _w.length - 2 >= _w.p2) {
          _w.length -= 2;
        }
        return true;
      case 7:
        if (!_deleteIf(start, _w.p2)) return false;
        if (_itaTail.find(_w, _w.length) >= 0) {
          _deleteIf(_itaTail.start, _w.p2);
        }
        return true;
      default:
        if (!_deleteIf(start, _w.p2)) return false;
        if (_w.endsWith('at') && _w.length - 2 >= _w.p2) {
          _w.length -= 2;
          if (_w.endsWith('ic') && _w.length - 2 >= _w.p2) _w.length -= 2;
        }
        return true;
    }
  }

  void _verbSuffix() {
    if (_verbs.find(_w, _w.length, _w.pv) >= 0) _w.length = _verbs.start;
  }

  void _vowelSuffix() {
    final n = _w.length;
    if (n > 0 && n - 1 >= _w.pv) {
      switch (_w[n - 1]) {
        case 0x61: // a
        case 0x65: // e
        case 0x69: // i
        case 0x6F: // o
        case 0xE0:
        case 0xE8:
        case 0xEC:
        case 0xF2:
          _w.length = n - 1;
          if (_w.length > 0 &&
              _w.length - 1 >= _w.pv &&
              _w[_w.length - 1] == 0x69) {
            _w.length--;
          }
      }
    }
    final m = _w.length;
    if (m >= 2 && m - 2 >= _w.pv && _w[m - 1] == 0x68) {
      if (_w[m - 2] == 0x63 || _w[m - 2] == 0x67) _w.length = m - 1;
    }
  }
}
