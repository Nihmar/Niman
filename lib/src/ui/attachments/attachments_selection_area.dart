import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/ui/attachments/attachments_actions.dart';
import 'package:niman/src/ui/attachments/attachments_selection_bar.dart';

/// The attachment manager's files with the selection over them: its bar, on
/// the foot rather than beside it, so that starting or ending one moves
/// nothing; the keys, `Esc` to end it and `Ctrl`/`Cmd`+`A` to take every file;
/// and the system's Back, which ends it before it leaves the manager.
final class AttachmentsSelectionArea extends StatefulWidget {
  /// The selection of [actions] over [child].
  const new({required this.actions, required this.child, super.key});

  /// What is done to the files.
  final AttachmentsActions actions;

  /// The files.
  final Widget child;

  @override
  State<AttachmentsSelectionArea> createState() =>
      _AttachmentsSelectionAreaState();
}

final class _AttachmentsSelectionAreaState
    extends State<AttachmentsSelectionArea> {
  final FocusNode _focus = FocusNode(
    debugLabel: 'Attachments',
    skipTraversal: true,
  );
  late final Listenable _selecting =
      widget.actions.selection.marks.selectingListenable;

  @override
  void initState() {
    super.initState();
    _selecting.addListener(_changed);
  }

  @override
  void dispose() {
    _selecting.removeListener(_changed);
    _focus.dispose();
    super.dispose();
  }

  // The keys are the selection's from its first file, whatever had them.
  void _changed() {
    if (widget.actions.selection.selecting && !_focus.hasFocus) {
      _focus.requestFocus();
    }
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final keys = HardwareKeyboard.instance;
    final selection = widget.actions.selection;
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      return selection.takeBack()
          ? KeyEventResult.handled
          : KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.keyA &&
        (keys.isControlPressed || keys.isMetaPressed) &&
        !keys.isShiftPressed &&
        !keys.isAltPressed) {
      if (!widget.actions.busy.value) unawaited(selection.selectAll());
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _focus,
    autofocus: true,
    onKeyEvent: _key,
    child: ListenableBuilder(
      listenable: _selecting,
      builder: (context, files) {
        final selecting = widget.actions.selection.selecting;
        return PopScope(
          canPop: !selecting,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) widget.actions.selection.takeBack();
          },
          child: Stack(
            children: [
              Positioned.fill(child: files!),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: ValueListenableBuilder(
                  valueListenable: widget.actions.checking,
                  builder: (context, checking, _) => checking
                      ? const LinearProgressIndicator(
                          key: Key('attachments-checking'),
                          minHeight: 3,
                        )
                      : const SizedBox.shrink(),
                ),
              ),
              if (selecting)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: AttachmentsSelectionBar(actions: widget.actions),
                ),
            ],
          ),
        );
      },
      child: widget.child,
    ),
  );
}
