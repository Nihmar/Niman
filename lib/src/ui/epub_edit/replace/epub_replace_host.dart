/// Opening the replace in the whole book (#1537) and what becomes of it: a
/// panel beside the book, or a page on a phone, and the editor on the first
/// change once the chosen hits are in the book's edits.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/epub/editing/epub_edit_session.dart';
import 'package:niman/src/ui/epub_edit/epub_edit_host.dart';
import 'package:niman/src/ui/epub_edit/replace/epub_replace_controller.dart';
import 'package:niman/src/ui/epub_edit/replace/epub_replace_view.dart';
import 'package:niman/src/ui/epub_edit/replace/epub_replace_words.dart';
import 'package:niman/src/ui/strings.dart';

/// How wide the panel is, and the pane that has room for a book beside it.
const double _panelWidth = 400;
const double _roomyPane = 560;

/// The replace of one book pane.
final class EpubReplaceHost extends ChangeNotifier {
  /// Replaces in the book [edit] edits.
  new(this.edit) {
    edit.addListener(_follow);
  }

  /// The editing of the book.
  final EpubEditHost edit;

  final FocusNode _findFocus = FocusNode(debugLabel: 'epub replace find');
  EpubReplaceController? _controller;
  Route<void>? _page;
  VoidCallback? _onClosed;
  bool _running = false;
  bool _disposed = false;

  /// The replace on show, so a test can ask; null while there is none.
  EpubReplaceController? get controller => _controller;

  /// Opens the replace on the words [query]; when it is open, takes the
  /// keyboard back to what to find. [onClosed] is given the keyboard when it
  /// is closed with nothing replaced.
  void open(BuildContext context, {String query = '', VoidCallback? onClosed}) {
    if (_controller != null) {
      _findFocus.requestFocus();
      return;
    }
    final document = edit.document;
    if (document == null || edit.command.run == null) return;
    final controller = _controller = EpubReplaceController(
      path: edit.path,
      document: document,
      session: () => edit.session,
      stamp: () => edit.stamp,
    )..find(query);
    _onClosed = onClosed;
    if (edit.phone()) {
      final page = _page = MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => Scaffold(body: SafeArea(child: _view(controller))),
      );
      unawaited(
        Navigator.of(context).push(page).whenComplete(() {
          if (identical(_page, page)) close();
        }),
      );
    }
    notifyListeners();
  }

  /// Puts the replace away; one under way is stopped, with nothing changed.
  void close() {
    final page = _page;
    if (page != null && page.isCurrent) {
      // Popped, it comes back here.
      page.navigator?.pop();
      return;
    }
    final closed = _onClosed;
    if (_drop()) closed?.call();
  }

  bool _drop() {
    final controller = _controller;
    if (controller == null) return false;
    final page = _page;
    _controller = null;
    _page = null;
    _onClosed = null;
    if (page != null && page.isActive) page.navigator?.removeRoute(page);
    if (!_disposed) notifyListeners();
    // The view that shows it goes with the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => controller.dispose());
    return true;
  }

  /// The book or its edits changed: the hits are found again, and those of
  /// another book go.
  void _follow() {
    final controller = _controller;
    final document = edit.document;
    if (controller == null) return;
    if (controller.path != edit.path) {
      _drop();
    } else if (document != null) {
      controller.textChanged(document);
    }
  }

  Future<void> _replace(EpubReplaceController controller) async {
    if (_running || !controller.canReplace) return;
    _running = true;
    notifyListeners();
    try {
      final (:session, :reason) = await edit.claim();
      if (session == null) {
        _say(controller, reason);
        return;
      }
      try {
        await _replaceIn(session, controller);
      } on ChapterOpenException {
        _say(controller, AppStrings.epubEditBookChanged);
      } finally {
        edit.release();
      }
    } finally {
      _running = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> _replaceIn(
    EpubEditSession session,
    EpubReplaceController controller,
  ) async {
    if (!identical(_controller, controller)) return;
    final outcome = await controller.replace(session);
    if (outcome.cancelled) return;
    final words = epubReplaceOutcomeWords(outcome);
    if (outcome.replaced == 0) {
      _say(controller, words);
      return;
    }
    final closed = _onClosed;
    _drop();
    if (edit.editing) closed?.call();
    await edit.showReplaced(outcome.places, words);
  }

  void _say(EpubReplaceController controller, String? words) {
    if (identical(_controller, controller)) controller.message = words;
  }

  Widget _view(EpubReplaceController controller) => EpubReplaceView(
    key: ObjectKey(controller),
    controller: controller,
    titleOf: edit.titleOf,
    findFocus: _findFocus,
    onReplace: () => unawaited(_replace(controller)),
    onClose: close,
  );

  /// [child], the book or its editor, with the panel over its end. The book
  /// takes no touch while the hits are being replaced.
  Widget wrap(Widget child) => ListenableBuilder(
    listenable: this,
    child: child,
    builder: (context, child) {
      final controller = _controller;
      return Stack(
        fit: StackFit.expand,
        children: [
          AbsorbPointer(absorbing: _running, child: child),
          if (controller != null && _page == null)
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, box) => Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: SizedBox(
                    width: box.maxWidth < _roomyPane
                        ? box.maxWidth
                        : _panelWidth,
                    height: box.maxHeight,
                    child: _panel(context, controller),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );

  Widget _panel(BuildContext context, EpubReplaceController controller) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      key: const Key('epub-replace-panel'),
      color: scheme.surface,
      shape: BorderDirectional(start: BorderSide(color: scheme.outlineVariant)),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: _view(controller),
      ),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    edit.removeListener(_follow);
    final page = _page;
    final controller = _controller;
    _controller = null;
    _page = null;
    // The pane is going: its page and what it shows go after this frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (page != null && page.isActive) page.navigator?.removeRoute(page);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller?.dispose();
        _findFocus.dispose();
      });
    });
    super.dispose();
  }
}
