import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/feature_preset.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/ui/features/feature_preset_text.dart';
import 'package:niman/src/ui/strings.dart';

/// The presets of Settings → Features (#1109), pinned over the list: one
/// chip each, and **Custom** always last.
///
/// A preset only writes the switches; the chip that is selected is the one
/// the switches match, and a check stands in place of its icon: a check
/// that came and went would widen the chip and move the others under the
/// pointer. Custom is not an action. It is selected when the switches match
/// no preset, and dimmed while they match one. The chips wrap where the
/// screen is too narrow for one line.
final class FeaturePresetsStrip extends StatelessWidget {
  /// The strip for [features]; [onPick] gets the preset a chip was tapped
  /// for.
  const new({required this.features, required this.onPick, super.key});

  /// The library's switches as they stand.
  final Features features;

  /// Applies a preset.
  final ValueChanged<FeaturePreset> onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current = FeaturePreset.of(features);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              AppStrings.featuresPresetLabel.toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                letterSpacing: 0.8,
              ),
            ),
            for (final preset in FeaturePreset.values)
              ChoiceChip(
                key: Key('feature-preset-${preset.name}'),
                avatar: _icon(
                  featurePresetIcon(preset),
                  selected: current == preset,
                ),
                label: Text(featurePresetName(preset)),
                selected: current == preset,
                onSelected: (_) => onPick(preset),
                showCheckmark: false,
              ),
            // Never an action: a preset is a start, and Custom is what the
            // switches are once they match none.
            Opacity(
              opacity: current == null ? 1 : 0.45,
              child: ExcludeSemantics(
                excluding: current != null,
                child: IgnorePointer(
                  child: ChoiceChip(
                    key: const Key('feature-preset-custom'),
                    avatar: _icon(Icons.tune, selected: current == null),
                    label: Text(AppStrings.featurePresetCustom),
                    selected: current == null,
                    // Present so the chip draws enabled; the pointer never
                    // reaches it.
                    onSelected: (_) {},
                    showCheckmark: false,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Icon _icon(IconData icon, {required bool selected}) =>
      Icon(selected ? Icons.check : icon, size: 16);
}
