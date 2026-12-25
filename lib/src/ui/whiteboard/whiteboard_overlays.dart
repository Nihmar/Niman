/// What a whiteboard has over its surface and over its List alike (#1611): the
/// button that adds a card, the question of an arrow half drawn, and what
/// its head says.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_connect_banner.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_focus.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_node_words.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_scene.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_workings.dart';
import 'package:niman/src/whiteboard/whiteboard_twice.dart';

/// The question of the arrow [open] has half drawn, at the head.
final class WhiteboardConnecting extends StatelessWidget {
  /// Nothing while no arrow waits for its card.
  const new({required this.open, required this.scene, super.key});

  /// The open whiteboard.
  final WhiteboardWorkings open;

  /// Its cards.
  final WhiteboardScene scene;

  @override
  Widget build(BuildContext context) {
    final selection = open.controller.selection;
    final from = scene.nodes[selection.connecting?.from];
    if (from == null) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: WhiteboardFocus.ordered(
          2,
          WhiteboardConnectBanner(
            from: whiteboardNodeTitle(from),
            onCancel: selection.stopConnecting,
          ),
        ),
      ),
    );
  }
}

/// What a whiteboard has at its head: the file that is gone and can be saved
/// again, else how many cards a finger has chosen, else the texts a merge kept
/// twice until they are settled (#1616).
final class WhiteboardHead extends StatelessWidget {
  /// The head of [open], whose cards are those of [scene].
  const new({required this.open, required this.scene, super.key});

  /// The open whiteboard.
  final WhiteboardWorkings open;

  /// Its cards.
  final WhiteboardScene scene;

  /// Whether the whiteboard [open] has something at its head for its file.
  static bool saysOf(WhiteboardWorkings open, WhiteboardScene scene) =>
      open.session.gone || whiteboardTextsTwice(scene.document).isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final selection = open.controller.selection;
    final twice = whiteboardTextsTwice(scene.document).length;
    final (key, icon, label, onPressed) = open.session.gone
        ? (
            'whiteboard-gone',
            Icons.save_outlined,
            AppStrings.whiteboardSaveAgain,
            open.session.retry,
          )
        : selection.choosing
        ? (
            'whiteboard-chosen',
            Icons.close,
            AppStrings.whiteboardChosen(selection.nodes.length),
            selection.clear,
          )
        : (
            'whiteboard-texts-twice',
            Icons.call_split_outlined,
            AppStrings.whiteboardTextsTwice(twice),
            open.flows.chooseTexts,
          );
    if (!open.session.gone && !selection.choosing && twice == 0) {
      return const SizedBox.shrink();
    }
    final button = FilledButton.tonalIcon(
      key: Key(key),
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: WhiteboardFocus.ordered(
          2,
          open.session.gone
              ? Tooltip(message: AppStrings.whiteboardGone, child: button)
              : button,
        ),
      ),
    );
  }
}

/// The button a thumb adds a card with.
final class WhiteboardAddButton extends StatelessWidget {
  /// Adds to [open].
  const new({required this.open, super.key});

  /// The open whiteboard.
  final WhiteboardWorkings open;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.bottomEnd,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: WhiteboardFocus.ordered(
        3,
        FloatingActionButton(
          key: const Key('whiteboard-add'),
          heroTag: null,
          tooltip: AppStrings.whiteboardAddCard,
          onPressed: () => open.adding.askWhatToAdd(),
          child: const Icon(Icons.add),
        ),
      ),
    ),
  );
}
