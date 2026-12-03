import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_writer.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/strings.dart';

/// The Mermaid text the builder is writing, under the preview, read-only
/// (#1415): what lands in the note, for a person who wants to see it.
final class BuilderTextView extends StatelessWidget {
  /// The text of [controller]'s draft.
  const new({required this.controller, super.key});

  /// What is being built.
  final DiagramBuilderController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                AppStrings.diagramBuilderMermaidText,
                style: text.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: SingleChildScrollView(
                child: ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) => SelectableText(
                    writeDraft(controller.draft),
                    key: const Key('builder-mermaid-text'),
                    style: text.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                      fontFamilyFallback: const [
                        'DejaVu Sans Mono',
                        'Courier New',
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
