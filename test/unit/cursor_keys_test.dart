// What the surface's keys were before they became a bound table (#1404): the
// generated map must be the old constant tables, key for key and action for
// action, on every platform, so that nothing changed by accident.
//
// The tables below are the old `sourceShortcuts`, kept as the reference.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/caret_motion.dart';
import 'package:niman/src/markdown/edit/cursor_keys.dart';
import 'package:niman/src/markdown/edit/source_shortcuts.dart';
import 'package:niman/src/ui/key_map.dart';

/// The old table, for [apple] or not.
Map<ShortcutActivator, VoidCallback> _legacy(
  SourceKeyActions actions, {
  required bool apple,
}) => <ShortcutActivator, VoidCallback>{
  ..._legacyCommon(actions),
  ...(apple ? _legacyApple(actions) : _legacyControl(actions)),
};

/// A motion bound to [key] with the given modifiers, and — with `Shift`
/// added — the same motion extending the selection.
Map<ShortcutActivator, VoidCallback> _legacyMotion(
  SourceKeyActions actions,
  LogicalKeyboardKey key,
  CaretMotion motion, {
  bool control = false,
  bool alt = false,
  bool meta = false,
}) => <ShortcutActivator, VoidCallback>{
  SingleActivator(key, control: control, alt: alt, meta: meta): () =>
      actions.moveBy(motion),
  SingleActivator(
    key,
    shift: true,
    control: control,
    alt: alt,
    meta: meta,
  ): () =>
      actions.moveBy(motion, extend: true),
};

/// What every platform binds the same way.
Map<ShortcutActivator, VoidCallback> _legacyCommon(
  SourceKeyActions actions,
) => <ShortcutActivator, VoidCallback>{
  const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
      actions.moveVertically(-1),
  const SingleActivator(LogicalKeyboardKey.arrowDown): () {
    if (!actions.downOutOfTable()) actions.moveVertically(1);
  },
  const SingleActivator(LogicalKeyboardKey.arrowUp, shift: true): () =>
      actions.moveVertically(-1, extend: true),
  const SingleActivator(LogicalKeyboardKey.arrowDown, shift: true): () =>
      actions.moveVertically(1, extend: true),
  ..._legacyMotion(
    actions,
    LogicalKeyboardKey.arrowLeft,
    CaretMotion.characterLeft,
  ),
  ..._legacyMotion(
    actions,
    LogicalKeyboardKey.arrowRight,
    CaretMotion.characterRight,
  ),
  ..._legacyMotion(actions, LogicalKeyboardKey.home, CaretMotion.rowTextStart),
  ..._legacyMotion(actions, LogicalKeyboardKey.end, CaretMotion.rowEnd),
  const SingleActivator(LogicalKeyboardKey.pageUp): () => actions.page(-1),
  const SingleActivator(LogicalKeyboardKey.pageDown): () => actions.page(1),
  const SingleActivator(LogicalKeyboardKey.pageUp, shift: true): () =>
      actions.page(-1, extend: true),
  const SingleActivator(LogicalKeyboardKey.pageDown, shift: true): () =>
      actions.page(1, extend: true),
  // Tab is the note's: left to the app it moves the focus away, and the
  // keyboard with it.
  // In a table in `live` it goes from cell to cell instead (#261).
  const SingleActivator(LogicalKeyboardKey.tab): () =>
      actions.tab(forward: true),
  const SingleActivator(LogicalKeyboardKey.tab, shift: true): () =>
      actions.tab(forward: false),
  const SingleActivator(LogicalKeyboardKey.keyC, control: true): actions.copy,
  const SingleActivator(LogicalKeyboardKey.keyC, meta: true): actions.copy,
  const SingleActivator(LogicalKeyboardKey.keyX, control: true): actions.cut,
  const SingleActivator(LogicalKeyboardKey.keyX, meta: true): actions.cut,
  const SingleActivator(LogicalKeyboardKey.keyV, control: true): actions.paste,
  const SingleActivator(LogicalKeyboardKey.keyV, meta: true): actions.paste,
  const SingleActivator(LogicalKeyboardKey.keyA, control: true):
      actions.selectAll,
  const SingleActivator(LogicalKeyboardKey.keyA, meta: true): actions.selectAll,
  // Backspace and Delete *are* bound: no embedder edits the text for them
  // (Linux says so in its source, and Android's hardware key reaches the
  // framework first), so a surface that leaves them to the platform is one
  // that cannot delete. Handling the key stops it here, so it is never
  // applied twice.
  const SingleActivator(LogicalKeyboardKey.backspace): actions.deleteBackward,
  const SingleActivator(LogicalKeyboardKey.backspace, shift: true):
      actions.deleteBackward,
  const SingleActivator(LogicalKeyboardKey.backspace, alt: true): () =>
      actions.deleteBackward(word: true),
  const SingleActivator(LogicalKeyboardKey.delete): actions.deleteForward,
  const SingleActivator(LogicalKeyboardKey.delete, alt: true): () =>
      actions.deleteForward(word: true),
  // Enter is deliberately *not* bound here. The platform already sends the
  // line break as text — an IME commits it, and the Linux embedder inserts
  // it and then calls the newline action, which inserts nothing (see
  // `SourceInput.performAction`) — so the delta is the only source.
  const SingleActivator(LogicalKeyboardKey.keyZ, control: true): actions.undo,
  const SingleActivator(LogicalKeyboardKey.keyZ, meta: true): actions.undo,
  const SingleActivator(LogicalKeyboardKey.keyZ, control: true, shift: true):
      actions.redo,
  const SingleActivator(LogicalKeyboardKey.keyZ, meta: true, shift: true):
      actions.redo,
  const SingleActivator(LogicalKeyboardKey.keyY, control: true): actions.redo,
};

