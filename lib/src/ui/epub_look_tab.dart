/// The groups the books' look is set in, one at a time in its sheet: each has
/// a tab of its own, and goes back to its defaults by itself.
library;

import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_spacing.dart';
import 'package:niman/src/ui/strings.dart';

/// A group of the look's settings.
enum EpubLookTab {
  /// The face, its size and weight, and the room between letters and words.
  text([EpubMeasure.weight, EpubMeasure.letters, EpubMeasure.words], []),

  /// The room between lines and paragraphs, and how these are set.
  paragraphs(
    [EpubMeasure.lines, EpubMeasure.paragraphs, EpubMeasure.indent],
    [EpubToggle.justify, EpubToggle.hyphenate],
  ),

  /// The room around the text.
  page(
    [EpubMeasure.margin, EpubMeasure.column],
    [EpubToggle.pages, EpubToggle.twoPages],
  ),

  /// The colours, and what the book's own line shows.
  theme([], []);

  new(this.measures, this.toggles);

  /// The measures set here, in the order they are shown.
  final List<EpubMeasure> measures;

  /// The toggles set here, in the order they are shown.
  final List<EpubToggle> toggles;

  /// What the tab reads as.
  String get label => switch (this) {
    text => AppStrings.epubTabText,
    paragraphs => AppStrings.epubTabParagraphs,
    page => AppStrings.epubTabPage,
    theme => AppStrings.themeTitle,
  };

  /// [look] with what this tab sets as a fresh library has it.
  EpubLook reset(EpubLook look) {
    var spacing = look.spacing;
    for (final measure in measures) {
      spacing = spacing.withMeasure(measure, null);
    }
    for (final toggle in toggles) {
      spacing = spacing.withToggle(toggle, on: toggle.standard);
    }
    final reset = look.copyWith(spacing: spacing);
    return switch (this) {
      text => reset.copyWith(
        font: const EpubLook().font,
        textScale: defaultTextScale,
      ),
      paragraphs || page => reset,
      theme => reset.copyWith(
        clearTheme: true,
        clearBrightness: true,
        showClock: false,
        showBattery: false,
      ),
    };
  }
}
