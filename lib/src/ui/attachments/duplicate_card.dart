import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/attachments/duplicates/duplicate_group.dart';
import 'package:niman/src/ui/attachments/attachment_thumb.dart';
import 'package:niman/src/ui/attachments/attachment_words.dart';
import 'package:niman/src/ui/attachments/attachments_actions.dart';
import 'package:niman/src/ui/attachments/attachments_duplicates.dart';
import 'package:niman/src/ui/strings.dart';

/// A group of identical files in the attachment manager (#1582): what the
/// copies take, the one to keep, and the button that keeps it.
final class DuplicateCard extends StatelessWidget {
  /// The card of [group], one of [duplicates].
  const new({
    required this.group,
    required this.duplicates,
    required this.actions,
    super.key,
  });

  /// The identical files.
  final DuplicateGroup group;

  /// The groups, and the file of each to keep.
  final AttachmentsDuplicates duplicates;

  /// What the button does.
  final AttachmentsActions actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final quiet = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final first = group.files.first;
    final size = attachmentSize(group.size);
    return Material(
      key: Key('duplicate-${first.path}'),
      color: scheme.surfaceContainer,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: SizedBox(
                      width: 52,
                      height: 44,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: ColoredBox(
                          color: scheme.surfaceContainerHigh,
                          child: AttachmentThumb(
                            file: first,
                            thumbnails: duplicates.library.thumbnails,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          first.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall,
                        ),
                        Text(
                          AppStrings.attachmentIdentical(
                            group.files.length,
                            size,
                          ),
                          style: quiet,
                        ),
                        Text(
                          AppStrings.attachmentFrees(
                            attachmentSize(group.gain),
                          ),
                          style: quiet,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  _keepOne(first.path),
                ],
              ),
            ),
            const SizedBox(height: 6),
            RadioGroup<String>(
              groupValue: duplicates.keptOf(group),
              onChanged: (path) {
                if (path != null) duplicates.keep(group, path);
              },
              child: Column(
                children: [
                  for (final file in group.files)
                    RadioListTile<String>(
                      key: Key('duplicate-file-${file.path}'),
                      value: file.path,
                      dense: true,
                      title: Text(file.path, style: theme.textTheme.bodyMedium),
                      subtitle: Text(
                        attachmentUse(actions.selection.list, file),
                        style: quiet,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _keepOne(String path) => ListenableBuilder(
    listenable: Listenable.merge([actions.busy, actions.merging]),
    builder: (context, _) {
      final merging = actions.merging.value;
      return OutlinedButton(
        key: Key('duplicate-keep-$path'),
        onPressed: actions.busy.value
            ? null
            : () => unawaited(actions.keepOne(group, duplicates)),
        child: merging != null && merging.group == group
            ? SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  value: merging.of == 0 ? null : merging.done / merging.of,
                ),
              )
            : Text(AppStrings.attachmentKeepOne),
      );
    },
  );
}
