import 'package:niman/src/home/home_action.dart';
import 'package:niman/src/search/task_events.dart';
import 'package:niman/src/ui/palette/palette_choice.dart';
import 'package:niman/src/ui/palette/palette_command.dart';
import 'package:niman/src/ui/palette/palette_setting.dart';
import 'package:niman/src/ui/strings.dart';

/// The palette's list: the headings, as strings, and the rows under them, as
/// choices, in the order of the groups — Notes, Tasks, Pinned, Commands,
/// Settings.
///
/// A group with no row has no heading, and the heading of Notes, Tasks and
/// Commands is left out when theirs is the only group, or — under a chip, which
/// names it — the first: the Pinned and Settings ones always say what they are.
List<Object> paletteList({
  required bool chip,
  required List<String> notes,
  required List<TaskEventHit> tasks,
  required List<PaletteCommand> commands,
  required int pinned,
  required List<HomeAction> actions,
  required PaletteNewNoteChoice? newNote,
  required List<PaletteSetting> settings,
}) {
  final groups = <(String, List<PaletteChoice>, {bool headed})>[
    (
      AppStrings.paletteNotes,
      [for (final path in notes) PaletteNoteChoice(path)],
      headed: false,
    ),
    (
      AppStrings.todoTitle,
      [for (final hit in tasks) PaletteTaskChoice(hit)],
      headed: false,
    ),
    (
      AppStrings.palettePinned,
      [
        for (final command in commands.take(pinned))
          PaletteCommandChoice(command.command),
      ],
      headed: true,
    ),
    (
      AppStrings.paletteCommands,
      [
        for (final command in commands.skip(pinned))
          PaletteCommandChoice(command.command),
        for (final action in actions) PaletteActionChoice(action),
        ?newNote,
      ],
      headed: false,
    ),
    (
      AppStrings.tabSettings,
      [for (final setting in settings) PaletteSettingChoice(setting)],
      headed: true,
    ),
  ];
  final shown = [
    for (final group in groups)
      if (group.$2.isNotEmpty) group,
  ];
  return [
    for (final (at, (heading, rows, :headed)) in shown.indexed) ...[
      if (headed || (shown.length > 1 && !(chip && at == 0))) heading,
      ...rows,
    ],
  ];
}
