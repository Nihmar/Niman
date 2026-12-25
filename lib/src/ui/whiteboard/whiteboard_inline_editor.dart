/// A text card edited in place on the whiteboard (#1610).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/links/suggester.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/todo_link_options.dart';
import 'package:niman/src/ui/todo_link_suggestions.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_spelling.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_text_field.dart';

/// The editor that takes the place of a text card while it is being written;
/// every change is handed to [onChanged] and [onDone] closes it.
///
/// It is laid out and scaled as the card is. What goes with it — the notes a
/// `[[` offers, a phone's *Done* — is drawn over the surface at its own size,
/// so it can be read and touched whatever the zoom.
final class WhiteboardInlineEditor extends StatefulWidget {
  /// The editor of [initialText], edited as [onChanged] says and closed by
  /// [onDone].
  const new({
    required this.nodeId,
    required this.initialText,
    required this.onChanged,
    required this.onDone,
    this.suggester,
    this.spell,
    super.key,
  });

  /// The card being edited.
  final String nodeId;

  /// The card's text when editing started, and as the file has it since.
  final String initialText;

  /// Called with the whole text as it changes.
  final ValueChanged<String> onChanged;

  /// Called when editing ends (Escape, a tap elsewhere or Done).
  final VoidCallback onDone;

  /// The library the notes of a `[[` link come from; null offers none.
  final WikilinkSuggester? suggester;

  /// The library's spelling; null checks none.
  final EditorSpellCheck? spell;

  @override
  State<WhiteboardInlineEditor> createState() => _WhiteboardInlineEditorState();
}

final class _WhiteboardInlineEditorState extends State<WhiteboardInlineEditor> {
  late final WhiteboardTextController _controller = WhiteboardTextController(
    spell: widget.spell,
    text: widget.initialText,
  );
  late final TodoLinkSuggestions _links = TodoLinkSuggestions(
    _controller,
    () => widget.suggester,
  );
  final FocusNode _focus = FocusNode();
  final OverlayPortalController _beside = OverlayPortalController();
  bool _hadFocus = false;

  /// The text as [WhiteboardInlineEditor.onChanged] last heard it.
  late String _told = widget.initialText;

  /// The pointer that went down on the editor and is still down.
  int? _pointer;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
    _controller.addListener(_onText);
    _beside.show();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void didUpdateWidget(WhiteboardInlineEditor old) {
    super.didUpdateWidget(old);
    if (old.nodeId != widget.nodeId) {
      _links.close();
      _controller.text = _told = widget.initialText;
      _hadFocus = false;
      return;
    }
    // Only a text that changed in the file is taken: what is being written
    // here is ahead of it, and is not put back.
    final written = widget.initialText;
    if (written == old.initialText || written == _controller.text) return;
    _told = written;
    final caret = _controller.selection.extentOffset;
    _controller.value = TextEditingValue(
      text: written,
      selection: TextSelection.collapsed(
        offset: caret < 0 ? written.length : math.min(caret, written.length),
      ),
    );
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_onFocus)
      ..dispose();
    _links.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onText() {
    final text = _controller.text;
    if (text == _told) return;
    _told = text;
    widget.onChanged(text);
  }

  void _onFocus() {
    if (_focus.hasFocus) {
      _hadFocus = true;
      return;
    }
    if (!_hadFocus) return;
    if (_pointer != null) {
      // The surface takes the focus at every press, on this card too.
      _focus.requestFocus();
      return;
    }
    final app = WidgetsBinding.instance.lifecycleState;
    // Another window in front: the field has the focus again when it goes.
    if (app != null && app != AppLifecycleState.resumed) return;
    widget.onDone();
  }

