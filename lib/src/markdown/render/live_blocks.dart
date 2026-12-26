/// What `live` mode draws *instead of* source it hides: a display formula in
/// place of its `$$` lines, a picture under the line that embeds it.
///
/// Both are laid out beside the line's paragraph rather than inside it: the
/// paragraph keeps the source, every character at its own offset, so the
/// caret, the hit test and the selection go on measuring text and nothing
/// else (approach B, `docs/records/unified-surface.md` §8.6.0). A widget *inside*
/// the paragraph would be a code unit the source does not have — the
/// correction table §8.6.0 point 3 describes — which the inline cases need
/// and these do not.
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/markdown/live_inlines.dart';
import 'package:niman/src/markdown/render/diagram_view.dart';
import 'package:niman/src/markdown/render/embed_view.dart';
import 'package:niman/src/markdown/render/fence_scope.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/markdown/render/math_text.dart';
import 'package:niman/src/preview/math_cache.dart';
import 'package:niman/src/preview/math_widget.dart';

/// A display formula as `live` draws it: its lines, `[start, end)`, and its
/// TeX.
typedef LiveFormula = ({int start, int end, String tex});

/// A Mermaid diagram as `live` draws it: its fence's lines, `[start, end)`,
/// and the source between them (#530) — on its first line, the one it is
/// drawn under, and null on the others, which only hide. A `todo` or
/// a `view` fence is drawn the same way, as what it asks for (#1152, #1599):
/// `fence` is its name, null for a diagram.
typedef LiveDiagram = ({int start, int end, String? source, String? fence});

/// [line] — the formula's first line, its source hidden — with the formula
/// typeset under it, centred as the read view centres it.
///
/// A tap on the formula lands on the line, which puts the caret in the block
/// and shows its source.
Widget liveFormulaUnder(
  Widget line, {
  required MathCache cache,
  required String tex,
  required MarkdownTheme theme,
  required double maxWidth,
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: <Widget>[
    line,
    Padding(
      padding: EdgeInsets.symmetric(vertical: theme.blockSpacing / 2),
      // Center hands the view its own width back: a formula laid out on the
      // column's tight width is drawn from its left edge (#252).
      child: Center(
        child: BlockMathView(
          cache: cache,
          maxWidth: maxWidth,
          tex: tex,
          style: mathStyleFor(theme.body),
        ),
      ),
    ),
  ],
);

/// [line] — the fence's first line, its source hidden — with the diagram
/// drawn under it, as the read view draws it.
///
/// A tap on the diagram calls [onTapSource] with a line of the diagram's
/// own source (1-based) — its first, or the one a parse error names — for
/// the caret to go to, which shows the source again. [onPointerDown] hears
/// a pointer going down on it before the note does. [fenceLine] is the line
/// of the note the fence opens on, for the Edit button (#1415).
Widget liveDiagramUnder(
  Widget line, {
  required String source,
  required MarkdownTheme theme,
  required void Function(PointerDownEvent event) onPointerDown,
  required void Function(int line) onTapSource,
  int? fenceLine,
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: <Widget>[
    line,
    Listener(
      onPointerDown: onPointerDown,
      child: BlockDiagramView(
        source: source,
        theme: theme,
        onTapSource: onTapSource,
        fenceLine: fenceLine,
      ),
    ),
  ],
);

/// [line] — the first line of the fence called [language], its source hidden —
/// with what the fence asks for drawn under it, as the read view draws it
/// (#1152, #1599).
///
/// [onTapSource] and [onPointerDown] are as for [liveDiagramUnder]: a tap on
/// the head or on an error puts the caret in the block, which shows its
/// source again.
Widget liveFenceUnder(
  Widget line, {
  required String language,
  required String source,
  required MarkdownTheme theme,
  required void Function(PointerDownEvent event) onPointerDown,
  required void Function(int line) onTapSource,
  required int fenceLine,
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: <Widget>[
    line,
    Listener(
      onPointerDown: onPointerDown,
      child: Builder(
        builder: (context) =>
            FenceScope.of(context, language)?.build(
              context,
              source: source,
              theme: theme,
              onTapSource: onTapSource,
              fenceLine: fenceLine,
            ) ??
            const SizedBox.shrink(),
      ),
    ),
  ],
);

/// [line] with its [pictures] drawn under it, each as the read view draws an
/// embed: the image when it resolves to one, the note's own words when not.
Widget livePicturesUnder(
  Widget line,
  List<LinePicture> pictures,
  Future<String?> Function(String target) resolve,
) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: <Widget>[
    line,
    for (final picture in pictures)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: EmbedView(
          target: picture.target,
          display: picture.display,
          placeholder: picture.source,
          onResolve: resolve,
        ),
      ),
  ],
);