/// Windows and Linux: `Ctrl` for a word, a paragraph (↑ and ↓) and the
/// note's ends.
Map<ShortcutActivator, VoidCallback> _legacyControl(SourceKeyActions actions) =>
    <ShortcutActivator, VoidCallback>{
      ..._legacyMotion(
        actions,
        LogicalKeyboardKey.arrowLeft,
        CaretMotion.wordLeft,
        control: true,
      ),
      ..._legacyMotion(
        actions,
        LogicalKeyboardKey.arrowRight,
        CaretMotion.wordRight,
        control: true,
      ),
      ..._legacyMotion(
        actions,
        LogicalKeyboardKey.arrowUp,
        CaretMotion.paragraphBefore,
        control: true,
      ),
      ..._legacyMotion(
        actions,
        LogicalKeyboardKey.arrowDown,
        CaretMotion.paragraphAfter,
        control: true,
      ),
      ..._legacyMotion(
        actions,
        LogicalKeyboardKey.home,
        CaretMotion.documentStart,
        control: true,
      ),
      ..._legacyMotion(
        actions,
        LogicalKeyboardKey.end,
        CaretMotion.documentEnd,
        control: true,
      ),
      const SingleActivator(LogicalKeyboardKey.backspace, control: true): () =>
          actions.deleteBackward(word: true),
      const SingleActivator(LogicalKeyboardKey.delete, control: true): () =>
          actions.deleteForward(word: true),
    };

/// macOS and iOS: `⌥` moves by a word, `⌘` to the ends of the row (← and →)
/// and of the note (↑ and ↓), `⌥↑` and `⌥↓` by a paragraph — a source line —
/// and `⌘⌫` and `⌘⌦` delete to the line's start and end.
Map<ShortcutActivator, VoidCallback> _legacyApple(SourceKeyActions actions) =>
    <ShortcutActivator, VoidCallback>{
      ..._legacyMotion(
        actions,
        LogicalKeyboardKey.arrowLeft,
        CaretMotion.wordLeft,
        alt: true,
      ),
      ..._legacyMotion(
        actions,
        LogicalKeyboardKey.arrowRight,
        CaretMotion.wordRight,
        alt: true,
      ),
      ..._legacyMotion(
        actions,
        LogicalKeyboardKey.arrowLeft,
        CaretMotion.rowTextStart,
        meta: true,
      ),
      ..._legacyMotion(
        actions,
        LogicalKeyboardKey.arrowRight,
        CaretMotion.rowEnd,
        meta: true,
      ),
      ..._legacyMotion(
        actions,
        LogicalKeyboardKey.arrowUp,
        CaretMotion.documentStart,
        meta: true,
      ),
      ..._legacyMotion(
        actions,
        LogicalKeyboardKey.arrowDown,
        CaretMotion.documentEnd,
        meta: true,
      ),
      ..._legacyMotion(
        actions,
        LogicalKeyboardKey.arrowUp,
        CaretMotion.lineStart,
        alt: true,
      ),
      ..._legacyMotion(
        actions,
        LogicalKeyboardKey.arrowDown,
        CaretMotion.lineEnd,
        alt: true,
      ),
      const SingleActivator(LogicalKeyboardKey.backspace, meta: true): () =>
          actions.deleteTo(CaretMotion.lineStart),
      const SingleActivator(LogicalKeyboardKey.delete, meta: true): () =>
          actions.deleteTo(CaretMotion.lineEnd),
    };

