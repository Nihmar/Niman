import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// Says why a block does not open in its builder (#1415), and offers to edit
/// it as text instead. True when **Edit as text** was chosen.
///
/// [message] is the reason in plain words; [detail], when there is one, is
/// the line itself or the drawing parser's own words, shown under it.
Future<bool> showDiagramRefusal(
  BuildContext context, {
  required String message,
  String? detail,
}) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      key: const Key('diagram-refusal'),
      title: Text(AppStrings.diagramRefusedTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message),
            if (detail != null && detail.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                detail,
                style: Theme.of(dialog).textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  fontFamilyFallback: const ['DejaVu Sans Mono', 'Courier New'],
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('diagram-refusal-cancel'),
          onPressed: () => Navigator.pop(dialog, false),
          child: Text(AppStrings.actionCancel),
        ),
        FilledButton(
          key: const Key('diagram-edit-as-text'),
          onPressed: () => Navigator.pop(dialog, true),
          child: Text(AppStrings.diagramEditAsText),
        ),
      ],
    ),
  );
  return answer ?? false;
}

/// Says that the block changed in the note while its builder was open
/// (#1415), and asks what to do with what was made: true to add it below as
/// a new diagram, false to discard it.
Future<bool> showDiagramChanged(BuildContext context) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      key: const Key('diagram-changed'),
      title: Text(AppStrings.diagramChangedTitle),
      content: Text(AppStrings.diagramChangedBody),
      actions: [
        TextButton(
          key: const Key('diagram-changed-discard'),
          onPressed: () => Navigator.pop(dialog, false),
          child: Text(AppStrings.diagramBuilderDiscard),
        ),
        FilledButton(
          key: const Key('diagram-changed-add'),
          onPressed: () => Navigator.pop(dialog, true),
          child: Text(AppStrings.diagramChangedAddBelow),
        ),
      ],
    ),
  );
  return answer ?? false;
}
