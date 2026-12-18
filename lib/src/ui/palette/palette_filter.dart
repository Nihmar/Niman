/// Which groups of the palette show: all of them, or one chip's.
library;

import 'package:niman/src/ui/strings.dart';

/// The chips at the right of the palette's field.
enum PaletteFilter {
  /// Everything: the notes, the tasks, the commands and the settings.
  all,

  /// The notes alone.
  notes,

  /// The open tasks alone.
  tasks,

  /// The commands, with the settings and the Home's actions.
  commands;

  /// The chip's name.
  String get label => switch (this) {
    PaletteFilter.all => AppStrings.paletteAll,
    PaletteFilter.notes => AppStrings.paletteNotes,
    PaletteFilter.tasks => AppStrings.todoTitle,
    PaletteFilter.commands => AppStrings.paletteCommands,
  };

  /// Whether the notes show under this chip.
  bool get showsNotes => this == all || this == notes;

  /// Whether the tasks show under this chip.
  bool get showsTasks => this == all || this == tasks;

  /// Whether the commands, the settings and the Home's actions show.
  bool get showsCommands => this == all || this == commands;

  /// The chip after this one among [shown], [step] away: the Tab key.
  PaletteFilter moved(List<PaletteFilter> shown, int step) {
    final at = shown.indexOf(this);
    return shown[(at + step) % shown.length];
  }
}
