import 'package:flutter/material.dart';
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/attachments/attachment_filter.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/ui/attachments/attachments_actions.dart';
import 'package:niman/src/ui/attachments/attachments_controller.dart';
import 'package:niman/src/ui/attachments/attachments_selection_area.dart';
import 'package:niman/src/ui/attachments/attachments_selection_bar.dart';
import 'package:niman/src/ui/attachments/attachments_sliver.dart';
import 'package:niman/src/ui/attachments/attachments_unused.dart';
import 'package:niman/src/ui/strings.dart';

/// The files of the attachment manager under its bar and its chips (#1580):
/// as rows or tiles, the ones to check first apart (#1581), or why there is
/// none.
final class AttachmentsBody extends StatelessWidget {
  /// The files of [list], drawn as [view] says.
  const new({
    required this.list,
    required this.view,
    required this.actions,
    required this.scroll,
    super.key,
  });

  /// The files.
  final AttachmentsController list;

  /// Rows or tiles.
  final TreeView view;

  /// What the files answer to.
  final AttachmentsActions actions;

  /// Where the list is.
  final ScrollController scroll;

  bool get _unused => list.filter == AttachmentFilter.unused;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: AttachmentsSelectionArea(
          actions: actions,
          child: list.files.isEmpty ? _nothing(context) : _files(context),
        ),
      ),
      if (_unused)
        AttachmentsFoot(
          key: const Key('attachments-unused-foot'),
          text: AppStrings.attachmentsUnusedBooks,
        ),
    ],
  );

  Widget _files(BuildContext context) => Scrollbar(
    controller: scroll,
    child: CustomScrollView(
      key: const Key('attachments-list'),
      controller: scroll,
      slivers: [
        if (list.checkFrom > 0)
          _sliver(
            const ValueKey('files'),
            list.files.sublist(0, list.checkFrom),
          ),
        if (list.checkFrom < list.files.length) ...[
          SliverToBoxAdapter(child: _checkFirst(context)),
          _sliver(
            const ValueKey('check-first'),
            list.files.sublist(list.checkFrom),
          ),
        ],
        if (list.hasFailed) SliverToBoxAdapter(child: _failure()),
        // The last file is not under the selection's bar.
        SliverToBoxAdapter(
          child: SizedBox(
            height: AttachmentsSelectionBar.heightFor(context) + 8,
          ),
        ),
      ],
    ),
  );

  Widget _sliver(Key key, List<Attachment> files) => AttachmentsSliver(
    key: key,
    files: files,
    view: view,
    actions: actions,
    onNearEnd: list.hasMore ? list.loadMore : null,
  );

  Widget _checkFirst(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      key: const Key('attachments-check-first'),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Semantics(
        header: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.attachmentsCheckFirst,
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 2),
            Text(
              AppStrings.attachmentsCheckFirstHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _nothing(BuildContext context) {
    if (list.hasFailed) return Center(child: _failure());
    if (list.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          _why(),
          key: const Key('attachments-empty'),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  String _why() {
    if (list.isUntold) {
      return list.unused.telling == UnusedTelling.waiting
          ? AppStrings.attachmentsUnusedWait
          : AppStrings.attachmentsUnusedUnread;
    }
    if (list.text.trim().isNotEmpty) return AppStrings.trashNoMatches;
    return _unused
        ? AppStrings.attachmentsUnusedNone
        : AppStrings.attachmentsNone;
  }

  Widget _failure() => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(AppStrings.shellActionFailed, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        OutlinedButton(
          key: const Key('attachments-retry'),
          onPressed: list.retry,
          child: Text(AppStrings.actionRetry),
        ),
      ],
    ),
  );
}

/// What a list of the attachment manager says at its foot, whatever is
/// scrolled over it.
final class AttachmentsFoot extends StatelessWidget {
  /// The foot reading [text].
  const new({required this.text, super.key});

  /// What it says.
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
