import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/attachments/attachments_actions.dart';
import 'package:niman/src/ui/strings.dart';

/// What a row and a tile of the attachment manager answer to (#1580): a press
/// opens or selects, a long press, a right click and the keyboard's menu keys
/// open the menu; [builder] draws it, told whether it is selected.
final class AttachmentInk extends StatelessWidget {
  /// The ink of [file], said to a screen reader as [label].
  const new({
    required this.file,
    required this.label,
    required this.actions,
    required this.builder,
    this.borderRadius,
    super.key,
  });

  /// The file.
  final Attachment file;

  /// What a screen reader says of it.
  final String label;

  /// What the gestures do.
  final AttachmentsActions actions;

  /// The corners of the splash.
  final BorderRadius? borderRadius;

  /// Draws the file; `selected` is null while nothing is being selected.
  final Widget Function(BuildContext context, {required bool? selected})
  builder;

  KeyEventResult _key(BuildContext context, KeyEvent event) {
    final keys = HardwareKeyboard.instance;
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final asked =
        event.logicalKey == LogicalKeyboardKey.contextMenu ||
        (event.logicalKey == LogicalKeyboardKey.f10 && keys.isShiftPressed);
    if (!asked) return KeyEventResult.ignored;
    actions.openMenu(file, anchor: menuAnchorOf(context));
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final selection = actions.selection;
    void held() => actions.held(file, anchor: menuAnchorOf(context));
    return ListenableBuilder(
      listenable: selection.marks,
      builder: (context, _) {
        final selected = selection.selecting
            ? selection.contains(file.path)
            : null;
        return Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: (_, event) => _key(context, event),
          child: Semantics(
            container: true,
            button: true,
            label: label,
            selected: selected,
            onTap: () => actions.pressed(file),
            onLongPress: held,
            onLongPressHint: AppStrings.homeTileActions,
            child: InkWell(
              key: Key('attachment-${file.path}'),
              borderRadius: borderRadius,
              // Said above, with the name of the long press.
              excludeFromSemantics: true,
              onTap: () => actions.pressed(file),
              onLongPress: held,
              onSecondaryTapDown: (details) => actions.openMenu(
                file,
                anchor: menuAnchorAt(details.globalPosition),
              ),
              child: builder(context, selected: selected),
            ),
          ),
        );
      },
    );
  }
}
