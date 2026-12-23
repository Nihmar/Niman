import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/draft_targets.dart';
import 'package:niman/src/diagrams/builder/draft_writer.dart';
import 'package:niman/src/diagrams/diagram_drawing.dart';
import 'package:niman/src/diagrams/diagram_painter.dart';
import 'package:niman/src/diagrams/diagram_result.dart';
import 'package:niman/src/diagrams/diagram_style.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/draft_summary.dart';
import 'package:niman/src/ui/diagram_builder/handle_centers.dart';
import 'package:niman/src/ui/diagram_builder/plus_handle.dart';
import 'package:niman/src/ui/diagram_builder/preview_handles.dart';
import 'package:niman/src/ui/diagram_builder/selection_outline_painter.dart';
import 'package:niman/src/ui/strings.dart';

/// How long the preview waits after an edit before it draws again.
const Duration previewDebounce = Duration(milliseconds: 150);

/// The diagram being built, drawn by the engine from the text the builder
/// writes (#1415): the note's own style, so it shows what the note will.
///
/// It is not drawn through the shared cache: every keystroke is a source
/// nobody will ask for again. A tap on a box selects the step or
/// participant it is drawn for; a flowchart's selected step carries its
/// **+** handles.
final class DiagramBuilderPreview extends StatefulWidget {
  /// A preview of [controller]'s draft drawn with [style].
  const new({
    required this.controller,
    required this.style,
    this.handlesFor,
    super.key,
  });

  /// What is being built.
  final DiagramBuilderController controller;

  /// The note's diagram style.
  final DiagramStyle style;

  /// The handles a flowchart's selected step carries for the draft, or
  /// null for a kind that has none.
  final PreviewHandles Function(DiagramDraft draft)? handlesFor;

  @override
  State<DiagramBuilderPreview> createState() => _DiagramBuilderPreviewState();
}

final class _DiagramBuilderPreviewState extends State<DiagramBuilderPreview> {
  final TransformationController _transform = TransformationController();
  Timer? _debounce;
  DiagramResult? _result;
  List<DraftTarget> _targets = const [];
  bool _fitted = true;
  Object? _fitKey;

  @override
  void initState() {
    super.initState();
    _draw();
    widget.controller.addListener(_onChanged);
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
    widget.controller.removeListener(_onChanged);
    _transform.dispose();
    super.dispose();
  }

  DiagramDraft get _draft => widget.controller.draft;

  /// A draft that was not complete says so at once; the rest waits for the
  /// edits to pause.
  void _onChanged() {
    _debounce?.cancel();
    _debounce = Timer(previewDebounce, () {
      if (!mounted) return;
      setState(_draw);
    });
    setState(() {});
  }

  void _draw() {
    if (draftEmptyHint(_draft) != null) {
      _result = null;
      _targets = const [];
      return;
    }
    final result = resolveDiagram(writeDraft(_draft), widget.style);
    _result = result;
    _targets = result is DiagramReady ? draftTargets(result.drawing) : const [];
  }

  void _fit() {
    setState(() {
      _fitted = true;
      _fitKey = null;
    });
  }

  Matrix4 _fitMatrix(Size viewport, Size drawing) {
    const margin = 12.0;
    final scale = [
      1.0,
      (viewport.width - 2 * margin) / drawing.width,
      (viewport.height - 2 * margin) / drawing.height,
    ].reduce((a, b) => a < b ? a : b).clamp(0.05, 1.0);
    final dx = (viewport.width - drawing.width * scale) / 2;
    final dy = (viewport.height - drawing.height * scale) / 2;
    return Matrix4.identity()
      ..translateByDouble(dx, dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  void _syncFit(Size viewport, Size drawing) {
    if (!_fitted) return;
    final key = (viewport, drawing);
    if (key == _fitKey) return;
    _fitKey = key;
    final matrix = _fitMatrix(viewport, drawing);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _transform.value = matrix;
    });
  }

  void _tap(Offset point) {
    final id = draftTargetAt(_targets, point);
    if (id != null) widget.controller.select(DraftBox(id), reveal: true);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final result = _result;
    final hint = draftEmptyHint(_draft);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Semantics(
                      container: true,
                      image: true,
                      label: draftSummary(_draft),
                      child: switch (result) {
                        DiagramReady(:final drawing) when hint == null =>
                          _canvas(drawing),
                        _ when hint != null => _placeholder(hint),
                        // The draft just stopped being empty: its drawing
                        // is on the way.
                        _ when _debounce?.isActive ?? false =>
                          const SizedBox.shrink(),
                        _ => _placeholder(AppStrings.diagramBuilderCannotDraw),
                      },
                    ),
                  ),
                  if (result is DiagramReady && hint == null)
                    Positioned(
                      top: 2,
                      right: 2,
                      child: IconButton(
                        key: const Key('builder-fit'),
                        tooltip: AppStrings.diagramBuilderFit,
                        icon: const Icon(Icons.fit_screen_outlined),
                        onPressed: _fit,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  AppStrings.diagramBuilderPreviewCaption,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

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
      _syncFit(viewport, drawing.size);
      return AnimatedBuilder(
        animation: _transform,
        builder: (context, _) {
          final matrix = _transform.value;
          final scale = matrix.getMaxScaleOnAxis();
          final selected = widget.controller.selected;
          final rect = selected == null
              ? null
              : draftTargetRect(_targets, selected);
          return Stack(
            children: [
              InteractiveViewer(
                transformationController: _transform,
                constrained: false,
                minScale: 0.1,
                maxScale: 4,
                boundaryMargin: const EdgeInsets.all(double.infinity),
                onInteractionStart: (_) => _fitted = false,
                child: GestureDetector(
                  key: const Key('builder-preview-canvas'),
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (details) => _tap(details.localPosition),
                  child: RepaintBoundary(
                    child: CustomPaint(
                      size: drawing.size,
                      painter: DiagramPainter(
                        drawing: drawing,
                        style: widget.style,
                      ),
                      foregroundPainter: SelectionOutlinePainter(
                        rect: rect,
                        color: Theme.of(context).colorScheme.primary,
                        width: 2.5 / (scale <= 0 ? 1 : scale),
                      ),
                    ),
                  ),
                ),
              ),
              ..._handles(rect, matrix, viewport),
            ],
          );
        },
      );
    },
  );

  List<Widget> _handles(Rect? rect, Matrix4 matrix, Size viewport) {
    final handles = widget.handlesFor?.call(_draft);
    final selected = widget.controller.selected;
    if (handles == null || rect == null || selected == null) return const [];
    final topLeft = MatrixUtils.transformPoint(matrix, rect.topLeft);
    final bottomRight = MatrixUtils.transformPoint(matrix, rect.bottomRight);
    final centers = handleCenters(
      Rect.fromPoints(topLeft, bottomRight),
      handles.direction,
    );
    Offset keep(Offset at) => Offset(
      at.dx.clamp(26, viewport.width - 26 < 26 ? 26 : viewport.width - 26),
      at.dy.clamp(26, viewport.height - 26 < 26 ? 26 : viewport.height - 26),
    );
    return [
      PlusHandle(
        key: const Key('builder-add-after'),
        center: keep(centers.after),
        label: AppStrings.diagramBuilderAddAfter,
        onPressed: () => handles.onAfter(selected),
      ),
      if (handles.canBeside(selected))
        PlusHandle(
          key: const Key('builder-add-beside'),
          center: keep(centers.beside),
          label: AppStrings.diagramBuilderAddBeside,
          onPressed: () => handles.onBeside(selected),
        ),
    ];
  }
}
