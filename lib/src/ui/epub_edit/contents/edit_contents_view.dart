import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/ui/epub_edit/contents/contents_desk.dart';
import 'package:niman/src/ui/epub_edit/contents/contents_edit_list.dart';
import 'package:niman/src/ui/epub_edit/contents/contents_headings_view.dart';
import 'package:niman/src/ui/epub_edit/contents/edit_contents_controller.dart';
import 'package:niman/src/ui/strings.dart';

/// Shows the contents of the book [desk] has, to edit them; answers what
/// writing them came to, or null when it was left.
///
/// A [page] of its own where the window is narrow, a dialog elsewhere.
/// [trash] says whether the book as it is will be in the trash.
Future<EpubRewritten?> showEditContents(
  BuildContext context, {
  required ContentsDesk desk,
  required bool trash,
  required bool page,
}) {
  if (!page) {
    // As tall as the window lets it be when it opens, and no other after:
    // the rows would move under the pointer.
    final height = (MediaQuery.sizeOf(context).height - 260).clamp(200, 560);
    return showDialog<EpubRewritten>(
      context: context,
      builder: (context) =>
          EditContentsView(desk: desk, trash: trash, height: height.toDouble()),
    );
  }
  return Navigator.of(context, rootNavigator: true).push<EpubRewritten>(
    MaterialPageRoute(
      builder: (context) => EditContentsView(desk: desk, trash: trash),
      fullscreenDialog: true,
    ),
  );
}

/// The editor of a book's contents, on a page or in a dialog.
final class EditContentsView extends StatefulWidget {
  /// The editor of the book [desk] has.
  const new({required this.desk, required this.trash, this.height, super.key});

  /// The book.
  final ContentsDesk desk;

  /// Whether the book as it is goes to the trash.
  final bool trash;

  /// The height of what the dialog holds; null for a page.
  final double? height;

  @override
  State<EditContentsView> createState() => _EditContentsViewState();
}

final class _EditContentsViewState extends State<EditContentsView> {
  late final EditContentsController _controller = EditContentsController(
    widget.desk,
  );
  final FocusNode _list = FocusNode(debugLabel: 'contents list');

  bool get _page => widget.height == null;

  @override
  void dispose() {
    _controller.dispose();
    _list.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final done = await _controller.save();
    if (done != null && mounted) Navigator.pop(context, done);
  }

  Future<void> _find() async {
    final found = await _controller.findHeadings();
    if (found == null || !mounted) return;
    if (found.isEmpty) {
      return _controller.say(AppStrings.epubContentsNoHeadings);
    }
    final picked = await showContentsHeadings(
      context,
      chapters: found,
      titleOf: widget.desk.titleOf,
      page: _page,
    );
    if (picked != null && mounted) _controller.addHeadings(picked);
  }

