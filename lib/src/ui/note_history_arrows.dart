/// Back and forward through the notes shown, as two arrows beside the
/// sidebar's toggle in the title bar; Back goes up the page on screen first.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/key_map.dart';
import 'package:niman/src/ui/shell_note_history.dart';
import 'package:niman/src/ui/shell_workspace.dart';
import 'package:niman/src/ui/strings.dart';

/// The two arrows. Each is disabled in its place when there is nowhere to go,
/// and they follow the history by themselves: only they are built again when
/// the history moves, never the bar or the shell that hold them.
final class NoteHistoryArrows extends StatefulWidget {
  /// The arrows of [history], over the notes [workspace] shows.
  const new({required this.workspace, required this.history, super.key});

  /// What each arrow is wide, the bar's room for them two.
  static const double side = 30;

  /// The notes and their history.
  final ShellWorkspace workspace;

  /// Steps through it.
  final NoteHistoryNavigator history;

  @override
  State<NoteHistoryArrows> createState() => _NoteHistoryArrowsState();
}

final class _NoteHistoryArrowsState extends State<NoteHistoryArrows> {
  late bool _back = _canBack;
  late bool _forward = _canForward;

  bool get _canBack => widget.history.canBack;
  bool get _canForward => widget.workspace.history.next != null;

  late Listenable _moves = _movesOf(widget);

  static Listenable _movesOf(NoteHistoryArrows arrows) => Listenable.merge([
    arrows.workspace.controller,
    arrows.history.page()?.changes,
  ]);

  @override
  void initState() {
    super.initState();
    _moves.addListener(_follow);
  }

  @override
  void didUpdateWidget(NoteHistoryArrows old) {
    super.didUpdateWidget(old);
    if (old.workspace == widget.workspace && old.history == widget.history) {
      return;
    }
    _moves.removeListener(_follow);
    _moves = _movesOf(widget)..addListener(_follow);
    _follow();
  }

  @override
  void dispose() {
    _moves.removeListener(_follow);
    super.dispose();
  }

  void _follow() {
    if (!mounted || (_back == _canBack && _forward == _canForward)) return;
    setState(() {
      _back = _canBack;
      _forward = _canForward;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<KeyMap>(
      valueListenable: AppKeyMap.current,
      builder: (context, keyMap, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _arrow(
            key: const Key('title-back'),
            icon: Icons.arrow_back,
            label: AppStrings.shortcutNoteBack,
            command: AppCommand.noteBack,
            keyMap: keyMap,
            onPressed: _back ? () => unawaited(widget.history.back()) : null,
          ),
          _arrow(
            key: const Key('title-forward'),
            icon: Icons.arrow_forward,
            label: AppStrings.shortcutNoteForward,
            command: AppCommand.noteForward,
            keyMap: keyMap,
            onPressed: _forward
                ? () => unawaited(widget.history.forward())
                : null,
          ),
        ],
      ),
    );
  }

  Widget _arrow({
    required Key key,
    required IconData icon,
    required String label,
    required AppCommand command,
    required KeyMap keyMap,
    required VoidCallback? onPressed,
  }) => SizedBox.square(
    dimension: NoteHistoryArrows.side,
    child: IconButton(
      key: key,
      tooltip: tooltipWithKeys(label, keyMap.bindingOf(command)),
      icon: Icon(icon),
      iconSize: 18,
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      onPressed: onPressed,
    ),
  );
}
