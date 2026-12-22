import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/ui/shelf/details/details_form.dart';
import 'package:niman/src/ui/shelf/details/details_suggestions.dart';
import 'package:niman/src/ui/shelf/details/edit_details_controller.dart';
import 'package:niman/src/ui/strings.dart';

/// Shows the form of a book's details, which [load] reads and [apply] writes;
/// answers what writing them came to, or null when the form was left.
///
/// A [page] of its own where the window is narrow, for a form this long with
/// a keyboard under it; a dialog elsewhere. [trash] says whether the book as
/// it is will be in the trash.
Future<EpubRewritten?> showEditDetails(
  BuildContext context, {
  required EpubDetailsLoader load,
  required Future<EpubRewriteResult> Function(EpubDetailsChange change) apply,
  required DetailsSuggestions suggestions,
  required bool trash,
  required bool page,
}) {
  Widget view(BuildContext context) => EditDetailsView(
    load: load,
    apply: apply,
    suggestions: suggestions,
    trash: trash,
    page: page,
  );
  if (!page) return showDialog<EpubRewritten>(context: context, builder: view);
  return Navigator.of(context, rootNavigator: true).push<EpubRewritten>(
    MaterialPageRoute(builder: view, fullscreenDialog: true),
  );
}

/// The form, on a page or in a dialog.
final class EditDetailsView extends StatefulWidget {
  /// The form of the book [load] reads.
  const new({
    required this.load,
    required this.apply,
    required this.suggestions,
    required this.trash,
    required this.page,
    super.key,
  });

  /// Reads the book.
  final EpubDetailsLoader load;

  /// Writes what changed into it.
  final Future<EpubRewriteResult> Function(EpubDetailsChange change) apply;

  /// What the library has.
  final DetailsSuggestions suggestions;

  /// Whether the book as it is goes to the trash.
  final bool trash;

  /// Whether it is a page.
  final bool page;

  @override
  State<EditDetailsView> createState() => _EditDetailsViewState();
}

final class _EditDetailsViewState extends State<EditDetailsView> {
  late final EditDetailsController _controller = EditDetailsController(
    load: widget.load,
    apply: widget.apply,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    // The keyboard goes: what is said at the end is under it.
    FocusManager.instance.primaryFocus?.unfocus();
    final done = await _controller.save();
    if (done != null && mounted) Navigator.pop(context, done);
  }

  Future<void> _askDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(AppStrings.epubEditDiscardTitle),
        content: Text(AppStrings.epubEditDiscardBody),
        actions: [
          TextButton(
            key: const Key('details-keep'),
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(AppStrings.diagramBuilderKeepEditing),
          ),
          TextButton(
            key: const Key('details-discard'),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(AppStrings.epubEditDiscard),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) => PopScope<EpubRewritten>(
      canPop: !_controller.isChanged && !_controller.isSaving,
      onPopInvokedWithResult: (didPop, _) {
        // A book being written is waited for: its answer is said here.
        if (!didPop && !_controller.isSaving) unawaited(_askDiscard());
      },
      child: widget.page ? _page(context) : _dialog(context),
    ),
  );

  Widget _dialog(BuildContext context) => AlertDialog(
    key: const Key('edit-details-dialog'),
    title: Text(AppStrings.epubDetailsTitle),
    content: SizedBox(
      width: 560,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(child: _body(context)),
          if (_controller.draft != null) ...[
            const SizedBox(height: 12),
            if (_controller.error case final error?) _Error(error) else _note(),
          ],
        ],
      ),
    ),
    actions: [
      TextButton(
        key: const Key('details-cancel'),
        onPressed: _controller.isSaving
            ? null
            : () => Navigator.maybePop(context),
        child: Text(AppStrings.actionCancel),
      ),
      FilledButton(
        key: const Key('details-save'),
        onPressed: _controller.canSave ? () => unawaited(_save()) : null,
        child: _saveLabel(),
      ),
    ],
  );

  Widget _page(BuildContext context) => Scaffold(
    key: const Key('edit-details-page'),
    appBar: AppBar(
      leading: CloseButton(
        key: const Key('details-cancel'),
        onPressed: _controller.isSaving
            ? null
            : () => Navigator.maybePop(context),
      ),
      title: Text(AppStrings.epubDetailsTitle),
      actions: [
        TextButton(
          key: const Key('details-save'),
          onPressed: _controller.canSave ? () => unawaited(_save()) : null,
          child: _saveLabel(),
        ),
        const SizedBox(width: 8),
      ],
    ),
    body: SafeArea(
      top: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Said beside the button that was pressed, wherever the form is
          // scrolled to.
          if (_controller.error case final error?
              when _controller.draft != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: _Error(error),
            ),
          Expanded(child: _body(context)),
        ],
      ),
    ),
  );

  Text _saveLabel() => Text(
    _controller.isSaving ? AppStrings.epubSaving : AppStrings.actionSave,
  );

  Widget _body(BuildContext context) {
    final inset = widget.page ? 16.0 : 0.0;
    final draft = _controller.draft;
    if (draft == null) {
      return Padding(
        padding: EdgeInsets.all(inset),
        child: switch (_controller.error) {
          final error? => _Error(error),
          null => const Center(
            heightFactor: 3,
            child: CircularProgressIndicator(),
          ),
        },
      );
    }
    return AbsorbPointer(
      absorbing: _controller.isSaving,
      child: ExcludeFocus(
        excluding: _controller.isSaving,
        child: SingleChildScrollView(
          // A label stands on the border of its field, over its top.
          padding: EdgeInsets.fromLTRB(inset, inset + 8, inset, inset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DetailsForm(
                draft: draft,
                suggestions: widget.suggestions,
                autofocus: !widget.page,
              ),
              if (widget.page) ...[const SizedBox(height: 16), _note()],
            ],
          ),
        ),
      ),
    );
  }

  Widget _note() => Text(
    widget.trash ? AppStrings.epubReviewTrash : AppStrings.epubReviewNoTrash,
    key: const Key('details-note'),
    style: Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
  );
}

/// What went wrong.
final class _Error extends StatelessWidget {
  const new(this.words);

  final String words;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: Text(
        words,
        key: const Key('details-error'),
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.error,
        ),
      ),
    );
  }
}
