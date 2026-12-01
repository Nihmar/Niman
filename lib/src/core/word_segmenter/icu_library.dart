import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

typedef _OpenC = Pointer<Void> Function(
  Int32 type,
  Pointer<Utf8> locale,
  Pointer<Uint16> text,
  Int32 length,
  Pointer<Int32> status,
);
typedef _OpenDart = Pointer<Void> Function(
  int type,
  Pointer<Utf8> locale,
  Pointer<Uint16> text,
  int length,
  Pointer<Int32> status,
);
typedef _StepC = Int32 Function(Pointer<Void> iterator);
typedef _StepDart = int Function(Pointer<Void> iterator);
typedef _CloseC = Void Function(Pointer<Void> iterator);
typedef _CloseDart = void Function(Pointer<Void> iterator);

/// The word break iterator of the ICU the system ships, called through
/// `dart:ffi` (#1403).
///
/// Windows 10 1903 and later ship `icu.dll` (1703 and later `icuuc.dll`) and
/// macOS and iOS ship `libicucore.dylib`, both with the C API under its plain
/// names. A Linux distribution ships `libicuuc.so.NN` with every function
/// renamed `name_NN`, and NN is the version of the ICU it carries, so it is
/// probed. A library that is not there, or lacks a function, is not an error:
/// [load] answers null and the editor keeps its fallback rule.
final class IcuLibrary {
  new _(this._open, this._first, this._next, this._close);

  /// `UBRK_WORD`.
  static const int _word = 1;

  /// What `ubrk_next` answers when there is no next boundary.
  static const int _done = -1;

  final _OpenDart _open;
  final _StepDart _first;
  final _StepDart _next;
  final _CloseDart _close;

  /// The root locale: ICU's dictionaries for CJK and Thai are not tied to a
  /// language, and the editor does not know which one a run is in.
  static final Pointer<Utf8> _locale = ''.toNativeUtf8();

  /// The ICU this platform ships, or null when it has none the editor can
  /// reach.
  static IcuLibrary? load() {
    if (Platform.isWindows) {
      return _probe(['icu.dll', 'icuuc.dll'], ['']);
    }
    if (Platform.isMacOS || Platform.isIOS) {
      return _probe(['/usr/lib/libicucore.dylib', 'libicucore.dylib'], ['']);
    }
    if (Platform.isLinux) {
      // Newest first: a system that carries two keeps the newer one's data.
      for (var version = 90; version >= 44; version--) {
        final found = _probe(['libicuuc.so.$version'], ['_$version']);
        if (found != null) return found;
      }
    }
    return null;
  }

  static IcuLibrary? _probe(List<String> libraries, List<String> suffixes) {
    for (final name in libraries) {
      final DynamicLibrary library;
      try {
        library = DynamicLibrary.open(name);
        // `DynamicLibrary.open` throws an ArgumentError for a library that is
        // not there, which is the ordinary answer on most systems.
        // ignore: avoid_catching_errors
      } on ArgumentError {
        continue;
      }
      for (final suffix in suffixes) {
        final found = _bind(library, suffix);
        if (found != null) return found;
      }
    }
    return null;
  }

  static IcuLibrary? _bind(DynamicLibrary library, String suffix) {
    const names = <String>[
      'ubrk_open',
      'ubrk_first',
      'ubrk_next',
      'ubrk_close',
    ];
    for (final name in names) {
      if (!library.providesSymbol('$name$suffix')) return null;
    }
    return IcuLibrary._(
      library.lookupFunction<_OpenC, _OpenDart>('ubrk_open$suffix'),
      library.lookupFunction<_StepC, _StepDart>('ubrk_first$suffix'),
      library.lookupFunction<_StepC, _StepDart>('ubrk_next$suffix'),
      library.lookupFunction<_CloseC, _CloseDart>('ubrk_close$suffix'),
    );
  }

  /// Every word boundary of [text], from 0 to its length; null when ICU
  /// refuses it.
  List<int>? wordBreaks(String text) {
    final length = text.length;
    final units = malloc<Uint16>(length);
    final status = calloc<Int32>();
    try {
      units.asTypedList(length).setAll(0, text.codeUnits);
      final iterator = _open(_word, _locale, units, length, status);
      // A positive status is an error; a negative one is a warning.
      if (status.value > 0 || iterator == nullptr) return null;
      try {
        final breaks = <int>[_first(iterator)];
        var at = _next(iterator);
        while (at != _done) {
          breaks.add(at);
          at = _next(iterator);
        }
        return breaks;
      } finally {
        _close(iterator);
      }
    } finally {
      calloc.free(status);
      malloc.free(units);
    }
  }
}
