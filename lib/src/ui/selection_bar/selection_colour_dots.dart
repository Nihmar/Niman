import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/ui/selection_bar/selection_offer.dart';
import 'package:niman/src/ui/strings.dart';

/// What the dot of [colour] does, as it is read out.
String _highlightIn(HighlightColour colour) => switch (colour) {
  HighlightColour.yellow => AppStrings.highlightInYellow,
  HighlightColour.green => AppStrings.highlightInGreen,
  HighlightColour.blue => AppStrings.highlightInBlue,
  HighlightColour.pink => AppStrings.highlightInPink,
};

/// The four colours as dots, the one last chosen ringed: a tap highlights
/// the selection in it, and that is all.
final class SelectionColourDots extends StatefulWidget {
  /// The dots of [highlight].
  const new({required this.highlight, super.key});

  /// What tells the last colour, and highlights.
  final SelectionHighlight highlight;

  /// What a dot takes on each side, to the thumb.
  static const double target = 44;

  /// What the four take across.
  static final double width = target * HighlightColour.values.length;

  @override
  State<SelectionColourDots> createState() => _SelectionColourDotsState();
}

final class _SelectionColourDotsState extends State<SelectionColourDots> {
  /// Unknown until the library says: the ring comes on then, in the room the
  /// dots have for it.
  HighlightColour? _last;

  @override
  void initState() {
    super.initState();
    unawaited(_ask());
  }

  Future<void> _ask() async {
    final last = await widget.highlight.last();
    if (mounted) setState(() => _last = last);
  }

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final colour in HighlightColour.values)
        _Dot(
          key: Key('selection-colour-${colour.id}'),
          colour: colour,
          last: colour == _last,
          onTap: () => widget.highlight.run(colour),
        ),
    ],
  );
}

final class _Dot extends StatelessWidget {
  const new({
    required this.colour,
    required this.last,
    required this.onTap,
    super.key,
  });

  final HighlightColour colour;
  final bool last;
  final VoidCallback onTap;

  static const double _side = 28;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = _highlightIn(colour);
    return Semantics(
      button: true,
      selected: last,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: InkResponse(
          onTap: onTap,
          radius: SelectionColourDots.target / 2,
          child: SizedBox.square(
            dimension: SelectionColourDots.target,
            child: Center(
              // The ring stands off the dot, by the bar's own colour.
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    width: 2,
                    color: last
                        ? theme.colorScheme.onSurface
                        : Colors.transparent,
                  ),
                ),
                child: Container(
                  width: _side,
                  height: _side,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    // The highlighter's colour whole, as its menu's swatches
                    // are: a tint would be the bar's colour as much.
                    color: colour
                        .tint(dark: theme.brightness == Brightness.dark)
                        .withValues(alpha: 1),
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
