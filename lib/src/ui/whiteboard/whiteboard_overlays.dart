/// What a whiteboard has over its surface and over its List alike (#1611): the
/// button that adds a card, the question of an arrow half drawn, and the texts
/// to choose between.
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

/// The texts a merge kept twice, at the head until they are settled (#1616).
final class WhiteboardTwiceButton extends StatelessWidget {
  /// Nothing when [scene] has none.
  const new({required this.open, required this.scene, super.key});

  /// The open whiteboard.
  final WhiteboardWorkings open;

  /// Its cards.
  final WhiteboardScene scene;

  @override
  Widget build(BuildContext context) {
    final count = whiteboardTextsTwice(scene.document).length;
    if (count == 0) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: WhiteboardFocus.ordered(
          2,
          FilledButton.tonalIcon(
            key: const Key('whiteboard-texts-twice'),
            onPressed: open.flows.chooseTexts,
            icon: const Icon(Icons.call_split_outlined),
            label: Text(AppStrings.whiteboardTextsTwice(count)),
          ),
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
