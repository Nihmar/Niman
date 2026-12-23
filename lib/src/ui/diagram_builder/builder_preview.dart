import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/draft_targets.dart';
import 'package:niman/src/diagrams/builder/draft_writer.dart';
import 'package:niman/src/diagrams/diagram_drawing.dart';
import 'package:niman/src/diagrams/diagram_painter.dart';
import 'package:niman/src/diagrams/diagram_result.dart';
import 'package:niman/src/diagrams/diagram_style.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/builder_deletes.dart';
import 'package:niman/src/ui/diagram_builder/draft_summary.dart';
import 'package:niman/src/ui/diagram_builder/preview_handles.dart';
import 'package:niman/src/ui/diagram_builder/preview_overlay.dart';
import 'package:niman/src/ui/diagram_builder/preview_view.dart';
import 'package:niman/src/ui/diagram_builder/selection_outline_painter.dart';
import 'package:niman/src/ui/strings.dart';

/// How long the preview waits after an edit before it draws again.
const Duration previewDebounce = Duration(milliseconds: 150);

/// The diagram being built, drawn by the engine from the text the builder
/// writes (#1415): the note's own style, so it shows what the note will.
///
/// It is not drawn through the shared cache: every keystroke is a source
/// nobody will ask for again. A tap on a part selects it, a tap on the
/// selected one opens its text there (#1583), and the selected step or
/// participant carries its **+** handles.
final class DiagramBuilderPreview extends StatefulWidget {
  /// A preview of [controller]'s draft drawn with [style].
  const new({
    required this.controller,
    required this.style,
    this.handlesFor,
    this.bar = true,
    super.key,
  });

  /// What is being built.
  final DiagramBuilderController controller;

  /// The note's diagram style.
  final DiagramStyle style;

  /// The handles the selected step or participant carries for the draft, or
  /// null for a kind that has none.
  final PreviewHandles Function(DiagramDraft draft)? handlesFor;

  /// Whether the selected part's bar is beside it; a phone has it at the
  /// bottom of the page.
  final bool bar;

  @override
  State<DiagramBuilderPreview> createState() => _DiagramBuilderPreviewState();
}

final class _DiagramBuilderPreviewState extends State<DiagramBuilderPreview> {
  final TransformationController _transform = TransformationController();
  final FocusNode _focus = FocusNode(skipTraversal: true);
  Timer? _debounce;
  DiagramResult? _result;
  List<DraftTarget> _targets = const [];

  /// The draft [_targets] are of: between an edit and its drawing it is not
  /// the controller's.
  late DiagramDraft _drawn;

  /// Whether the drawing is shown whole, and stays so as it changes.
  bool _fitted = true;

  /// The preview's size, and the drawing's, the view was last made for.
  (Size, Size)? _viewKey;

  /// What was selected, and whether its text was open, at the last change.
  DraftPart? _seenPart;
  bool _wasEditing = false;

  /// Where the text open on the drawing was last drawn, or null with none
  /// open: a title emptied to be typed anew is drawn nowhere.
  DraftTarget? _openAt;

  /// Where the selected line or frame was tapped, on the drawing, or null.
  Offset? _tappedAt;

  /// How far from a line a tap still takes it: a finger covers more than a
  /// pointer points at.
  static const double _fingerReach = 22;
  static const double _pointerReach = 8;

  /// The least height that leaves the drawing some once the caption has its
  /// own: under it, on a phone on its side or with its keyboard up, the
  /// drawing has it all and the fit button stands over its corner.
  static const double _roomForCaption = 180;

  DiagramBuilderController get _controller => widget.controller;

  DiagramDraft get _draft => _controller.draft;

  @override
  void initState() {
    super.initState();
    _draw();
    _seenPart = _controller.part;
    _controller.addListener(_onChanged);
  }

