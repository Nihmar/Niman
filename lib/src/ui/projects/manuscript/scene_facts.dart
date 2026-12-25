import 'package:flutter/material.dart';
import 'package:niman/src/ui/projects/manuscript/manuscript_scenes.dart';
import 'package:niman/src/ui/strings.dart';

/// A scene as a card and a phone's row show it (#1592): its number and its
/// name, and under them what its note says of itself and its words.
final class SceneFacts extends StatelessWidget {
  /// Shows [entry] with the fields [scenes] lists.
  const new({required this.entry, required this.scenes, super.key});

  /// The scene.
  final SceneEntry entry;

  /// The manuscript's scenes.
  final ManuscriptScenes scenes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gone = entry.line != null && entry.note == null;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final facts = [
      for (final field in scenes.fields)
        if (entry.value(field) case final value when value.isNotEmpty) value,
      if (entry.words case final words?) AppStrings.wordCount(words),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        if (entry.line case final line?)
          SizedBox(width: 26, child: Text('${line.number}', style: muted)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                entry.name,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: gone ? theme.colorScheme.outline : null,
                ),
              ),
              if (facts.isNotEmpty) Text(facts.join(' · '), style: muted),
            ],
          ),
        ),
      ],
    );
  }
}
