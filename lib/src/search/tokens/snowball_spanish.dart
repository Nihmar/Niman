/// The Snowball Spanish stemmer.
library;

import 'dart:typed_data';

import 'package:niman/src/search/tokens/stem_buffer.dart';
import 'package:niman/src/search/tokens/suffix_set.dart';
import 'package:niman/src/search/tokens/word_stemmer.dart';

/// Snowball's Spanish stemmer.
final class SnowballSpanish implements WordStemmer {
  final StemBuffer _w = StemBuffer();

  static final Uint8List _vowels = vowelTable('aeiouáéíóúü');

  static final _pronouns = SuffixSet([
    [
      'me', 'se', 'sela', 'selo', 'selas', 'selos', 'la', 'le', 'lo', //
      'las', 'les', 'los', 'nos',
    ],
  ]);

  static final _beforePronoun = SuffixSet([
    ['iéndo'],
    ['ándo'],
    ['ér'],
    ['ár'],
    ['ír'],
    ['ando', 'iendo', 'ar', 'er', 'ir'],
    ['yendo'],
  ]);

  static final _standard = SuffixSet([
    [
      'anza', 'anzas', 'ico', 'ica', 'icos', 'icas', 'ismo', 'ismos', //
      'able', 'ables', 'ible', 'ibles', 'ista', 'istas', 'oso', 'osa', //
      'osos', 'osas', 'amiento', 'amientos', 'imiento', 'imientos',
    ],
    [
      'adora',
      'ador',
      'ación',
      'acion',
      'adoras',
      'adores',
      'aciones',
      'ante', //
      'antes', 'ancia', 'ancias',
    ],
    ['logía', 'logías'],
    ['ución', 'ucion', 'uciones'],
    ['encia', 'encias'],
    ['amente'],
    ['mente'],
    ['idad', 'idades'],
    ['iva', 'ivo', 'ivas', 'ivos'],
  ]);

  static final _amenteTail = SuffixSet([
    ['iv'],
    ['os', 'ic', 'ad'],
  ]);

  static final _menteTail = SuffixSet([
    ['ante', 'able', 'ible'],
  ]);

  static final _idadTail = SuffixSet([
    ['abil', 'ic', 'iv'],
  ]);

  static final _yVerbs = SuffixSet([
    [
      'ya', 'ye', 'yan', 'yen', 'yeron', 'yendo', 'yo', 'yó', 'yas', //
      'yes', 'yais', 'yamos',
    ],
  ]);

  static final _verbs = SuffixSet([
    ['en', 'es', 'éis', 'emos'],
    [
      'arían', 'arías', 'arán', 'arás', 'aríais', 'aría', 'aréis', //
      'aríamos', 'aremos', 'ará', 'aré', 'erían', 'erías', 'erán', //
      'erás', 'eríais', 'ería', 'eréis', 'eríamos', 'eremos', 'erá', //
      'eré', 'irían', 'irías', 'irán', 'irás', 'iríais', 'iría', //
      'iréis', 'iríamos', 'iremos', 'irá', 'iré', 'aba', 'ada', 'ida', //
      'ía', 'ara', 'iera', 'ad', 'ed', 'id', 'ase', 'iese', 'aste', //
      'iste', 'an', 'aban', 'ían', 'aran', 'ieran', 'asen', 'iesen', //
      'aron', 'ieron', 'ado', 'ido', 'ando', 'iendo', 'ió', 'ar', 'er', //
      'ir', 'as', 'abas', 'adas', 'idas', 'ías', 'aras', 'ieras', //
      'ases', 'ieses', 'ís', 'áis', 'abais', 'íais', 'arais', //
      'ierais', 'aseis', 'ieseis', 'asteis', 'isteis', 'ados', 'idos', //
      'amos', 'ábamos', 'íamos', 'imos', 'áramos', 'iéramos', //
      'iésemos', 'ásemos',
    ],
  ]);

  static final _residual = SuffixSet([
    ['os', 'a', 'o', 'á', 'í', 'ó'],
    ['e', 'é'],
  ]);

  @override
  String stem(String word) {
    _w.load(word);
    _w.pv = _w.markRv(_vowels);
    _w.markR1R2(_vowels);
    _attachedPronoun();
    if (!_standardSuffix() && !_yVerbSuffix()) _verbSuffix();
    _residualSuffix();
    for (var i = 0; i < _w.length; i++) {
      switch (_w[i]) {
        case 0xE1:
          _w[i] = 0x61;
        case 0xE9:
          _w[i] = 0x65;
        case 0xED:
          _w[i] = 0x69;
        case 0xF3:
          _w[i] = 0x6F;
        case 0xFA:
          _w[i] = 0x75;
      }
    }
    return _w.toString();
  }

  void _attachedPronoun() {
    if (_pronouns.find(_w, _w.length) < 0) return;
    final pronoun = _pronouns.start;
    final group = _beforePronoun.find(_w, pronoun, _w.pv);
    if (group < 0) return;
    final start = _beforePronoun.start;
    switch (group) {
      case 0:
        _w.replaceFrom(start, 'iendo');
      case 1:
        _w.replaceFrom(start, 'ando');
      case 2:
        _w.replaceFrom(start, 'er');
      case 3:
        _w.replaceFrom(start, 'ar');
      case 4:
        _w.replaceFrom(start, 'ir');
      case 5:
        _w.length = pronoun;
      case 6:
        if (start > 0 && _w[start - 1] == 0x75) _w.length = pronoun;
    }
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
        return _replaceIf(start, _w.p2, 'log');
      case 3:
        return _replaceIf(start, _w.p2, 'u');
      case 4:
        return _replaceIf(start, _w.p2, 'ente');
      case 5:
        if (!_deleteIf(start, _w.p1)) return false;
        final tail = _amenteTail.find(_w, _w.length);
        if (tail < 0 || !_deleteIf(_amenteTail.start, _w.p2)) return true;
        if (tail == 0 && _w.endsWith('at') && _w.length - 2 >= _w.p2) {
          _w.length -= 2;
        }
        return true;
      case 6:
        if (!_deleteIf(start, _w.p2)) return false;
        if (_menteTail.find(_w, _w.length) >= 0) {
          _deleteIf(_menteTail.start, _w.p2);
        }
        return true;
      case 7:
        if (!_deleteIf(start, _w.p2)) return false;
        if (_idadTail.find(_w, _w.length) >= 0) {
          _deleteIf(_idadTail.start, _w.p2);
        }
        return true;
      default:
        if (!_deleteIf(start, _w.p2)) return false;
        if (_w.endsWith('at') && _w.length - 2 >= _w.p2) _w.length -= 2;
        return true;
    }
  }

  bool _yVerbSuffix() {
    if (_yVerbs.find(_w, _w.length, _w.pv) < 0) return false;
    final start = _yVerbs.start;
    if (start == 0 || _w[start - 1] != 0x75) return false;
    _w.length = start;
    return true;
  }

  void _verbSuffix() {
    final group = _verbs.find(_w, _w.length, _w.pv);
    if (group < 0) return;
    _w.length = _verbs.start;
    if (group == 0 && _w.endsWith('gu')) _w.length--;
  }

  void _residualSuffix() {
    final group = _residual.find(_w, _w.length, _w.pv);
    if (group < 0) return;
    _w.length = _residual.start;
    if (group == 1 && _w.endsWith('gu') && _w.length - 1 >= _w.pv) {
      _w.length--;
    }
  }
}
