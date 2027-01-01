/// What a book is set with that the others are not: the fields of the look
/// changed for it alone, by the keys the look itself is kept with.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_spacing.dart';

/// The choices made for one book. The fields it does not name follow the look
/// of all the books, as that changes.
@immutable
final class EpubBookChoice {
  /// No choice: the book looks as the others do.
  const new() : _own = const {};

  const new _(this._own);

  /// Reads what [toJson] wrote.
  factory fromJson(Object? json) => json is! Map
      ? const EpubBookChoice()
      : EpubBookChoice._({
          for (final key in keys)
            if (json.containsKey(key)) key: json[key],
        });

  /// The fields a book can have of its own: how its text is set, and not what
  /// is around it — the theme, the brightness, the clock, the battery.
  static const Set<String> keys = {
    EpubLook.fontKey,
    EpubLook.textScaleKey,
    ...EpubSpacing.keys,
  };

  /// By key, a standard value too: it may not be what the others have.
  final Map<String, Object?> _own;

  /// Whether nothing was chosen for the book.
  bool get isEmpty => _own.isEmpty;

  /// Whether the field kept under [key] was.
  bool has(String key) => _own.containsKey(key);

  /// The book's look, where the others' is [shared].
  EpubLook over(EpubLook shared) =>
      isEmpty ? shared : EpubLook.fromJson({...shared.toJson(), ..._own});

  /// These choices, with what [to] has other than [from].
  EpubBookChoice changed(EpubLook from, EpubLook to) {
    final before = _valuesOf(from);
    final after = _valuesOf(to);
    return EpubBookChoice._({
      ..._own,
      for (final key in keys)
        if (before[key] != after[key]) key: after[key],
    });
  }

  static Map<String, Object?> _valuesOf(EpubLook look) => {
    ...look.toJson(),
    ...look.spacing.values,
  };

  /// The choices as they are kept.
  Map<String, Object?> toJson() => {..._own};

  @override
  bool operator ==(Object other) =>
      other is EpubBookChoice && mapEquals(other._own, _own);

  @override
  int get hashCode => Object.hashAllUnordered(
    _own.entries.map((entry) => Object.hash(entry.key, entry.value)),
  );
}
