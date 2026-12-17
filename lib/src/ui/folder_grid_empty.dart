import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The invitation an empty folder shows in the grid: the folder's name, and
/// how to fill it.
final class FolderGridEmpty extends StatelessWidget {
  /// The invitation of [folder], library-relative, `''` the root.
  const new({required this.folder, super.key});

  /// The folder shown.
  final String folder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = folder.isEmpty ? AppStrings.libraryCrumb : p.basename(folder);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              folder.isEmpty
                  ? AppStrings.treeEmpty
                  : AppStrings.folderEmpty(label),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              AppStrings.folderEmptyHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
