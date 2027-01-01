import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// What a catalog's row offers for a book already in the library: a check
/// with **In the library** and **Open**, in one rounded control, so the state
/// reads at a glance down a long list. Where there is no room for both side
/// by side, **Open** goes under the words.
///
/// Keys: `catalog-in-library` on the words, `catalog-read` on the button.
final class CatalogInLibraryControl extends StatelessWidget {
  /// The control; **Open** calls [onRead], and is disabled while it is null.
  const new({required this.onRead, super.key});

  /// Opens the book.
  final VoidCallback? onRead;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 0, 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 18,
                  color: scheme.primary,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    AppStrings.shelfInLibrary,
                    key: const Key('catalog-in-library'),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            key: const Key('catalog-read'),
            onPressed: onRead,
            child: Text(AppStrings.actionOpen),
          ),
        ],
      ),
    );
  }
}
