import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/epub/contents/contents_entry.dart';
import 'package:niman/src/epub/contents/epub_contents_list.dart';
import 'package:niman/src/ui/epub_edit/contents/contents_command.dart';
import 'package:niman/src/ui/epub_edit/contents/contents_draft.dart';
import 'package:niman/src/ui/epub_edit/contents/contents_edit_row.dart';
import 'package:niman/src/ui/pointer_density.dart';

/// The entries of [draft], to be renamed, moved and nested: by a drag, by
/// their buttons, or by the keys, which are on one of them at a time.
final class ContentsEditList extends StatefulWidget {
  /// The list; [foot] comes after its last entry and scrolls with it.
  const new({
    required this.draft,
    required this.focusNode,
    this.foot,
    super.key,
  });

  /// The list being edited.
  final ContentsDraft draft;

  /// The keyboard's place in the list.
  final FocusNode focusNode;

  /// What stands under the entries, where there is no room for it under the
  /// list.
  final Widget? foot;

  @override
  State<ContentsEditList> createState() => _ContentsEditListState();
}

final class _ContentsEditListState extends State<ContentsEditList> {
  final ScrollController _scroll = ScrollController();
  ContentsRowShape? _shape;
  int _shown = -1;
  int? _renamed;
  bool _dragging = false;

  /// The files the reader opens.
  late Set<String> _spine;

  ContentsDraft get _draft => widget.draft;

  @override
  void initState() {
    super.initState();
    _shown = _draft.selected;
    _spine = _draft.book.spine.toSet();
    _draft.addListener(_changed);
    widget.focusNode.addListener(_focused);
  }

  @override
  void dispose() {
    _draft.removeListener(_changed);
    widget.focusNode.removeListener(_focused);
    _scroll.dispose();
    super.dispose();
  }

  void _focused() => setState(() {});

  void _changed() {
    _spine = _draft.book.spine.toSet();
    // The title is done with: the keys are the list's again.
    if (_renamed != null && _draft.renaming == null) {
      final elsewhere = FocusManager.instance.primaryFocus;
      if (elsewhere == null || _within(elsewhere)) {
        widget.focusNode.requestFocus();
      }
    }
    _renamed = _draft.renaming;
    if (_draft.selected != _shown) {
      _shown = _draft.selected;
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    }
    setState(() {});
  }

  bool _within(FocusNode node) =>
      node == widget.focusNode || node.ancestors.contains(widget.focusNode);

  /// Scrolls to the row the keys are on.
  void _reveal() {
    final shape = _shape;
    if (!mounted || shape == null || !_scroll.hasClients || _shown < 0) return;
    final position = _scroll.position;
    final top = _shown * shape.height;
    final least = top + shape.height - position.viewportDimension;
    final to = math.min(top, math.max(least, position.pixels));
    if (to != position.pixels) {
      _scroll.jumpTo(to.clamp(0.0, position.maxScrollExtent));
    }
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    // The keys are the title's while it is typed.
    if (_draft.renaming != null || event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    final index = _draft.selected;
    if (index < 0) return KeyEventResult.ignored;
    for (final MapEntry(key: keys, value: command)
        in ContentsCommand.keys.entries) {
      if (!keys.accepts(event, HardwareKeyboard.instance)) continue;
      _draft.run(command, index);
      return KeyEventResult.handled;
    }
    if (HardwareKeyboard.instance.isAltPressed) return KeyEventResult.ignored;
    final to = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowUp => index - 1,
      LogicalKeyboardKey.arrowDown => index + 1,
      LogicalKeyboardKey.pageUp => index - _page,
      LogicalKeyboardKey.pageDown => index + _page,
      LogicalKeyboardKey.home => 0,
      LogicalKeyboardKey.end => _draft.entries.length - 1,
      _ => null,
    };
    if (to == null) return KeyEventResult.ignored;
    _draft.select(to);
    return KeyEventResult.handled;
  }

  int get _page => math.max(
    1,
    _scroll.position.viewportDimension ~/ (_shape?.height ?? 40) - 1,
  );

  /// A row dropped before another, or moved by a screen reader's own action
  /// of the list, which knows nothing of what is nested in an entry.
  void _reordered(int from, int to) {
    final dragged = _dragging;
    _dragging = false;
    if (!dragged && to == from + 1) {
      _draft.run(ContentsCommand.moveDown, from);
    } else if (!dragged && to == from - 1) {
      _draft.run(ContentsCommand.moveUp, from);
    } else {
      _draft.move(from, to > from ? to + 1 : to);
    }
  }

  bool _isShown(int index) {
    final entry = _draft.entries[index];
    final landing = landingOf(_draft.entries, index);
    return entry.title.isNotEmpty &&
        landing != null &&
        _spine.contains(landing.file);
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: widget.focusNode,
    autofocus: true,
    includeSemantics: false,
    onKeyEvent: _key,
    child: LayoutBuilder(
      builder: (context, box) {
        final shape = _shape = ContentsRowShape.of(
          box.maxWidth,
          MediaQuery.textScalerOf(context),
          dense: pointerDense(Theme.of(context)),
        );
        return Scrollbar(
          controller: _scroll,
          child: CustomScrollView(
            key: const Key('contents-edit-list'),
            controller: _scroll,
            slivers: [
              SliverReorderableList(
                itemCount: _draft.entries.length,
                itemExtent: shape.height,
                proxyDecorator: _lifted,
                onReorderStart: (index) {
                  _dragging = true;
                  _draft.select(index);
                },
                // Dropped where it was: no word of it comes.
                onReorderEnd: (to) {
                  final from = _draft.selected;
                  if (to == from || to == from + 1) _dragging = false;
                },
                onReorderItem: _reordered,
                itemBuilder: (context, index) => _row(shape, index),
              ),
              if (widget.foot case final foot?) SliverToBoxAdapter(child: foot),
            ],
          ),
        );
      },
    ),
  );

  Widget _row(ContentsRowShape shape, int index) {
    final ContentsEntry(:id) = _draft.entries[index];
    return ContentsEditRow(
      key: ValueKey(id),
      draft: _draft,
      index: index,
      shape: shape,
      shown: _isShown(index),
      focused: widget.focusNode.hasPrimaryFocus && _draft.selected == index,
    );
  }

  Widget _lifted(Widget row, int index, Animation<double> animation) =>
      Material(
        elevation: 6,
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(6),
        child: row,
      );
}