/// Actions that write down what they were asked.
SourceKeyActions _recorder(List<String> log) => SourceKeyActions(
  moveVertically: (rows, {extend = false}) =>
      log.add('rows $rows${extend ? ' extend' : ''}'),
  moveBy: (motion, {extend = false}) =>
      log.add('${motion.name}${extend ? ' extend' : ''}'),
  downOutOfTable: () => false,
  page: (direction, {extend = false}) =>
      log.add('page $direction${extend ? ' extend' : ''}'),
  tab: ({required forward}) => log.add('tab $forward'),
  copy: () => log.add('copy'),
  cut: () => log.add('cut'),
  paste: () => log.add('paste'),
  selectAll: () => log.add('selectAll'),
  deleteBackward: ({word = false}) =>
      log.add('deleteBackward${word ? ' word' : ''}'),
  deleteForward: ({word = false}) =>
      log.add('deleteForward${word ? ' word' : ''}'),
  deleteTo: (motion) => log.add('deleteTo ${motion.name}'),
  undo: () => log.add('undo'),
  redo: () => log.add('redo'),
);

/// What pressing each key does, by running the table built over a
/// recorder that tells them apart.
Map<String, String> _pressAll(
  Map<ShortcutActivator, VoidCallback> Function(SourceKeyActions) build,
) {
  final log = <String>[];
  final bindings = build(_recorder(log));
  final result = <String, String>{};
  for (final MapEntry(:key, :value) in bindings.entries) {
    log.clear();
    value();
    result[KeyMap.encodeKeys(key as SingleActivator)] = log.join(' + ');
  }
  return result;
}

/// [keys] by their stored names: activators have no equality of their own.
List<String> _names(List<SingleActivator> keys) => [
  for (final key in keys) KeyMap.encodeKeys(key),
];

bool _has(Map<ShortcutActivator, VoidCallback> bindings, SingleActivator key) =>
    bindings.keys.any(
      (other) => KeyMap.sameKeys(other as SingleActivator, key),
    );

void _press(
  Map<ShortcutActivator, VoidCallback> bindings,
  SingleActivator key,
) => bindings.entries
    .singleWhere((entry) => KeyMap.sameKeys(entry.key as SingleActivator, key))
    .value();

