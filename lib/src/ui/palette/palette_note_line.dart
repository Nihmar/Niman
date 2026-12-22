import 'package:flutter/material.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/ui/file_icon.dart';
import 'package:path/path.dart' as p;

/// A note's name as the palette says it: its file name, the `.md` off.
String paletteNoteName(String path) {
  final name = p.posix.basename(path);
  return isMarkdownNote(name) ? name.substring(0, name.length - 3) : name;
}

/// One note in the palette: its name, and the folder it is in.
final class PaletteNoteLine extends StatelessWidget {
  /// The line of the note at library-relative [path].
  const new({required this.path, super.key});

  /// The note.
  final String path;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final folder = p.posix.dirname(path);
    return Row(
      children: [
        Icon(
          fileIconFor(path),
          size: 18,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            paletteNoteName(path),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium,
          ),
        ),
        if (folder != '.') ...[
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              folder,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
