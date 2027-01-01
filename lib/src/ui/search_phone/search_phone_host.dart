import 'package:flutter/widgets.dart';
import 'package:niman/src/ui/palette/palette_choice.dart';
import 'package:niman/src/ui/palette/palette_ranking.dart';

/// What the shell lends the Search page where it is the phone's: the way out
/// of it, and the palette, which it opens and lists the commands and the
/// settings of.
final class SearchPhoneHost {
  /// A host: [onBack] leaves the page, [onPalette] opens the palette,
  /// [ranking] makes what ranks the commands for a text and [run] does what a
  /// row of them picked, as the palette does.
  const new({
    required this.onBack,
    required this.onPalette,
    required this.ranking,
    required this.run,
  });

  /// Leaves the page for the place under it.
  final VoidCallback onBack;

  /// Opens the command palette.
  final void Function(BuildContext context) onPalette;

  /// The palette's ranking of the commands that can run now.
  final PaletteRanking Function(BuildContext context) ranking;

  /// Runs what a row of the palette's lists picked.
  final void Function(BuildContext context, PaletteChoice choice) run;
}
