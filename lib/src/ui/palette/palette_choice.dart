import 'package:niman/src/home/home_action.dart';
import 'package:niman/src/search/task_events.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/palette/palette_setting.dart';

/// What was picked.
sealed class PaletteChoice {
  const new();
}

/// A command, to run.
final class PaletteCommandChoice extends PaletteChoice {
  /// Picked [command].
  const new(this.command);

  /// The command.
  final AppCommand command;
}

/// A note, to open.
final class PaletteNoteChoice extends PaletteChoice {
  /// Picked the note at library-relative [path].
  const new(this.path);

  /// The note.
  final String path;
}

/// A settings row, to open the settings at (#229).
final class PaletteSettingChoice extends PaletteChoice {
  /// Picked [setting].
  const new(this.setting);

  /// Which row.
  final PaletteSetting setting;
}

/// A Home action, to run (#535).
final class PaletteActionChoice extends PaletteChoice {
  /// Picked [action].
  const new(this.action);

  /// The action.
  final HomeAction action;
}

/// An open task, to open as a search hit on a task does.
final class PaletteTaskChoice extends PaletteChoice {
  /// Picked the task [hit].
  const new(this.hit);

  /// The task.
  final TaskEventHit hit;
}

/// A new note called [name], made from the text typed.
final class PaletteNewNoteChoice extends PaletteChoice {
  /// Picked to make the note called [name].
  const new(this.name);

  /// What the note is called.
  final String name;
}

/// Every result of [text], listed in the Search column.
final class PaletteShowAllChoice extends PaletteChoice {
  /// Picked to show the results of [text].
  const new(this.text);

  /// What was typed.
  final String text;
}

/// The link of the quiet line: Settings → Features (#1109).
final class PaletteFeaturesChoice extends PaletteChoice {
  /// Picked the link to Features.
  const new();
}

/// Whether [a] and [b] are the same row of the list: what keeps the selection
/// on its row when the list changes around it.
bool samePaletteChoice(PaletteChoice a, PaletteChoice b) => switch ((a, b)) {
  (
    PaletteCommandChoice(:final command),
    PaletteCommandChoice(command: final o),
  ) =>
    command == o,
  (PaletteNoteChoice(:final path), PaletteNoteChoice(path: final o)) =>
    path == o,
  (
    PaletteSettingChoice(:final setting),
    PaletteSettingChoice(setting: final o),
  ) =>
    identical(setting, o),
  (PaletteActionChoice(:final action), PaletteActionChoice(action: final o)) =>
    action.id == o.id,
  (PaletteTaskChoice(:final hit), PaletteTaskChoice(hit: final o)) =>
    hit.lineIndex == o.lineIndex,
  (PaletteNewNoteChoice(:final name), PaletteNewNoteChoice(name: final o)) =>
    name == o,
  (PaletteShowAllChoice(), PaletteShowAllChoice()) => true,
  (PaletteFeaturesChoice(), PaletteFeaturesChoice()) => true,
  _ => false,
};
