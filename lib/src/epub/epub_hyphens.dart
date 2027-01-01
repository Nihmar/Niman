/// The hyphenation of the books' languages: which list of patterns serves a
/// language, and the lists read so far.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/dictionary/dictionary_language.dart';
import 'package:niman/src/markdown/hyphenation/hyphenator.dart';

/// The hyphenators of the books, each read once; it tells its listeners when
/// one has been.
final class EpubHyphens extends ChangeNotifier {
  new _();

  /// The app's own.
  static final EpubHyphens instance = EpubHyphens._();

  static const AppLogger _log = AppLogger(name: 'hyphens');

  final Map<String, Hyphenator?> _read = {};

  /// Whether words of [language], a book's BCP 47 tag, can be divided.
  static bool serves(String? language) => _listOf(language) != null;

  /// The hyphenator of [language]; null where there is none, and while it is
  /// read, which it is from the first time it is asked for.
  Hyphenator? of(String? language) {
    final list = _listOf(language);
    if (list == null) return null;
    if (!_read.containsKey(list)) {
      _read[list] = null;
      unawaited(_load(list));
    }
    return _read[list];
  }

  // On its own, so that the isolate is sent the text and nothing else.
  static Future<Hyphenator> _parse(String tex) =>
      runApart(() => Hyphenator.parse(tex));

  Future<void> _load(String list) async {
    try {
      final tex = await rootBundle.loadString(
        'assets/hyphenation/hyph-$list.tex',
        cache: false,
      );
      _read[list] = await _parse(tex);
      notifyListeners();
    } on Object catch (error) {
      // The book is read without: its words are only not divided.
      _log.error('no patterns for $list: $error');
    }
  }

  /// The languages served by a list of another name.
  static const Map<String, String> _named = {
    'de': 'de-1996',
    'el': 'el-monoton',
    'en': 'en-us',
    'nb': 'no',
    'nn': 'no',
    'sr': 'sh-cyrl',
    'bs': 'sh-latn',
  };

  /// The languages whose list is called by their code.
  static const Set<String> _own = {
    ...{'be', 'bg', 'ca', 'da', 'es', 'et', 'eu', 'fi', 'fr', 'gl', 'hr'},
    ...{'is', 'it', 'la', 'lt', 'nl', 'pl', 'pt', 'ru', 'sk', 'sl', 'sq'},
    ...{'sv', 'tr', 'uk'},
  };

  static final RegExp _british = RegExp(
    '[-_](gb|uk|ie|au|nz|za)',
    caseSensitive: false,
  );

  static String? _listOf(String? tag) {
    final code = DictionaryLanguage.normalise(tag);
    if (tag == null || code == null) return null;
    final lower = tag.toLowerCase();
    if (code == 'en' && _british.hasMatch(lower)) return 'en-gb';
    // Serbian and Bosnian are written in either script, which a tag may say.
    if (code == 'sr' && lower.contains('latn')) return 'sh-latn';
    if (code == 'bs' && lower.contains('cyrl')) return 'sh-cyrl';
    return _own.contains(code) ? code : _named[code];
  }
}
