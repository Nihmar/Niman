import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:niman/src/core/word_segmenter/cf_range.dart';

typedef _CreateStringC = Pointer<Void> Function(
  Pointer<Void> allocator,
  Pointer<Uint16> characters,
  IntPtr count,
);
typedef _CreateStringDart = Pointer<Void> Function(
  Pointer<Void> allocator,
  Pointer<Uint16> characters,
  int count,
);
typedef _CreateTokenizerC = Pointer<Void> Function(
  Pointer<Void> allocator,
  Pointer<Void> string,
  CfRange range,
  UnsignedLong options,
  Pointer<Void> locale,
);
typedef _CreateTokenizerDart = Pointer<Void> Function(
  Pointer<Void> allocator,
  Pointer<Void> string,
  CfRange range,
  int options,
  Pointer<Void> locale,
);
typedef _AdvanceC = UnsignedLong Function(Pointer<Void> tokenizer);
typedef _AdvanceDart = int Function(Pointer<Void> tokenizer);
typedef _RangeC = CfRange Function(Pointer<Void> tokenizer);
typedef _RangeDart = CfRange Function(Pointer<Void> tokenizer);
typedef _LocaleC = Pointer<Void> Function();
typedef _LocaleDart = Pointer<Void> Function();
typedef _ReleaseC = Void Function(Pointer<Void> object);
typedef _ReleaseDart = void Function(Pointer<Void> object);

/// CoreFoundation's string tokenizer, called through `dart:ffi` (#1403).
///
/// macOS and iOS answer where a word ends in Chinese, Japanese or Thai with
/// `CFStringTokenizer`, a public API that is already in the process. ICU's
/// own `libicucore` is not public and is not touched. The tokenizer is asked
/// for `kCFStringTokenizerUnitWordBoundary`, which is dictionary-based for
/// those scripts, over the text it is given, and every object it creates is
/// released.
final class CoreFoundationLibrary {
  new _(
    this._createString,
    this._createTokenizer,
    this._advance,
    this._currentRange,
    this._currentLocale,
    this._release,
  );

  /// `kCFStringTokenizerUnitWordBoundary`.
  static const int _unitWordBoundary = 4;

  final _CreateStringDart _createString;
  final _CreateTokenizerDart _createTokenizer;
  final _AdvanceDart _advance;
  final _RangeDart _currentRange;
  final _LocaleDart _currentLocale;
  final _ReleaseDart _release;

  /// CoreFoundation, on a platform that has it; null elsewhere or when a
  /// function is missing.
  static CoreFoundationLibrary? load() {
    if (!Platform.isMacOS && !Platform.isIOS) return null;
    final library = DynamicLibrary.process();
    const names = <String>[
      'CFStringCreateWithCharacters',
      'CFStringTokenizerCreate',
      'CFStringTokenizerAdvanceToNextToken',
      'CFStringTokenizerGetCurrentTokenRange',
      'CFLocaleCopyCurrent',
      'CFRelease',
    ];
    for (final name in names) {
      if (!library.providesSymbol(name)) return null;
    }
    return CoreFoundationLibrary._(
      library.lookupFunction<_CreateStringC, _CreateStringDart>(names[0]),
      library.lookupFunction<_CreateTokenizerC, _CreateTokenizerDart>(names[1]),
      library.lookupFunction<_AdvanceC, _AdvanceDart>(names[2]),
      library.lookupFunction<_RangeC, _RangeDart>(names[3]),
      library.lookupFunction<_LocaleC, _LocaleDart>(names[4]),
      library.lookupFunction<_ReleaseC, _ReleaseDart>(names[5]),
    );
  }

  /// The ranges of the word tokens of [text], as `(start, end)` in UTF-16
  /// units, in order; null when CoreFoundation refuses it.
  List<(int, int)>? tokenRanges(String text) {
    final length = text.length;
    final units = malloc<Uint16>(length);
    final whole = calloc<CfRange>();
    var string = nullptr.cast<Void>();
    var locale = nullptr.cast<Void>();
    var tokenizer = nullptr.cast<Void>();
    try {
      units.asTypedList(length).setAll(0, text.codeUnits);
      string = _createString(nullptr, units, length);
      if (string == nullptr) return null;
      whole.ref
        ..location = 0
        ..length = length;
      locale = _currentLocale();
      tokenizer = _createTokenizer(
        nullptr,
        string,
        whole.ref,
        _unitWordBoundary,
        locale,
      );
      if (tokenizer == nullptr) return null;
      final ranges = <(int, int)>[];
      // A token is at least a unit long: more tokens than units is a fault
      // of the tokenizer, not a text.
      while (ranges.length <= length && _advance(tokenizer) != 0) {
        final range = _currentRange(tokenizer);
        ranges.add((range.location, range.location + range.length));
      }
      return ranges;
    } finally {
      if (tokenizer != nullptr) _release(tokenizer);
      if (locale != nullptr) _release(locale);
      if (string != nullptr) _release(string);
      calloc.free(whole);
      malloc.free(units);
    }
  }
}