void main() {
  const platforms = <TargetPlatform, bool>{
    TargetPlatform.windows: false,
    TargetPlatform.linux: false,
    TargetPlatform.android: false,
    TargetPlatform.macOS: true,
    TargetPlatform.iOS: true,
  };

  for (final MapEntry(key: platform, value: apple) in platforms.entries) {
    group('on ${platform.name}', () {
      test('the generated table is the old constant one, key for key', () {
        final old = _pressAll((actions) => _legacy(actions, apple: apple));
        final now = _pressAll(
          (actions) => sourceShortcuts(actions, platform: platform),
        );
        expect(now.keys.toSet(), old.keys.toSet());
        for (final MapEntry(:key, :value) in old.entries) {
          expect(now[key], value, reason: key);
        }
        expect(old, isNotEmpty);
      });

      test('the keys of the key map in force are the same table', () {
        final old = _pressAll((actions) => _legacy(actions, apple: apple));
        final now = _pressAll(
          (actions) => sourceShortcuts(
            actions,
            platform: platform,
            keys: KeyMap.defaults.cursorBindings(apple: apple),
          ),
        );
        expect(now, old);
      });

      test('what is not bound by a cursor key is the fixed keys', () {
        final bound = {
          for (final keys in cursorDefaultBindings(apple: apple).values)
            for (final key in keys) KeyMap.encodeKeys(key),
        };
        final all = _pressAll(
          (actions) => sourceShortcuts(actions, platform: platform),
        ).keys.toSet();
        final fixed = {
          for (final key in sourceFixedKeys) KeyMap.encodeKeys(key),
        };
        expect(all.difference(bound), fixed);
        expect(bound.intersection(fixed), isEmpty);
      });

      test('no two cursor keys share a shipped key', () {
        final seen = <String, CursorKey>{};
        for (final MapEntry(:key, value: keys) in cursorDefaultBindings(
          apple: apple,
        ).entries) {
          for (final chord in keys) {
            final name = KeyMap.encodeKeys(chord);
            expect(seen[name], isNull, reason: '$name: ${seen[name]} + $key');
            seen[name] = key;
          }
        }
      });
    });
  }

  test('a select key is its plain twin with Shift', () {
    for (final apple in [false, true]) {
      for (final key in CursorKey.values.where((key) => key.extend)) {
        final plain = cursorKeyDefaults(key.plain, apple: apple);
        final select = cursorKeyDefaults(key, apple: apple);
        expect(select.length, plain.length, reason: key.name);
        for (var i = 0; i < plain.length; i++) {
          expect(select[i].trigger, plain[i].trigger);
          expect(select[i].shift, isTrue);
          expect(select[i].control, plain[i].control);
          expect(select[i].alt, plain[i].alt);
          expect(select[i].meta, plain[i].meta);
        }
      }
    }
  });

  test('the ids are unique, and the first default is what is shown', () {
    final ids = CursorKey.values.map((key) => key.id).toSet();
    expect(ids.length, CursorKey.values.length);
    final windows = KeyMap.cursorDefaultsOf(CursorKey.undo, apple: false);
    final mac = KeyMap.cursorDefaultsOf(CursorKey.undo, apple: true);
    expect(windows.first.control, isTrue);
    expect(mac.first.meta, isTrue);
  });

  group('a rebound key', () {
    const altJ = SingleActivator(LogicalKeyboardKey.keyJ, alt: true);

    Map<ShortcutActivator, VoidCallback> surface(
      KeyMap map,
      List<String> log,
    ) => sourceShortcuts(
      _recorder(log),
      platform: TargetPlatform.windows,
      keys: map.cursorBindings(apple: false),
    );

    test('answers on its new key and no longer on the old one', () {
      final map = KeyMap.defaults.withCursorBinding(CursorKey.wordLeft, altJ);
      final log = <String>[];
      final bindings = surface(map, log);
      _press(bindings, altJ);
      expect(log, ['wordLeft']);
      const old = SingleActivator(LogicalKeyboardKey.arrowLeft, control: true);
      expect(_has(bindings, old), isFalse);
      // The select twin is its own key: it stays.
      const select = SingleActivator(
        LogicalKeyboardKey.arrowLeft,
        control: true,
        shift: true,
      );
      log.clear();
      _press(bindings, select);
      expect(log, ['wordLeft extend']);
    });

    test('a cleared key answers nothing, aliases included', () {
      final map = KeyMap.defaults.withCursorBinding(CursorKey.redo, null);
      final bindings = surface(map, []);
      for (final key in cursorKeyDefaults(CursorKey.redo, apple: false)) {
        expect(_has(bindings, key), isFalse);
      }
      // Undo is not touched.
      expect(
        _has(
          bindings,
          const SingleActivator(LogicalKeyboardKey.keyZ, control: true),
        ),
        isTrue,
      );
    });

    test('a motion that ships no key on this platform can be given one', () {
      final map = KeyMap.defaults.withCursorBinding(CursorKey.lineStart, altJ);
      final log = <String>[];
      _press(surface(map, log), altJ);
      expect(log, ['lineStart']);
    });

    test('a fixed chord given to a cursor key is answered once, by it', () {
      const ctrlC = SingleActivator(LogicalKeyboardKey.keyC, control: true);
      final map = KeyMap.defaults.withCursorBinding(CursorKey.wordLeft, ctrlC);
      final log = <String>[];
      final bindings = surface(map, log);
      expect(
        bindings.keys.where(
          (key) => KeyMap.sameKeys(key as SingleActivator, ctrlC),
        ),
        hasLength(1),
      );
      _press(bindings, ctrlC);
      expect(log, ['wordLeft']);
    });

    test('an action key runs its action', () {
      final map = KeyMap.defaults
          .withCursorBinding(CursorKey.pageUpSelect, altJ)
          .withCursorBinding(
            CursorKey.deleteToLineEnd,
            const SingleActivator(LogicalKeyboardKey.keyK, alt: true),
          );
      final log = <String>[];
      final bindings = surface(map, log);
      _press(bindings, altJ);
      _press(
        bindings,
        const SingleActivator(LogicalKeyboardKey.keyK, alt: true),
      );
      expect(log, ['page -1 extend', 'deleteTo lineEnd']);
    });
  });

  group('the key map', () {
    const altJ = SingleActivator(LogicalKeyboardKey.keyJ, alt: true);

    test('untouched, every cursor key has its shipped keys', () {
      for (final key in CursorKey.values) {
        expect(
          _names(KeyMap.defaults.cursorBindingsOf(key)),
          _names(KeyMap.cursorDefaultsOf(key)),
        );
        expect(KeyMap.defaults.isCursorChanged(key), isFalse);
      }
    });

    test('a key moved, cleared, and the way back', () {
      var map = KeyMap.defaults.withCursorBinding(CursorKey.noteStart, altJ);
      expect(
        _names([?map.cursorBindingOf(CursorKey.noteStart)]),
        _names([altJ]),
      );
      expect(map.cursorKeyOn(altJ), CursorKey.noteStart);
      expect(map.isCursorChanged(CursorKey.noteStart), isTrue);
      map = map.cursorReverted(CursorKey.noteStart);
      expect(map, KeyMap.defaults);
      // Choosing the shipped key again is no change.
      final shipped = KeyMap.cursorDefaultsOf(CursorKey.noteStart).first;
      expect(
        KeyMap.defaults
            .withCursorBinding(CursorKey.noteStart, altJ)
            .withCursorBinding(CursorKey.noteStart, shipped),
        KeyMap.defaults,
      );
      map = KeyMap.defaults.withCursorBinding(CursorKey.undo, null);
      expect(map.cursorBindingOf(CursorKey.undo), isNull);
      expect(map.cursorBindingsOf(CursorKey.undo), isEmpty);
    });

    test('an alias of the shipped keys is held by its key', () {
      // Ctrl+Y is Redo's second key.
      const ctrlY = SingleActivator(LogicalKeyboardKey.keyY, control: true);
      expect(KeyMap.defaults.cursorKeyOn(ctrlY), CursorKey.redo);
      expect(
        KeyMap.defaults
            .withCursorBinding(CursorKey.redo, altJ)
            .cursorKeyOn(ctrlY),
        isNull,
      );
    });

    test('is kept, and read back, with the commands and the formatting', () {
      final map = KeyMap.defaults
          .withCursorBinding(CursorKey.wordRight, altJ)
          .withCursorBinding(CursorKey.pageDown, null);
      final back = KeyMap.fromJson(map.toJson());
      expect(back, map);
      expect(
        _names([?back.cursorBindingOf(CursorKey.wordRight)]),
        _names([altJ]),
      );
      expect(back.cursorBindingsOf(CursorKey.pageDown), isEmpty);
      expect(map.toJson(), contains('"cursor:word-right"'));
    });

    test('a stored key this build does not know is left out', () {
      final map = KeyMap.fromJson(
        '{"cursor:fly":"ctrl+97","cursor:undo":"alt+${altJ.trigger.keyId}"}',
      );
      expect(map.cursorOverrides.keys, [CursorKey.undo]);
    });

    test('no shipped command, formatting or cursor key is another', () {
      for (final apple in [false, true]) {
        final previous = debugDefaultTargetPlatformOverride;
        debugDefaultTargetPlatformOverride = apple
            ? TargetPlatform.macOS
            : TargetPlatform.windows;
        addTearDown(() => debugDefaultTargetPlatformOverride = previous);
        for (final key in CursorKey.values) {
          for (final chord in KeyMap.cursorDefaultsOf(key, apple: apple)) {
            expect(
              KeyMap.defaults.commandsOn(chord),
              isEmpty,
              reason: '${key.name} on $apple',
            );
            expect(
              KeyMap.defaults.editorItemOn(chord),
              isNull,
              reason: '${key.name} on $apple',
            );
          }
        }
      }
    });
  });
}