  Future<void> _askDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(AppStrings.epubEditDiscardTitle),
        content: Text(AppStrings.epubEditDiscardBody),
        actions: [
          TextButton(
            key: const Key('contents-keep'),
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(AppStrings.diagramBuilderKeepEditing),
          ),
          TextButton(
            key: const Key('contents-discard'),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(AppStrings.epubEditDiscard),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.pop(context);
  }

  /// Takes the last change back.
  late final Map<ShortcutActivator, VoidCallback> _keys = () {
    final apple = switch (defaultTargetPlatform) {
      TargetPlatform.macOS || TargetPlatform.iOS => true,
      _ => false,
    };
    return {
      SingleActivator(
        LogicalKeyboardKey.keyZ,
        control: !apple,
        meta: apple,
      ): () =>
          _controller.draft?.undo(),
    };
  }();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) => PopScope<EpubRewritten>(
      canPop: !_controller.isChanged && !_controller.isSaving,
      onPopInvokedWithResult: (didPop, _) {
        // A book being written is waited for: its answer is said here.
        if (!didPop && !_controller.isSaving) unawaited(_askDiscard());
      },
      child: CallbackShortcuts(
        // A title being typed has its own.
        bindings: _controller.isSaving || _controller.draft?.renaming != null
            ? const {}
            : _keys,
        child: _page ? _asPage(context) : _asDialog(context),
      ),
    ),
  );

  Widget _asDialog(BuildContext context) => AlertDialog(
    key: const Key('edit-contents-dialog'),
    title: Text(AppStrings.epubContentsEdit),
    contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    content: SizedBox(width: 600, height: widget.height, child: _body(context)),
    actions: [
      TextButton(
        key: const Key('contents-cancel'),
        onPressed: _controller.isSaving
            ? null
            : () => Navigator.maybePop(context),
        child: Text(AppStrings.actionCancel),
      ),
      FilledButton(
        key: const Key('contents-save'),
        onPressed: _controller.canSave ? () => unawaited(_save()) : null,
        child: Text(
          _controller.isSaving
              ? AppStrings.epubSaving
              : AppStrings.epubReviewSave,
        ),
      ),
    ],
  );

  Widget _asPage(BuildContext context) => Scaffold(
    key: const Key('edit-contents-page'),
    appBar: AppBar(
      leading: CloseButton(
        key: const Key('contents-cancel'),
        onPressed: _controller.isSaving
            ? null
            : () => Navigator.maybePop(context),
      ),
      title: Text(AppStrings.epubContentsEdit),
      actions: [
        TextButton(
          key: const Key('contents-save'),
          onPressed: _controller.canSave ? () => unawaited(_save()) : null,
          child: Text(
            _controller.isSaving
                ? AppStrings.epubSaving
                : AppStrings.actionSave,
          ),
        ),
        const SizedBox(width: 8),
      ],
    ),
    body: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        child: _body(context),
      ),
    ),
  );

  Widget _body(BuildContext context) {
    final draft = _controller.draft;
    if (draft == null) {
      return switch (_controller.error) {
        final error? => Align(
          alignment: AlignmentDirectional.topStart,
          child: Padding(
            padding: EdgeInsets.all(_page ? 8 : 0),
            child: _said(context, error, wrong: true),
          ),
        ),
        null => const Center(child: CircularProgressIndicator()),
      };
    }
    return AbsorbPointer(
      absorbing: _controller.isSaving,
      child: ExcludeFocus(
        excluding: _controller.isSaving,
        child: LayoutBuilder(
          builder: (context, box) {
            // Under the list where there is room for both, else at its end.
            final scale = MediaQuery.textScalerOf(context).scale(100) / 100;
            final under = box.maxHeight >= 360 * math.max(1, scale);
            final notes = _notes(context);
            final message = _message;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Material(
                    type: MaterialType.transparency,
                    child: ContentsEditList(
                      draft: draft,
                      focusNode: _list,
                      foot: under ? null : notes,
                    ),
                  ),
                ),
                // Never more than the list, however large the text: it
                // scrolls.
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: box.maxHeight / 2),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (message != null)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                            child: message,
                          ),
                        _tools(),
                        if (under) notes,
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// What was found wrong, or is to be known, last.
  Widget? get _message {
    if (_controller.error case final error?) {
      return _said(context, error, wrong: true);
    }
    final notice = _controller.draft!.entries.isEmpty && _controller.isChanged
        ? AppStrings.epubContentsEmpty
        : _controller.notice;
    return notice == null ? null : _said(context, notice, wrong: false);
  }

  Widget _said(BuildContext context, String words, {required bool wrong}) {
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: Text(
        words,
        key: Key(wrong ? 'contents-error' : 'contents-notice'),
        style: theme.textTheme.bodyMedium?.copyWith(
          color: wrong ? theme.colorScheme.error : null,
        ),
      ),
    );
  }

  Widget _tools() {
    final free = !_controller.isFinding;
    return Wrap(
      children: [
        TextButton.icon(
          key: const Key('contents-add-here'),
          icon: const Icon(Icons.add),
          label: Text(AppStrings.epubContentsAddHere),
          onPressed: free ? () => unawaited(_controller.addHere()) : null,
        ),
        TextButton.icon(
          key: const Key('contents-find'),
          icon: const Icon(Icons.search),
          label: Text('${AppStrings.epubContentsFind}…'),
          onPressed: free ? () => unawaited(_find()) : null,
        ),
        TextButton.icon(
          key: const Key('contents-undo'),
          icon: const Icon(Icons.undo),
          label: Text(AppStrings.actionUndo),
          onPressed: _controller.draft!.canUndo
              ? _controller.draft!.undo
              : null,
        ),
      ],
    );
  }

  Widget _notes(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
    child: Text(
      [
        if (_controller.draft!.book.differs) AppStrings.epubContentsDiffers,
        AppStrings.epubContentsNote,
        if (widget.trash)
          AppStrings.epubReviewTrash
        else
          AppStrings.epubReviewNoTrash,
      ].join('\n'),
      key: const Key('contents-note'),
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );
}
