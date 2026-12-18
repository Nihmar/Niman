import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/ui/palette/palette_feature_line.dart';
import 'package:niman/src/ui/strings.dart';

/// The line under the palette's list: the keys, and a link to the Features
/// when what was typed found only commands of one that is off.
final class PaletteFooter extends StatelessWidget {
  /// The footer; with [keys] it names the keys, which a touch screen has none
  /// of (#230), and with [pinning] the one that pins.
  const new({
    required this.keys,
    required this.pinning,
    required this.offFeature,
    required this.onOpenFeatures,
    super.key,
  });

  /// Whether there is a keyboard to name the keys of.
  final bool keys;

  /// Whether a row can be pinned: Alt+P does it.
  final bool pinning;

  /// The feature [onOpenFeatures] leads to, when the query found its
  /// commands alone (#1109).
  final LibraryFeature? offFeature;

  /// Follows the link to Settings → Features.
  final VoidCallback onOpenFeatures;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            children: [
              Text(
                // Without a keyboard the arrows and alt+P are nothing to say:
                // the pin is a tap.
                !keys
                    ? AppStrings.paletteFooterTouch
                    : !pinning
                    ? AppStrings.paletteFooter
                    : '${AppStrings.paletteFooter} · '
                          '${AppStrings.palettePinFooter}',
                key: const Key('palette-footer'),
                style: muted,
              ),
              if (keys)
                Text(
                  ' · ${AppStrings.paletteFilterFooter}',
                  key: const Key('palette-footer-filter'),
                  style: muted,
                ),
            ],
          ),
          if (offFeature case final feature?)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: PaletteFeatureLine(
                feature: feature,
                onOpen: onOpenFeatures,
              ),
            ),
        ],
      ),
    );
  }
}
