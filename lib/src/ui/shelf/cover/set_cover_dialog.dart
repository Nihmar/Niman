import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/epub/cover/epub_cover_picture.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/capture/capture_flow.dart' show webAddressIn;
import 'package:niman/src/ui/shelf/cover/set_cover_controller.dart';
import 'package:niman/src/ui/shelf/cover/set_cover_preview.dart';
import 'package:niman/src/ui/shelf/cover/set_cover_seams.dart';
import 'package:niman/src/ui/strings.dart';

/// Asks for the picture of [book]'s cover and gives it to [apply], which
/// writes it into the book; answers what that came to, or null when the
/// dialog was left.
///
/// A sheet from the bottom on a phone ([sheet]), a dialog elsewhere. [trash]
/// says whether the book as it is will be in the trash.
Future<EpubRewritten?> showSetCoverDialog(
  BuildContext context, {
  required ShelfBook book,
  required Future<EpubRewriteResult> Function(EpubCoverPicture picture) apply,
  required bool trash,
  required bool sheet,
  BookCoverSource? covers,
  SetCoverSeams seams = const SetCoverSeams(),
}) {
  Widget dialog(BuildContext context) => SetCoverDialog(
    book: book,
    apply: apply,
    trash: trash,
    sheet: sheet,
    covers: covers,
    seams: seams,
  );
  if (!sheet) {
    return showDialog<EpubRewritten>(context: context, builder: dialog);
  }
  return showModalBottomSheet<EpubRewritten>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: dialog,
  );
}

/// The dialog, or the sheet.
final class SetCoverDialog extends StatefulWidget {
  /// Asks for the cover of [book].
  const new({
    required this.book,
    required this.apply,
    required this.trash,
    required this.sheet,
    this.covers,
    this.seams = const SetCoverSeams(),
    super.key,
  });

  /// The book.
  final ShelfBook book;

  /// Writes the picture into the book.
  final Future<EpubRewriteResult> Function(EpubCoverPicture picture) apply;

  /// Whether the book as it is goes to the trash.
  final bool trash;

  /// Whether it is a sheet.
  final bool sheet;

  /// Where the book's own cover is asked for.
  final BookCoverSource? covers;

  /// The picker, the clipboard and the web.
  final SetCoverSeams seams;

  @override
  State<SetCoverDialog> createState() => _SetCoverDialogState();
}

final class _SetCoverDialogState extends State<SetCoverDialog> {
  late final SetCoverController _controller = SetCoverController(
    prepare: widget.seams.prepare,
    apply: widget.apply,
  );
  final TextEditingController _link = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    _link.dispose();
    super.dispose();
  }

  void _fetch() {
    if (_controller.isBusy) return;
    final url = webAddressIn(_link.text);
    if (url == null) {
      _controller.fail(AppStrings.captureInvalidUrl);
      return;
    }
    unawaited(_controller.take(() => widget.seams.fetch(url)));
  }

  Future<void> _set() async {
    final done = await _controller.set();
    if (done != null && mounted) Navigator.pop(context, done);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    // A book being written is waited for: its answer is said here.
    builder: (context, _) => PopScope(
      canPop: !_controller.isSetting,
      child: widget.sheet ? _sheet(context) : _dialog(),
    ),
  );

  Widget _dialog() => AlertDialog(
    key: const Key('set-cover-dialog'),
    title: Text(AppStrings.epubCoverTitle),
    scrollable: true,
    content: SizedBox(width: 440, child: _body()),
    actions: _actions(),
  );

  Widget _sheet(BuildContext context) => Padding(
    key: const Key('set-cover-sheet'),
    padding: EdgeInsets.fromLTRB(
      24,
      0,
      24,
      16 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.epubCoverTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          _body(),
          const SizedBox(height: 16),
          OverflowBar(
            alignment: MainAxisAlignment.end,
            spacing: 8,
            overflowAlignment: OverflowBarAlignment.end,
            children: _actions(),
          ),
        ],
      ),
    ),
  );

  Widget _body() {
    final theme = Theme.of(context);
    final busy = _controller.isBusy;
    final error = _controller.error;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SetCoverPreview(
          book: widget.book,
          picture: _controller.picture,
          busy: _controller.isTaking,
          covers: widget.covers,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final source in widget.seams.sources)
              OutlinedButton.icon(
                key: source.key,
                onPressed: busy
                    ? null
                    : () => unawaited(
                        _controller.take(() => source.pick(context)),
                      ),
                icon: Icon(source.icon),
                label: Text(source.label),
              ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('set-cover-link'),
          controller: _link,
          enabled: !_controller.isSetting,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.go,
          autocorrect: false,
          onSubmitted: (_) => _fetch(),
          decoration: InputDecoration(
            labelText: AppStrings.epubCoverLink,
            hintText: 'https://example.org/cover.jpg',
            suffixIcon: IconButton(
              key: const Key('set-cover-fetch'),
              tooltip: AppStrings.actionDownload,
              onPressed: busy ? null : _fetch,
              icon: const Icon(Icons.download_outlined),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (error == null)
          Text(
            widget.trash
                ? AppStrings.epubReviewTrash
                : AppStrings.epubReviewNoTrash,
            key: const Key('set-cover-note'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
        else
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              key: const Key('set-cover-error'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _actions() => [
    TextButton(
      key: const Key('set-cover-cancel'),
      onPressed: _controller.isSetting ? null : () => Navigator.pop(context),
      child: Text(AppStrings.actionCancel),
    ),
    FilledButton(
      key: const Key('set-cover-set'),
      onPressed: _controller.picture == null || _controller.isBusy
          ? null
          : () => unawaited(_set()),
      child: Text(
        _controller.isSetting
            ? AppStrings.epubSaving
            : AppStrings.epubCoverTitle,
      ),
    ),
  ];
}
