/// The library's files beside a desktop's surface (#1610): chosen, they get a
/// card in the middle; dragged, where they are let go.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_file_panel.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_scene.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_workings.dart';

/// The panel of one open whiteboard.
final class WhiteboardSidePanel extends StatefulWidget {
  /// The files to add to [open]; [onClose] puts it away.
  const new({required this.open, required this.onClose, super.key});

  /// Its width.
  static const double width = 288;

  /// The open whiteboard.
  final WhiteboardWorkings open;

  /// Puts it away.
  final VoidCallback onClose;

  @override
  State<WhiteboardSidePanel> createState() => _WhiteboardSidePanelState();
}

final class _WhiteboardSidePanelState extends State<WhiteboardSidePanel> {
  WhiteboardScene? _of;
  Set<String> _present = const {};
  final FocusNode _files = FocusNode(
    debugLabel: 'whiteboard files',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_lookForPresent());
    // The surface has the keyboard, and asked for this: an autofocus would
    // leave it there.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _files.traversalDescendants.firstOrNull?.requestFocus();
    });
  }

  @override
  void dispose() {
    _files.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(WhiteboardSidePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    unawaited(_lookForPresent());
  }

  /// Works out which files have a card, once for each change of the cards.
  Future<void> _lookForPresent() async {
    final scene = widget.open.controller.scene;
    if (identical(scene, _of)) return;
    _of = scene;
    final present = await widget.open.adding.ask.present();
    if (mounted && identical(scene, _of)) setState(() => _present = present);
  }

  @override
  Widget build(BuildContext context) {
    final open = widget.open;
    final onClose = widget.onClose;
    final theme = Theme.of(context);
    final services = open.adding.ask.services();
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) {
        if (event is! KeyDownEvent ||
            event.logicalKey != LogicalKeyboardKey.escape) {
          return KeyEventResult.ignored;
        }
        onClose();
        return KeyEventResult.handled;
      },
      child: Material(
        key: const Key('whiteboard-side-panel'),
        color: theme.colorScheme.surfaceContainerLow,
        child: SizedBox(
          width: WhiteboardSidePanel.width,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        open.sources.project?.project == null
                            ? AppStrings.whiteboardAddFromLibrary
                            : AppStrings.whiteboardFromProject,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    IconButton(
                      key: const Key('whiteboard-side-panel-close'),
                      tooltip: AppStrings.closeMenuTooltip,
                      icon: const Icon(Icons.close),
                      onPressed: onClose,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Focus(
                    focusNode: _files,
                    child: WhiteboardFilePanel(
                      find: services.findNotes ?? (_) async => const [],
                      recent: services.recentFiles,
                      present: _present,
                      exclude: open.adding.ask.libraryPath(),
                      project: open.sources.project,
                      draggable: true,
                      onPicked: (path) => open.adding.addFiles([path]),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
