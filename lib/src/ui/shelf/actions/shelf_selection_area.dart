import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/ui/shelf/actions/shelf_book_actions.dart';
import 'package:niman/src/ui/shelf/actions/shelf_selection_bar.dart';
import 'package:niman/src/ui/shelf/shelf_back.dart';

/// The library's page with the selection over it: the bar, on the page's foot
/// rather than beside it, so that starting or ending one moves nothing; the
/// keys — `Esc` ends it, `Ctrl`/`Cmd`+`A` takes every book —; and the
/// system's Back, which ends it before it leaves the page.
final class ShelfSelectionArea extends StatefulWidget {
  /// The selection of [actions] over [child]. [back] is where the shell
  /// offers the system's Back first; without one the area takes it itself.
  const new({required this.actions, required this.child, this.back, super.key});

  /// What is done to the books.
  final ShelfBookActions actions;

  /// The page.
  final Widget child;

  /// Where the shell offers the system's Back.
  final ShelfBack? back;

  @override
  State<ShelfSelectionArea> createState() => _ShelfSelectionAreaState();
}

final class _ShelfSelectionAreaState extends State<ShelfSelectionArea> {
  final FocusNode _focus = FocusNode(
    debugLabel: 'Shelf books',
    skipTraversal: true,
  );

  @override
  void initState() {
    super.initState();
    _selecting.addListener(_changed);
  }

  @override
  void didUpdateWidget(ShelfSelectionArea oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.actions != widget.actions) {
      oldWidget.actions.selection.marks.selectingListenable.removeListener(
        _changed,
      );
      _selecting.addListener(_changed);
    }
  }

  @override
  void dispose() {
    _selecting.removeListener(_changed);
    _focus.dispose();
    super.dispose();
  }

  Listenable get _selecting =>
      widget.actions.selection.marks.selectingListenable;

  // The keys are the selection's from its first book, whatever had them.
  void _changed() {
    if (widget.actions.selection.selecting && !_onBooks) _focus.requestFocus();
  }

  /// Whether the keyboard is on the books, and not in a text box over them.
  bool get _onBooks => _focus.hasFocus && !_typing;

  static bool get _typing =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<EditableText>() !=
      null;

  // A click among the books gives them the keyboard. One that something under
  // it takes for itself — the search box — comes after this and wins.
  void _clicked(PointerUpEvent event) {
    if (event.kind == PointerDeviceKind.mouse && !_focus.hasFocus) {
      _focus.requestFocus();
    }
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || _typing) return KeyEventResult.ignored;
    final keys = HardwareKeyboard.instance;
    final command = keys.isControlPressed || keys.isMetaPressed;
    final selection = widget.actions.selection;
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      return selection.takeBack()
          ? KeyEventResult.handled
          : KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.keyA &&
        command &&
        !keys.isShiftPressed &&
        !keys.isAltPressed) {
      if (!widget.actions.busy.value) unawaited(selection.selectAll());
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    // A place that is not the one shown stays mounted under a disabled
    // [TickerMode]: its selection must not hold the Back of the one that is.
    final shown = TickerMode.valuesOf(context).enabled;
    return Focus(
      focusNode: _focus,
      onKeyEvent: _key,
      child: Listener(
        onPointerUp: _clicked,
        child: ListenableBuilder(
          listenable: _selecting,
          builder: (context, page) {
            final selecting = widget.actions.selection.selecting;
            return PopScope(
              canPop: !selecting || !shown,
              onPopInvokedWithResult: (didPop, _) {
                // The shell asks through [ShelfSelectionArea.back].
                if (didPop || !shown || widget.back != null) return;
                widget.actions.selection.takeBack();
              },
              child: Stack(
                children: [
                  Positioned.fill(child: page!),
                  if (selecting)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: ShelfSelectionBar(actions: widget.actions),
                    ),
                ],
              ),
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}
