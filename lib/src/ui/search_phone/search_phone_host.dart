import 'package:flutter/widgets.dart';
import 'package:niman/src/ui/palette/palette_choice.dart';
import 'package:niman/src/ui/palette/palette_ranking.dart';
import 'package:niman/src/ui/search_phone/search_phone_toolbar.dart';

/// What the shell lends the Search page where it is the phone's: the tools its
/// app bar draws, and the palette it lists the commands and the settings of.
final class SearchPhoneHost {
  /// A host: the page tells [toolbar] what its bar needs, [ranking] makes what
  /// ranks the commands for a text and [run] does what a row of them picked,
  /// as the palette does.
  const new({required this.toolbar, required this.ranking, required this.run});

  /// What the page says to its app bar.
  final SearchPhoneToolbar toolbar;

  /// The palette's ranking of the commands that can run now.
  final PaletteRanking Function(BuildContext context) ranking;

  /// Runs what a row of the palette's lists picked.
  final void Function(BuildContext context, PaletteChoice choice) run;
}
