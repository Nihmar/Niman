import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/attachments/attachments_actions.dart';
import 'package:niman/src/ui/attachments/attachments_body.dart';
import 'package:niman/src/ui/attachments/attachments_duplicates.dart';
import 'package:niman/src/ui/attachments/duplicate_card.dart';
import 'package:niman/src/ui/strings.dart';

/// The *Duplicates* of the attachment manager (#1582): the button that looks
/// for them, how far the reading got with its *Stop*, and the groups found.
final class AttachmentsDuplicatesBody extends StatelessWidget {
  /// The groups of [duplicates].
  const new({
    required this.duplicates,
    required this.actions,
    required this.scroll,
    super.key,
  });

  /// The search and its groups.
  final AttachmentsDuplicates duplicates;

  /// What the groups answer to.
  final AttachmentsActions actions;

  /// Where the list is.
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: duplicates.isSearching
            ? _searching(context)
            : duplicates.groups.isEmpty
            ? _nothing(context)
            : _groups(context),
      ),
      AttachmentsFoot(text: AppStrings.attachmentsKeepOneHint),
    ],
  );

  Widget _find({bool again = false}) {
    void find() => unawaited(duplicates.find());
    final label = Text(AppStrings.attachmentsDuplicatesFind);
    const key = Key('duplicates-find');
    return again
        ? TextButton(key: key, onPressed: find, child: label)
        : FilledButton(key: key, onPressed: find, child: label);
  }

  Widget _middle(List<Widget> children) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    ),
  );

  Widget _searching(BuildContext context) {
    final (done, total) = duplicates.read;
    return _middle([
      SizedBox(
        width: 260,
        child: LinearProgressIndicator(value: total == 0 ? null : done / total),
      ),
      const SizedBox(height: 12),
      Text(
        AppStrings.attachmentsDuplicatesReading(done, total),
        key: const Key('duplicates-progress'),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 4),
      // Why the total is not every file of the library.
      Text(
        AppStrings.attachmentsDuplicatesHint,
        textAlign: TextAlign.center,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      const SizedBox(height: 12),
      OutlinedButton(
        key: const Key('duplicates-stop'),
        onPressed: duplicates.stop,
        child: Text(AppStrings.convertStop),
      ),
    ]);
  }

  Widget _nothing(BuildContext context) {
    final report = duplicates.report;
    final quiet = TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final why = duplicates.hasFailed
        ? AppStrings.shellActionFailed
        : report == null || (report.partial && report.groups.isEmpty)
        ? AppStrings.attachmentsDuplicatesHint
        : report.groups.isEmpty
        ? AppStrings.attachmentsDuplicatesNone
        : AppStrings.trashNoMatches;
    return _middle([
      Text(
        why,
        key: const Key('duplicates-empty'),
        textAlign: TextAlign.center,
        style: quiet,
      ),
      if (report != null && report.unread > 0) ...[
        const SizedBox(height: 4),
        Text(AppStrings.attachmentsUnread(report.unread), style: quiet),
      ],
      const SizedBox(height: 16),
      _find(),
    ]);
  }

  Widget _groups(BuildContext context) {
    final groups = duplicates.groups;
    final unread = duplicates.report?.unread ?? 0;
    return Scrollbar(
      controller: scroll,
      child: ListView.separated(
        key: const Key('duplicates-list'),
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        itemCount: groups.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) => i == 0
            ? Row(
                children: [
                  Expanded(
                    child: Text(
                      unread == 0 ? '' : AppStrings.attachmentsUnread(unread),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  _find(again: true),
                ],
              )
            : DuplicateCard(
                key: ValueKey(groups[i - 1].files.first.path),
                group: groups[i - 1],
                duplicates: duplicates,
                actions: actions,
              ),
      ),
    );
  }
}
