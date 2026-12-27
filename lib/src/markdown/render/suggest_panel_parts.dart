/// What the panels that open at the caret while something is typed share —
/// the wikilink suggester's (#475) and the `/` menu's (#1465): their frame,
/// a row, the footer's keys, and their place.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/markdown/render/wikilink_panel.dart';
import 'package:niman/src/ui/keyboard_presence.dart';
import 'package:niman/src/ui/strings.dart';

/// The panel's box, [children] one under another in it.
final class SuggestPanelFrame extends StatelessWidget {
  /// Frames [children].
  const new({required this.children, super.key});

  /// The caption, the rows and the footer.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: wikilinkPanelWidth,
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        border: Border.all(color: scheme.outline),
        borderRadius: BorderRadius.circular(9),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x80000000),
            blurRadius: 30,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

/// One row: [child] over the highlight of the [selected] one, chosen by a tap.
final class SuggestPanelRow extends StatelessWidget {
  /// Draws [child] as a row [height] tall.
  const new({
    required this.height,
    required this.selected,
    required this.child,
    this.onTap,
    super.key,
  });

  /// The row's height.
  final double height;

  /// Whether Enter would take it.
  final bool selected;

  /// What a tap or a click does; null leaves the row to the keys.
  final VoidCallback? onTap;

  /// What the row says.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final row = SizedBox(
      height: height,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: ColoredBox(
              color: selected
                  ? scheme.surfaceContainerHigh
                  : Colors.transparent,
            ),
          ),
          if (selected)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 2,
              child: ColoredBox(color: scheme.primary),
            ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11),
              child: child,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return row;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: row,
      ),
    );
  }
}

/// The keys the panel takes, named at its foot.
final class SuggestPanelFooter extends StatelessWidget {
  /// The footer; [moves] names the arrows, [tabs] the Tab key, and [closes]
  /// sets Escape apart with a dot.
  const new({
    this.moves = true,
    this.tabs = true,
    this.closes = true,
    super.key,
  });

  /// Whether there are rows to move over.
  final bool moves;

  /// Whether Tab inserts too.
  final bool tabs;

  /// Whether a dot stands before Escape.
  final bool closes;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget key(String label) => Container(
      margin: const EdgeInsets.symmetric(horizontal: 1),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        border: Border.all(color: scheme.outline),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10.5, color: scheme.onSurface),
      ),
    );
    Widget label(String text) => Text(
      text,
      style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: scheme.outline)),
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 5,
        children: <Widget>[
          if (moves) ...<Widget>[
            key('↑'),
            key('↓'),
            label(AppStrings.wikilinkFooterMove),
            label('·'),
          ],
          key('⏎'),
          if (tabs) label(AppStrings.wikilinkFooterOr),
          if (tabs) key('Tab'),
          label(AppStrings.wikilinkFooterInsert),
          if (closes) label('·'),
          key('Esc'),
          label(AppStrings.wikilinkFooterClose),
        ],
      ),
    );
  }
}

/// [name] in [base], its run matching [query] in bold.
InlineSpan suggestMatchSpan(String name, String query, TextStyle base) {
  final at = query.isEmpty
      ? -1
      : name.toLowerCase().indexOf(query.toLowerCase());
  if (at < 0) return TextSpan(text: name, style: base);
  final end = at + query.length;
  return TextSpan(
    style: base,
    children: <InlineSpan>[
      if (at > 0) TextSpan(text: name.substring(0, at)),
      TextSpan(
        text: name.substring(at, end),
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      if (end < name.length) TextSpan(text: name.substring(end)),
    ],
  );
}

/// A panel under the caret, inside the note's pane, moving with both.
final class SuggestPanelAtCaret extends StatelessWidget {
  /// Places what [builder] draws, [heightOf] tall, by [caretRect] in
  /// [noteBox], again whenever [caretMoves] says so.
  const new({
    required this.caretMoves,
    required this.caretRect,
    required this.noteBox,
    required this.heightOf,
    required this.builder,
    super.key,
  });

  /// What moves the caret on screen.
  final Listenable caretMoves;

  /// The caret's rectangle in global coordinates, or null while it is not
  /// laid out.
  final Rect? Function() caretRect;

  /// The note's own box: the pane the panel stays inside.
  final RenderBox? Function() noteBox;

  /// The panel's height, for the flip above the caret.
  final double Function(double rowHeight, {required bool keys}) heightOf;

  /// The panel, its rows as tall as said, its keys named or not.
  final Widget Function(double rowHeight, {required bool keys}) builder;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // A keyboard plugged in while the panel is up brings its keys along.
    listenable: Listenable.merge([caretMoves, KeyboardPresence.shared]),
    builder: (context, _) {
      final overlay = Overlay.of(context).context.findRenderObject();
      final caret = caretRect();
      if (overlay is! RenderBox || !overlay.hasSize || caret == null) {
        return const SizedBox.shrink();
      }
      Rect toOverlay(Rect rect) => Rect.fromPoints(
        overlay.globalToLocal(rect.topLeft),
        overlay.globalToLocal(rect.bottomRight),
      );
      final box = noteBox();
      // A row is tapped on a touch screen, and taller for it; the keys are
      // named only where a keyboard has been seen to press them.
      final rowHeight = switch (Theme.of(context).platform) {
        TargetPlatform.android ||
        TargetPlatform.iOS => wikilinkPanelTouchRowHeight,
        _ => wikilinkPanelRowHeight,
      };
      final keys = KeyboardPresence.shared.attached;
      return WikilinkPanelPositioned(
        caret: toOverlay(caret),
        pane: box == null
            ? null
            : toOverlay(box.localToGlobal(Offset.zero) & box.size),
        height: heightOf(rowHeight, keys: keys),
        child: builder(rowHeight, keys: keys),
      );
    },
  );
}
