import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_colour.dart';
import 'package:niman/src/ui/strings.dart';

/// The name a person knows a ready [colour] by.
String draftColourLabel(DraftColour colour) => switch (colour) {
  DraftColour.grey => AppStrings.diagramBuilderColourGrey,
  DraftColour.red => AppStrings.diagramBuilderColourRed,
  DraftColour.orange => AppStrings.diagramBuilderColourOrange,
  DraftColour.yellow => AppStrings.diagramBuilderColourYellow,
  DraftColour.green => AppStrings.diagramBuilderColourGreen,
  DraftColour.teal => AppStrings.diagramBuilderColourTeal,
  DraftColour.blue => AppStrings.diagramBuilderColourBlue,
  DraftColour.purple => AppStrings.diagramBuilderColourPurple,
};

/// A disc of a part's colour (#1584), or, for none, an empty one.
final class ColourDisc extends StatelessWidget {
  /// The disc of [colour].
  const new(this.colour, {super.key});

  /// The colour, or null for none.
  final Color? colour;

  @override
  Widget build(BuildContext context) {
    final line = Theme.of(context).colorScheme.onSurface;
    if (colour == null) {
      return Icon(Icons.format_color_reset_outlined, size: 20, color: line);
    }
    return SizedBox.square(
      dimension: 20,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colour,
          shape: BoxShape.circle,
          border: Border.all(color: line.withValues(alpha: 0.5)),
        ),
      ),
    );
  }
}