  @override
  void didUpdateWidget(DiagramBuilderPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onChanged);
      widget.controller.addListener(_onChanged);
    }
    if (oldWidget.style.cacheKey != widget.style.cacheKey) _draw();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.removeListener(_onChanged);
    _focus.dispose();
    _transform.dispose();
    super.dispose();
  }

  /// A draft that was not complete says so at once; the rest waits for the
  /// edits to pause.
  void _onChanged() {
    if (!identical(_draft, _drawn)) {
      _debounce?.cancel();
      _debounce = Timer(previewDebounce, _redraw);
    }
    final part = _controller.part;
    final editing = _controller.isEditingText;
    if (part != _seenPart) {
      _tappedAt = null;
      _bringIntoView();
    }
    // The view was held under the field: it is shown whole again.
    if (_wasEditing && !editing && _fitted) _viewKey = null;
    _seenPart = part;
    _wasEditing = editing;
    _openAt = editing ? _target ?? _openAt : null;
    setState(() {});
  }

  void _redraw() {
    if (!mounted) return;
    final before = _target?.face;
    setState(_draw);
    if (_controller.isEditingText) _openAt = _target ?? _openAt;
    _tappedAt = null;
    if (!_showsWhole) _bringIntoView(before: before);
  }

  void _draw() {
    _drawn = _draft;
    if (draftEmptyHint(_draft) != null) {
      _result = null;
      _targets = const [];
      return;
    }
    final result = resolveDiagram(writeDraft(_draft), widget.style);
    _result = result;
    _targets = result is DiagramReady
        ? draftTargets(_draft, result.drawing)
        : const [];
  }

  /// The selected part as it is drawn now, or null.
  DraftTarget? get _target {
    final part = _controller.part;
    if (part == null) return null;
    final drawn = followPart(part, _draft, _drawn);
    return drawn == null ? null : draftTargetOf(_targets, drawn);
  }

  /// Whether the view is the one that shows the drawing whole. With the
  /// field open it is held still under it.
  bool get _showsWhole => _fitted && !_controller.isEditingText;

  void _fit() => setState(() {
    _fitted = true;
    _viewKey = null;
  });

  /// Moves the view so that the selected part is in it, and, given where it
  /// was drawn [before], still where it was seen.
  void _bringIntoView({Rect? before}) {
    final viewport = _viewKey?.$1;
    final now = _target?.face;
    if (viewport == null || now == null || _showsWhole) return;
    _transform.value = followView(
      _transform.value,
      viewport,
      now: now,
      before: before,
    );
  }

  void _syncView(Size viewport, Size drawing) {
    final key = (viewport, drawing);
    if (key == _viewKey) return;
    final resized = _viewKey?.$1 != viewport;
    _viewKey = key;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _viewKey != key) return;
      if (_showsWhole) {
        _transform.value = fitView(
          viewport,
          drawing,
          handles: widget.handlesFor != null,
        );
      } else if (resized) {
        _bringIntoView();
      }
    });
  }

  void _tap(TapUpDetails details) {
    _focus.requestFocus();
    final point = _transform.toScene(details.localPosition);
    final reach = switch (details.kind) {
      PointerDeviceKind.mouse || PointerDeviceKind.trackpad => _pointerReach,
      _ => _fingerReach,
    };
    final hit = draftTargetAt(
      _targets,
      point,
      reach: reach / _transform.value.getMaxScaleOnAxis(),
    );
    final part = hit == null ? null : followPart(hit, _drawn, _draft);
    if (part != null && part == _controller.part) {
      _controller.editText();
      return;
    }
    // It is where the finger is: it needs no moving, and the second tap of
    // a double one lands on it.
    _seenPart = part;
    _controller.select(part, reveal: part != null);
    _tappedAt = part != null && _isWide(hit!) ? point : null;
  }

  /// Whether [part] reaches far from where it is tapped, so that its bar
  /// goes there.
  bool _isWide(DraftPart part) {
    final target = draftTargetOf(_targets, part);
    return target != null && (target.isFrame || target.line.isNotEmpty);
  }

  /// Opens the selected part's text, unless the drawing has no place for it:
  /// a slice past the palette's colours, a title not given yet.
  void _editText() {
    if (_target == null && identical(_draft, _drawn)) return;
    _controller.editText();
  }

  void _delete() {
    final part = _controller.part;
    if (part != null) unawaited(deletePart(context, _controller, part));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final result = _result;
    final hint = draftEmptyHint(_draft);
    final drawing = result is DiagramReady && hint == null
        ? result.drawing
        : null;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: LayoutBuilder(
          builder: (context, box) => Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: drawing != null
                          ? _canvas(drawing)
                          : _noDrawing(hint),
                    ),
                    if (box.maxHeight < _roomForCaption)
                      PositionedDirectional(
                        end: 0,
                        bottom: 0,
                        child: _fitButton(enabled: drawing != null),
                      ),
                  ],
                ),
              ),
              if (box.maxHeight >= _roomForCaption)
                _caption(canFit: drawing != null),
            ],
          ),
        ),
      ),
    );
  }

  /// What stands where there is no drawing: [hint], what the draft misses.
  Widget _noDrawing(String? hint) => Semantics(
    container: true,
    image: true,
    label: draftSummary(_draft),
    child: hint != null
        ? _placeholder(hint)
        // The draft just stopped being empty: its drawing is on the way.
        : _debounce?.isActive ?? false
        ? const SizedBox.expand()
        : _placeholder(AppStrings.diagramBuilderCannotDraw),
  );

  Widget _fitButton({required bool enabled}) => IconButton(
    key: const Key('builder-fit'),
    tooltip: AppStrings.diagramBuilderFit,
    icon: const Icon(Icons.fit_screen_outlined),
    onPressed: enabled ? _fit : null,
  );

  Widget _caption({required bool canFit}) => Padding(
    padding: const EdgeInsets.only(left: 12),
    child: Row(
      children: [
        Expanded(
          child: Text(
            AppStrings.diagramBuilderPreviewCaption,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        _fitButton(enabled: canFit),
      ],
    ),
  );

  Widget _placeholder(String text) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        text,
        key: const Key('builder-preview-placeholder'),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ),
  );

  Widget _canvas(DiagramDrawing drawing) => LayoutBuilder(
    builder: (context, box) {
      final viewport = box.biggest;
      _syncView(viewport, drawing.size);
      return AnimatedBuilder(
        animation: _transform,
        builder: (context, _) {
          final target = _target;
          final over = target ?? _openAt;
          return Stack(
            children: [
              Positioned.fill(child: _drawing(drawing, target)),
              if (over != null)
                Positioned.fill(
                  child: PreviewOverlay(
                    controller: _controller,
                    targets: _targets,
                    target: over,
                    view: _transform.value,
                    viewport: viewport,
                    handles: widget.handlesFor?.call(_draft),
                    tappedAt: _tappedAt,
                    bar: widget.bar,
                    onTextClosed: _focus.requestFocus,
                  ),
                ),
            ],
          );
        },
      );
    },
  );

  /// The drawing itself: moved and zoomed, tapped, and with the focus a tap
  /// gives it, the keys of what is selected.
  Widget _drawing(DiagramDrawing drawing, DraftTarget? target) {
    final scale = _transform.value.getMaxScaleOnAxis();
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter): _editText,
        const SingleActivator(LogicalKeyboardKey.f2): _editText,
        const SingleActivator(LogicalKeyboardKey.delete): _delete,
        const SingleActivator(LogicalKeyboardKey.backspace): _delete,
      },
      child: Focus(
        focusNode: _focus,
        child: Semantics(
          container: true,
          image: true,
          label: draftSummary(_draft),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapUp: _tap,
            child: InteractiveViewer(
              transformationController: _transform,
              constrained: false,
              minScale: 0.1,
              maxScale: 4,
              boundaryMargin: const EdgeInsets.all(double.infinity),
              onInteractionStart: (_) => _fitted = false,
              child: RepaintBoundary(
                key: const Key('builder-preview-canvas'),
                child: CustomPaint(
                  size: drawing.size,
                  painter: DiagramPainter(
                    drawing: drawing,
                    style: widget.style,
                  ),
                  foregroundPainter: SelectionOutlinePainter(
                    target: target,
                    color: Theme.of(context).colorScheme.primary,
                    width: 2.5 / (scale <= 0 ? 1 : scale),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