  void _released(int pointer) {
    if (_pointer == pointer) _pointer = null;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return OverlayPortal.overlayChildLayoutBuilder(
      controller: _beside,
      overlayChildBuilder: _overCard,
      child: Listener(
        onPointerDown: (event) => _pointer = event.pointer,
        onPointerUp: (event) => _released(event.pointer),
        onPointerCancel: (event) => _released(event.pointer),
        child: Material(
          key: Key('whiteboard-inline-editor-${widget.nodeId}'),
          color: scheme.surfaceContainerHighest,
          elevation: 3,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: scheme.primary, width: 2),
          ),
          child: TextFieldTapRegion(
            onTapOutside: (_) => widget.onDone(),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: WhiteboardTextField(
                fieldKey: Key('whiteboard-inline-field-${widget.nodeId}'),
                controller: _controller,
                focusNode: _focus,
                links: _links,
                expands: true,
                onEscape: widget.onDone,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _overCard(BuildContext context, OverlayChildLayoutInfo info) {
    final card = MatrixUtils.transformRect(
      info.childPaintTransform,
      Offset.zero & info.childSize,
    );
    final media = MediaQuery.of(context);
    final free = Rect.fromLTRB(
      media.viewPadding.left + 8,
      media.viewPadding.top + 8,
      info.overlaySize.width - media.viewPadding.right - 8,
      info.overlaySize.height -
          math.max(media.viewInsets.bottom, media.viewPadding.bottom) -
          8,
    );
    return CustomMultiChildLayout(
      delegate: _BesideCard(
        card: card,
        free: free,
        direction: Directionality.of(context),
      ),
      children: [
        LayoutId(
          id: _Beside.links,
          // With no note to offer there is no sheet, nor its shadow.
          child: ListenableBuilder(
            listenable: _links,
            builder: (context, _) => _links.isOpen
                ? Material(
                    elevation: 6,
                    borderRadius: BorderRadius.circular(10),
                    clipBehavior: Clip.antiAlias,
                    child: SingleChildScrollView(
                      child: TodoLinkOptions(suggestions: _links),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ),
        if (thumbDense(Theme.of(context)))
          LayoutId(
            id: _Beside.done,
            child: TextFieldTapRegion(
              child: FilledButton.icon(
                key: const Key('whiteboard-inline-done'),
                onPressed: widget.onDone,
                icon: const Icon(Icons.check),
                label: Text(AppStrings.todoDone),
              ),
            ),
          ),
      ],
    );
  }
}

enum _Beside { links, done }

/// *Done* above the card and the notes under it, both kept on screen: over
/// the card where there is no room beside it.
final class _BesideCard extends MultiChildLayoutDelegate {
  new({required this.card, required this.free, required this.direction});

  final Rect card;
  final Rect free;
  final TextDirection direction;

  static const double _gap = 6;
  static const double _width = 340;
  static const double _least = 160;

  Offset _inside(Offset at, Size size) => Offset(
    at.dx.clamp(free.left, math.max(free.left, free.right - size.width)),
    at.dy.clamp(free.top, math.max(free.top, free.bottom - size.height)),
  );

  @override
  void performLayout(Size size) {
    final wide = math.max<double>(0, free.width);
    final high = math.max<double>(0, free.height);
    final ltr = direction == TextDirection.ltr;
    if (hasChild(_Beside.done)) {
      final done = layoutChild(
        _Beside.done,
        BoxConstraints(maxWidth: wide, maxHeight: high),
      );
      positionChild(
        _Beside.done,
        _inside(
          Offset(
            ltr ? card.right - done.width : card.left,
            card.top - done.height - _gap,
          ),
          done,
        ),
      );
    }
    final under = free.bottom - card.bottom - _gap;
    final over = card.top - free.top - _gap;
    final below = under >= _least || under >= over;
    final links = layoutChild(
      _Beside.links,
      BoxConstraints(
        minWidth: math.min(_width, wide),
        maxWidth: math.min(_width, wide),
        maxHeight: math.min(high, math.max(_least, below ? under : over)),
      ),
    );
    positionChild(
      _Beside.links,
      _inside(
        Offset(
          ltr ? card.left : card.right - links.width,
          below ? card.bottom + _gap : card.top - links.height - _gap,
        ),
        links,
      ),
    );
  }

  @override
  bool shouldRelayout(_BesideCard oldDelegate) =>
      oldDelegate.card != card ||
      oldDelegate.free != free ||
      oldDelegate.direction != direction;
}
