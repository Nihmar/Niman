import 'package:flutter/material.dart';
import 'package:niman/src/frontmatter/yaml_scalar.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/ui/strings.dart';

/// A field with something in it (#1601): how the note's sheet shows it, and the
/// line it is in the note.
final class FieldExample extends StatelessWidget {
  /// Shows [field]; [linked] is a note it could link to.
  const new({required this.field, required this.linked, super.key});

  /// The field.
  final ProjectField field;

  /// What a note it links to is called.
  final String linked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final day = DateTime.now().toIso8601String().substring(0, 10);
    final link = Text(
      linked,
      style: TextStyle(color: theme.colorScheme.primary),
    );
    final (Widget shown, String written) = switch (field.kind) {
      ProjectFieldKind.text => (const Text('…'), '…'),
      ProjectFieldKind.number => (const Text('12'), '12'),
      ProjectFieldKind.date => (Text(day), day),
      ProjectFieldKind.storyDate => (const Text('312-08-17'), '312-08-17'),
      ProjectFieldKind.boolean => (const Icon(Icons.check_box), 'true'),
      ProjectFieldKind.picture => (
        const Icon(Icons.image_outlined, size: 40),
        '"[[1.jpg]]"',
      ),
      ProjectFieldKind.file => (const Text('1.pdf'), '"[[1.pdf]]"'),
      ProjectFieldKind.choice => switch (field.choices.firstOrNull ?? '…') {
        final first => (Chip(label: Text(first)), yamlString(first)),
      },
      ProjectFieldKind.link => (link, '"[[$linked]]"'),
      ProjectFieldKind.links => (link, '\n  - "[[$linked]]"'),
    };
    return Card.outlined(
      key: const Key('field-example'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(AppStrings.fieldExample, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Text(field.label)),
                const SizedBox(width: 12),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: shown,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(AppStrings.fieldWritten, style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(
              written.startsWith('\n')
                  ? '${field.key}:$written'
                  : '${field.key}: $written',
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
