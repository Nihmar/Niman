import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/shelf/shelf_timer.dart';
import 'package:niman/src/ui/shelf/book/local_book_review_note.dart';
import 'package:niman/src/ui/shelf/book/local_book_review_saver.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/unsaved_notes.dart';

/// A library book's review (#1524): a field the reader edits in place.
///
/// It writes when the field loses focus, when the app is hidden or paused,
/// when the page goes away, and a little after the reader stops typing —
/// never when the text is what the note already has. What the note says
/// ([saved]) shows when it changes under the reader, unless they are in the
/// middle of an edit of their own. A write that fails keeps the text, says so
/// and is tried again at the next occasion.
final class LocalBookReview extends StatefulWidget {
  /// The review of a book whose note says [saved], written by [onSave].
  /// [timer] waits for [delay] after the last key; [enabled] is false while
  /// the book is being read.
  const new({
    required this.saved,
    required this.onSave,
    this.enabled = true,
    this.timer = Timer.new,
    this.delay = defaultDelay,
    this.unsaved,
    this.bookPath,
    super.key,
  });

  /// How long after the last key the review is written.
  static const Duration defaultDelay = Duration(seconds: 2);

  /// What the note says of the review now.
  final String saved;

  /// Writes the review; throws when it cannot.
  final Future<void> Function(String review) onSave;

  /// Whether the field takes text.
  final bool enabled;

  /// Waits [delay] for the write.
  final ShelfTimer timer;

  /// How long to wait after a key.
  final Duration delay;

  /// What owes the disk text that is not written; null leaves it to the
  /// review.
  final UnsavedTracker? unsaved;

  /// The book's absolute path: what the review is registered under.
  final String? bookPath;

  @override
  State<LocalBookReview> createState() => _LocalBookReviewState();
}

final class _LocalBookReviewState extends State<LocalBookReview>
    with WidgetsBindingObserver {
  late final TextEditingController _text;
  late final LocalBookReviewSaver _saver;
  final FocusNode _focus = FocusNode();
  Timer? _timer;
  LocalBookReviewNote? _note;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    // A text the app was still owed when the page was left, given back as the
    // reader's own.
    final held = _tracked ? widget.unsaved!.takeOver(widget.bookPath!) : null;
    _text = TextEditingController(text: held ?? widget.saved);
    _saver = LocalBookReviewSaver(
      // The page's own write, still there when the page has gone.
      write: (review) => widget.onSave(review),
      synced: widget.saved,
      text: held,
      onChanged: _changed,
    );
    WidgetsBinding.instance.addObserver(this);
    _focus.addListener(_onFocus);
    _register();
    if (held != null && _saver.isDirty) {
      _timer = widget.timer(widget.delay, _save);
    }
  }

  bool get _tracked => widget.unsaved != null && widget.bookPath != null;

  void _register() {
    if (!_tracked) return;
    final note = LocalBookReviewNote(path: widget.bookPath!, saver: _saver);
    _note = note;
    widget.unsaved!
      ..register(note)
      ..noteChanged();
  }

  void _unregister(UnsavedTracker? tracker) {
    final note = _note;
    if (note == null) return;
    _note = null;
    tracker?.unregister(note);
  }

  @override
  void didUpdateWidget(LocalBookReview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.unsaved != widget.unsaved ||
        oldWidget.bookPath != widget.bookPath) {
      _unregister(oldWidget.unsaved);
      _register();
    }
    if (oldWidget.saved == widget.saved) return;
    if (_saver.receive(widget.saved)) {
      _text.value = TextEditingValue(
        text: widget.saved,
        selection: TextSelection.collapsed(offset: widget.saved.length),
      );
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _focus
      ..removeListener(_onFocus)
      ..dispose();
    _text.dispose();
    _leave();
    super.dispose();
  }

  // What is typed and not written is not lost with the page.
  void _leave() {
    final tracker = widget.unsaved;
    final path = widget.bookPath;
    _unregister(tracker);
    if (tracker == null || path == null) {
      unawaited(_saver.save());
      return;
    }
    if (!_saver.isUnsaved) return;
    unawaited(
      tracker
          .hold(path, () => _saver.text, _saver.flush)
          .then<void>((_) {}, onError: (Object _) {}),
    );
  }

  void _changed() {
    if (!_disposed) setState(() {});
    widget.unsaved?.noteChanged();
  }

  void _onFocus() {
    if (!_focus.hasFocus) _save();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      _save();
    }
  }

  void _save() {
    _timer?.cancel();
    unawaited(_saver.save());
  }

  void _typed(String text) {
    _saver.text = text;
    widget.unsaved?.noteChanged();
    _timer?.cancel();
    _timer = widget.timer(widget.delay, _save);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: AppStrings.shelfReview,
          child: TextField(
            key: const Key('local-book-review'),
            controller: _text,
            focusNode: _focus,
            enabled: widget.enabled,
            minLines: 3,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            textCapitalization: TextCapitalization.sentences,
            onChanged: _typed,
            decoration: InputDecoration(
              hintText: AppStrings.shelfReviewHint,
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        if (_saver.failed)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              AppStrings.shelfVerdictFailed,
              key: const Key('local-book-review-failed'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }
}
