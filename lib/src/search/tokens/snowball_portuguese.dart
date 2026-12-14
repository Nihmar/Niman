/// The Snowball Portuguese stemmer.
library;

import 'dart:typed_data';

import 'package:niman/src/search/tokens/stem_buffer.dart';
import 'package:niman/src/search/tokens/suffix_set.dart';
import 'package:niman/src/search/tokens/word_stemmer.dart';

/// Snowball's Portuguese stemmer. The nasal vowels ã and õ are written
/// `a~` and `o~` while a word is being stemmed, as the algorithm has it.
final class SnowballPortuguese implements WordStemmer {
  final StemBuffer _w = StemBuffer();

  static final Uint8List _vowels = vowelTable('aeiouáéíóúâêô');

  static final _standard = SuffixSet([
    [
      'eza', 'ezas', 'ico', 'ica', 'icos', 'icas', 'ismo', 'ismos', //
      'ável', 'ível', 'ista', 'istas', 'oso', 'osa', 'osos', 'osas', //
      'amento', 'amentos', 'imento', 'imentos', 'adora', 'ador', //
      'aça~o', 'adoras', 'adores', 'aço~es', 'ante', 'antes', 'ância',
    ],
    ['logia', 'logias'],
    ['uça~o', 'uço~es'],
    ['ência', 'ências'],
    ['amente'],
    ['mente'],
    ['idade', 'idades'],
    ['iva', 'ivo', 'ivas', 'ivos'],
    ['ira', 'iras'],
  ]);

  static final _amenteTail = SuffixSet([
    ['iv'],
    ['os', 'ic', 'ad'],
  ]);

  static final _menteTail = SuffixSet([
    ['ante', 'avel', 'ível'],
  ]);

  static final _idadeTail = SuffixSet([
    ['abil', 'ic', 'iv'],
  ]);

  static final _verbs = SuffixSet([
    [
      'ada', 'ida', 'ia', 'aria', 'eria', 'iria', 'ará', 'ara', 'erá', //
      'era', 'irá', 'ava', 'asse', 'esse', 'isse', 'aste', 'este', //
      'iste', 'ei', 'arei', 'erei', 'irei', 'am', 'iam', 'ariam', //
      'eriam', 'iriam', 'aram', 'eram', 'iram', 'avam', 'em', 'arem', //
      'erem', 'irem', 'assem', 'essem', 'issem', 'ado', 'ido', 'ando', //
      'endo', 'indo', 'ara~o', 'era~o', 'ira~o', 'ar', 'er', 'ir', //
      'as', 'adas', 'idas', 'ias', 'arias', 'erias', 'irias', 'arás', //
      'aras', 'erás', 'eras', 'irás', 'avas', 'es', 'ardes', 'erdes', //
      'irdes', 'ares', 'eres', 'ires', 'asses', 'esses', 'isses', //
      'astes', 'estes', 'istes', 'is', 'ais', 'eis', 'íeis', 'aríeis', //
      'eríeis', 'iríeis', 'áreis', 'areis', 'éreis', 'ereis', 'íreis', //
      'ireis', 'ásseis', 'ésseis', 'ísseis', 'áveis', 'ados', 'idos', //
      'ámos', 'amos', 'íamos', 'aríamos', 'eríamos', 'iríamos', //
      'áramos', 'éramos', 'íramos', 'ávamos', 'emos', 'aremos', //
      'eremos', 'iremos', 'ássemos', 'êssemos', 'íssemos', 'imos', //
      'armos', 'ermos', 'irmos', 'eu', 'iu', 'ou', 'ira', 'iras',
    ],
  ]);

  static final _residual = SuffixSet([
    ['os', 'a', 'i', 'o', 'á', 'í', 'ó'],
  ]);

  @override
  String stem(String word) {
    _prelude(word);
    _w.pv = _w.markRv(_vowels);
    _w.markR1R2(_vowels);
    if (_standardSuffix() || _verbSuffix()) {
      // Step 3: an i after c, in RV.
      final n = _w.length;
      if (n >= 2 && _w[n - 1] == 0x69 && _w[n - 2] == 0x63 && n - 1 >= _w.pv) {
        _w.length = n - 1;
      }
    } else {
      _residualSuffix();
    }
    _residualForm();
    return _postlude();
  }

  void _prelude(String word) {
    _w.load('');
    for (var i = 0; i < word.length; i++) {
      final c = word.codeUnitAt(i);
      if (c == 0xE3) {
        _w.append('a~');
      } else if (c == 0xF5) {
        _w.append('o~');
      } else {
        _w.append(word[i]);
      }
    }
  }

  String _postlude() {
    final out = StringBuffer();
    for (var i = 0; i < _w.length; i++) {
      final c = _w[i];
      if (c == 0x7E && i > 0 && (_w[i - 1] == 0x61 || _w[i - 1] == 0x6F)) {
        continue;
      }
      if (c == 0x61 && i + 1 < _w.length && _w[i + 1] == 0x7E) {
        out.writeCharCode(0xE3);
      } else if (c == 0x6F && i + 1 < _w.length && _w[i + 1] == 0x7E) {
        out.writeCharCode(0xF5);
      } else {
        out.writeCharCode(c);
      }
    }
    return out.toString();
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
        return _replaceIf(start, _w.p2, 'log');
      case 2:
        return _replaceIf(start, _w.p2, 'u');
      case 3:
        return _replaceIf(start, _w.p2, 'ente');
      case 4:
        if (!_deleteIf(start, _w.p1)) return false;
        final tail = _amenteTail.find(_w, _w.length);
        if (tail < 0 || !_deleteIf(_amenteTail.start, _w.p2)) return true;
        if (tail == 0 && _w.endsWith('at') && _w.length - 2 >= _w.p2) {
          _w.length -= 2;
        }
        return true;
      case 5:
        if (!_deleteIf(start, _w.p2)) return false;
        if (_menteTail.find(_w, _w.length) >= 0) {
          _deleteIf(_menteTail.start, _w.p2);
        }
        return true;
      case 6:
        if (!_deleteIf(start, _w.p2)) return false;
        if (_idadeTail.find(_w, _w.length) >= 0) {
          _deleteIf(_idadeTail.start, _w.p2);
        }
        return true;
      case 7:
        if (!_deleteIf(start, _w.p2)) return false;
        if (_w.endsWith('at') && _w.length - 2 >= _w.p2) _w.length -= 2;
        return true;
      default:
        if (start < _w.pv || start == 0 || _w[start - 1] != 0x65) return false;
        _w.replaceFrom(start, 'ir');
        return true;
    }
  }

  bool _verbSuffix() {
    if (_verbs.find(_w, _w.length, _w.pv) < 0) return false;
    _w.length = _verbs.start;
    return true;
  }

  void _residualSuffix() {
    if (_residual.find(_w, _w.length, _w.pv) >= 0) _w.length = _residual.start;
  }

  void _residualForm() {
    final n = _w.length;
    if (n == 0) return;
    final last = _w[n - 1];
    if (last == 0xE7) {
      _w[n - 1] = 0x63;
    } else if ((last == 0x65 || last == 0xE9 || last == 0xEA) &&
        n - 1 >= _w.pv) {
      _w.length = n - 1;
      final m = _w.length;
      if (m >= 2 &&
          m - 1 >= _w.pv &&
          ((_w[m - 1] == 0x75 && _w[m - 2] == 0x67) ||
              (_w[m - 1] == 0x69 && _w[m - 2] == 0x63))) {
        _w.length = m - 1;
      }
    }
  }
}
