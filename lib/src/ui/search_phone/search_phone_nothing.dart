import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// What a list of the phone's Search page says when nothing matches.
final class SearchPhoneNothing extends StatelessWidget {
  /// The line.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          AppStrings.paletteNoResults,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
