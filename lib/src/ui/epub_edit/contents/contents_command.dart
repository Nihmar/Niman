import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/ui/strings.dart';

/// What can be done to an entry of a contents list.
enum ContentsCommand {
  /// Changes its title, where it stands.
  rename(Icons.drive_file_rename_outline),

  /// Puts it before the one before it.
  moveUp(Icons.arrow_upward),

  /// Puts it after the one after it.
  moveDown(Icons.arrow_downward),

  /// Takes it out of the one it is nested in.
  outdent(Icons.format_indent_decrease),

  /// Nests it in the one before it.
  indent(Icons.format_indent_increase),

  /// Takes it out of the list.
  remove(Icons.delete_outline);

  new(this.icon);

  /// Its icon.
  final IconData icon;

  /// Its name.
  String get label => switch (this) {
    ContentsCommand.rename => AppStrings.actionRename,
    ContentsCommand.moveUp => AppStrings.homeMoveUp,
    ContentsCommand.moveDown => AppStrings.homeMoveDown,
    ContentsCommand.outdent => AppStrings.toolbarOutdent,
    ContentsCommand.indent => AppStrings.toolbarIndent,
    ContentsCommand.remove => AppStrings.diagramBuilderRemove,
  };

  /// The keys of each, in the list.
  static const Map<ShortcutActivator, ContentsCommand> keys = {
    SingleActivator(LogicalKeyboardKey.enter): rename,
    SingleActivator(LogicalKeyboardKey.numpadEnter): rename,
    SingleActivator(LogicalKeyboardKey.f2): rename,
    SingleActivator(LogicalKeyboardKey.arrowUp, alt: true): moveUp,
    SingleActivator(LogicalKeyboardKey.arrowDown, alt: true): moveDown,
    SingleActivator(LogicalKeyboardKey.arrowLeft, alt: true): outdent,
    SingleActivator(LogicalKeyboardKey.arrowRight, alt: true): indent,
    SingleActivator(LogicalKeyboardKey.delete): remove,
    SingleActivator(LogicalKeyboardKey.backspace): remove,
  };
}
