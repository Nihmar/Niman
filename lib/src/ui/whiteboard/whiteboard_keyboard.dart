/// The whiteboard by its keys alone (#1610).
library;

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show BuildContext, KeyEventResult;
import 'package:niman/src/ui/whiteboard/whiteboard_add_sheet.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_adding.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_controller.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_flows.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_keys.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_viewport.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_walk.dart';

/// Does what the keys ask while the surface has the keyboard.
final class WhiteboardKeyboard {
  /// The keys of [controller], adding through [adding] and opening through
  /// [flows]. [openMenu] opens the commands of what is selected and [toBars]
  /// takes the keyboard to the bars; each says whether there was one.
  new({
    required this.controller,
    required this.adding,
    required this.flows,
    required this.onFit,
    required this.openMenu,
    required this.tools,
    required this.toBars,
  });

  /// The whiteboard.
  final WhiteboardController controller;

  /// What adds cards.
  final WhiteboardAdding adding;

  /// What opens and names them.
  final WhiteboardFlows flows;

  /// Shows everything.
  final VoidCallback onFit;

  /// Opens the menu of what is selected.
  final bool Function() openMenu;

  /// The toolbar, which what can be added opens from.
  final BuildContext? Function() tools;

  /// Moves the keyboard to the bars.
  final bool Function() toBars;

  /// How far an arrow key moves a card, and with Shift.
  static const double _step = 10;
  static const double _fineStep = 1;

  /// How far it moves the surface when nothing is selected, in pixels.
  static const double _pan = 64;

  /// Does what [event] asks.
  KeyEventResult handle(KeyEvent event) {
    final keys = HardwareKeyboard.instance;
    final command = whiteboardKeyCommand(
      event,
      control: keys.isControlPressed || keys.isMetaPressed,
      shift: keys.isShiftPressed,
      alt: keys.isAltPressed,
    );
    if (command == null) return KeyEventResult.ignored;
    if (event is KeyRepeatEvent && !_repeats.contains(command)) {
      return KeyEventResult.handled;
    }
    return _run(command, event)
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }

  static const Set<WhiteboardKeyCommand> _repeats = {
    WhiteboardKeyCommand.undo,
    WhiteboardKeyCommand.redo,
    WhiteboardKeyCommand.next,
    WhiteboardKeyCommand.previous,
    WhiteboardKeyCommand.move,
    WhiteboardKeyCommand.zoomIn,
    WhiteboardKeyCommand.zoomOut,
  };

  /// Whether [command] was the whiteboard's: a key that has nothing to do here
  /// goes on to the app.
  bool _run(WhiteboardKeyCommand command, KeyEvent event) {
    final selection = controller.selection;
    final viewport = controller.viewport;
    switch (command) {
      case WhiteboardKeyCommand.undo:
        flows.undo();
      case WhiteboardKeyCommand.redo:
        controller.commands.redo();
      case WhiteboardKeyCommand.copy:
        return adding.copy();
      case WhiteboardKeyCommand.cut:
        return adding.copy(cut: true);
      case WhiteboardKeyCommand.paste:
        unawaited(adding.paste());
      case WhiteboardKeyCommand.selectAll:
        selection.selectAll(controller.scene?.nodes.keys ?? const []);
      case WhiteboardKeyCommand.delete:
        if (selection.isEmpty) return false;
        controller.commands.deleteSelected();
      case WhiteboardKeyCommand.leave:
        // One thing at a time.
        if (controller.preview.busy) {
          controller.gestures.cancel();
        } else if (selection.connecting != null) {
          selection.stopConnecting();
        } else if (selection.isEmpty) {
          return false;
        } else {
          selection.clear();
        }
      case WhiteboardKeyCommand.next:
        return _walk(forward: true);
      case WhiteboardKeyCommand.previous:
        return _walk(forward: false);
      case WhiteboardKeyCommand.keep:
        selection.keepCurrent();
      case WhiteboardKeyCommand.activate:
        return _activate();
      case WhiteboardKeyCommand.menu:
        return openMenu();
      case WhiteboardKeyCommand.bars:
        return toBars();
      case WhiteboardKeyCommand.add:
        unawaited(adding.askWhatToAdd(from: tools()));
      case WhiteboardKeyCommand.addText:
        unawaited(adding.add(WhiteboardAddKind.text));
      case WhiteboardKeyCommand.addFile:
        unawaited(adding.add(WhiteboardAddKind.libraryFile));
      case WhiteboardKeyCommand.addWebPage:
        unawaited(adding.add(WhiteboardAddKind.webPage));
      case WhiteboardKeyCommand.addGroup:
        unawaited(adding.add(WhiteboardAddKind.group));
      case WhiteboardKeyCommand.connect:
        if (selection.nodes.isEmpty) return false;
        controller.toggleConnecting();
      case WhiteboardKeyCommand.zoomIn:
        viewport.zoomTo(viewport.zoom * whiteboardZoomStep);
      case WhiteboardKeyCommand.zoomOut:
        viewport.zoomTo(viewport.zoom / whiteboardZoomStep);
      case WhiteboardKeyCommand.zoomReset:
        viewport.zoomTo(1);
      case WhiteboardKeyCommand.fit:
        onFit();
      case WhiteboardKeyCommand.move:
        _move(event);
    }
    return true;
  }

  void _move(KeyEvent event) {
    final to = whiteboardArrowKey(event.logicalKey)!;
    if (controller.selection.nodes.isEmpty) {
      return controller.viewport.panBy(to * -_pan);
    }
    final fine = HardwareKeyboard.instance.isShiftPressed;
    controller
      ..commands.moveSelected(
        to * (fine ? _fineStep : _step),
        // A key held down is one step of undo.
        remember: event is KeyDownEvent,
      )
      ..reveal();
  }

  bool _activate() {
    final selection = controller.selection;
    if (selection.connecting case final connecting?) {
      final target = connecting.target;
      if (target != null) controller.finishConnecting(target);
      return true;
    }
    if (selection.arrow == null && selection.single == null) return false;
    unawaited(flows.activate());
    return true;
  }

  /// Goes to the next card, or to the previous one: false past the last, for
  /// Tab to go on to the bars and out of the whiteboard.
  bool _walk({required bool forward}) {
    final scene = controller.scene;
    if (scene == null) return false;
    final selection = controller.selection;
    final connecting = selection.connecting;
    final stops = whiteboardStops(
      scene,
      arrows: connecting == null && !selection.picking,
    );
    if (connecting != null) {
      stops.removeWhere((stop) => stop.id == connecting.from);
      final stop = stopAfter(stops, connecting.target, forward: forward);
      if (stop == null) return false;
      selection.aim(stop.id);
    } else {
      final stop = stopAfter(
        stops,
        selection.arrow ?? selection.current,
        forward: forward,
      );
      if (stop == null) return false;
      stop.arrow ? selection.selectArrow(stop.id) : selection.walkTo(stop.id);
    }
    controller.reveal();
    return true;
  }
}
