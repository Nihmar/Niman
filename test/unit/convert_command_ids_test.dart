// The commands that were exports and conversions keep their ids (#1548): a
// shortcut, a pin or a recent command stored under one still runs Convert,
// and Convert is found by what it was called.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/key_map.dart';
import 'package:niman/src/ui/palette/palette_command.dart';
import 'package:niman/src/ui/palette/palette_match.dart';
import 'package:niman/src/ui/palette/pinned_commands.dart';
import 'package:niman/src/ui/strings.dart';

/// The four commands Convert took the place of: what is stored is their name.
const _old = ['exportNote', 'exportLibrary', 'convertEpub', 'convertHtml'];

void main() {
  tearDown(AppLanguages.reset);

  test('the stored names are still the commands', () {
    expect(
      {for (final name in _old) AppCommand.values.byName(name)},
      {
        AppCommand.exportNote,
        AppCommand.exportLibrary,
        AppCommand.convertEpub,
        AppCommand.convertHtml,
      },
    );
  });

  test('a pin stored under an old id is still pinned', () {
    final pinned = PinnedCommands.decode(
      '["exportLibrary","convertEpub","exportNote","convertHtml"]',
    );
    expect(pinned, [
      AppCommand.exportLibrary,
      AppCommand.convertEpub,
      AppCommand.exportNote,
      AppCommand.convertHtml,
    ]);
    expect(PinnedCommands.decode(PinnedCommands.encode(pinned)), pinned);
  });

  test("a key stored under an old id is still its command's", () {
    const key = SingleActivator(
      LogicalKeyboardKey.keyE,
      control: true,
      shift: true,
    );
    final stored = const KeyMap({AppCommand.exportNote: key}).toJson();
    expect(stored, contains('"exportNote"'));
    final read = KeyMap.fromJson(stored);
    final binding = read.bindingOf(AppCommand.exportNote)!;
    expect(binding.trigger, LogicalKeyboardKey.keyE);
    expect(binding.control && binding.shift, isTrue);
  });

  group('the palette finds Convert by what it was called', () {
    List<AppCommand> found(String query) {
      final commands = [
        for (final name in _old)
          PaletteCommand.of(AppCommand.values.byName(name)),
      ];
      return [
        for (final command in paletteRank(
          commands,
          query,
          name: (c) => '${c.name} ${c.keywords}',
          id: (c) => c.command,
        ))
          command.command,
      ];
    }

    test('by its new name, which ranks it first', () {
      expect(
        found(AppStrings.convertLibraryCommand).first,
        AppCommand.exportLibrary,
      );
      expect(
        found(AppStrings.convertBookCommand).first,
        AppCommand.convertEpub,
      );
      expect(
        found(AppStrings.convertPageCommand).first,
        AppCommand.convertHtml,
      );
    });

    test('by the formats', () {
      expect(found('markdown'), hasLength(4));
      expect(found('epub'), containsAll(_old.map(AppCommand.values.byName)));
      expect(
        found('pdf'),
        containsAll([
          AppCommand.exportNote,
          AppCommand.exportLibrary,
          AppCommand.convertHtml,
        ]),
      );
    });

    for (final language in AppLanguages.supported) {
      test('"${language.id}": by the word for export', () {
        AppLanguages.choice = language;
        final word = AppStrings.exportTitle.toLowerCase();
        expect(
          found(word),
          containsAll([AppCommand.exportNote, AppCommand.exportLibrary]),
        );
        expect(
          found('export'),
          containsAll([AppCommand.exportNote, AppCommand.exportLibrary]),
        );
      });
    }
  });
}
