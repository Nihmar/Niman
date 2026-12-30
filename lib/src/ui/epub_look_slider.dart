/// A titled slider of the books' look sheet, with what it amounts to beside
/// its title.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_spacing.dart';
import 'package:niman/src/ui/strings.dart';

/// A row setting a number of the look.
final class EpubLookSlider extends StatelessWidget {
  /// The slider at [value], between [min] and [max]; [sliderKey] is the
  /// slider's own. With [enabled] off it keeps its place, greyed.
  const new({
    required this.sliderKey,
    required this.title,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onAdjust,
    required this.onPick,
    this.enabled = true,
    super.key,
  });

  /// The slider of [measure] in [look], called [sliderKey] after it. A
  /// measure that has no value of its own stands at [automatic].
  factory measure(
    EpubMeasure measure, {
    required EpubLook look,
    required ValueChanged<EpubLook> onAdjust,
    required ValueChanged<EpubLook> onPick,
    double? automatic,
    String? disabledLabel,
  }) {
    final set = look.spacing[measure];
    final value = (set ?? automatic ?? measure.max).clamp(
      measure.min,
      measure.max,
    );
    // Where it stands by itself is no choice: the text goes on following
    // what it followed.
    EpubLook at(double value) {
      final picked = measure.normalize(value);
      return look.copyWith(
        spacing: look.spacing.withMeasure(
          measure,
          picked == measure.normalize(automatic ?? measure.max) &&
                  measure.standard == null
              ? null
              : picked,
        ),
      );
    }

    return EpubLookSlider(
      sliderKey: Key('epub-look-${measure.name}'),
      title: epubMeasureTitle(measure),
      label: disabledLabel ?? epubMeasureLabel(measure, set),
      value: value,
      min: measure.min,
      max: measure.max,
      divisions: measure.divisions,
      enabled: disabledLabel == null,
      onAdjust: (value) => onAdjust(at(value)),
      onPick: (value) => onPick(at(value)),
    );
  }

  /// The slider's key.
  final Key sliderKey;

  /// What it sets.
  final String title;

  /// What the value reads as.
  final String label;

  /// Where the slider stands.
  final double value;

  /// Its least.
  final double min;

  /// Its most.
  final double max;

  /// Its steps.
  final int divisions;

  /// Whether it can be moved.
  final bool enabled;

  /// The slider moved: a value to show on the book.
  final ValueChanged<double> onAdjust;

  /// The slider was let go: a value to keep.
  final ValueChanged<double> onPick;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final color = enabled ? null : Theme.of(context).disabledColor;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: text.bodyLarge?.copyWith(color: color),
                ),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 176),
                child: Text(
                  label,
                  textAlign: TextAlign.end,
                  style: TextStyle(color: color),
                ),
              ),
            ],
          ),
          MergeSemantics(
            child: Semantics(
              label: title,
              child: Slider(
                key: sliderKey,
                value: value,
                min: min,
                max: max,
                divisions: divisions,
                semanticFormatterCallback: (_) => label,
                onChanged: enabled ? onAdjust : null,
                onChangeEnd: onPick,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What [measure] is called.
String epubMeasureTitle(EpubMeasure measure) => switch (measure) {
  EpubMeasure.weight => AppStrings.epubWeightTitle,
  EpubMeasure.letters => AppStrings.epubLetterSpacingTitle,
  EpubMeasure.words => AppStrings.epubWordSpacingTitle,
  EpubMeasure.lines => AppStrings.epubLineSpacingTitle,
  EpubMeasure.paragraphs => AppStrings.epubParagraphSpacingTitle,
  EpubMeasure.indent => AppStrings.epubIndentTitle,
  EpubMeasure.margin => AppStrings.epubMarginTitle,
  EpubMeasure.column => AppStrings.noteColumnWidthTitle,
};

/// What [value] of [measure] reads as; null for what the notes have.
String epubMeasureLabel(EpubMeasure measure, double? value) {
  if (value == null) return AppStrings.epubColumnAsNotes;
  return switch (measure) {
    EpubMeasure.weight => '${value.round()}',
    EpubMeasure.letters ||
    EpubMeasure.words => AppStrings.textScaleValue(value),
    EpubMeasure.lines => AppStrings.epubNumber(value),
    EpubMeasure.paragraphs =>
      value == 0 ? AppStrings.epubSpacingNone : AppStrings.epubNumber(value),
    EpubMeasure.indent =>
      value == 0
          ? AppStrings.epubSpacingNone
          : '${AppStrings.epubNumber(value)} em',
    EpubMeasure.margin ||
    EpubMeasure.column => AppStrings.comicWidthValue(value),
  };
}
