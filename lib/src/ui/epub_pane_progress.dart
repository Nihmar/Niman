/// How far a book open in a pane has been read (#1275): its measure, counted
/// once, where the reader is in it, and the line that says so.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/epub/epub_progress.dart';
import 'package:niman/src/markdown/render/scroll_anchor.dart';
import 'package:niman/src/ui/epub_bookmarks.dart';
import 'package:niman/src/ui/epub_controls.dart';
import 'package:niman/src/ui/epub_progress_line.dart';

/// The progress of the book one pane shows.
final class EpubPaneProgress {
  /// Progress shown under [controls], with the marks of [bookmarks] on it;
  /// [seek] goes to the place picked on it.
  new({required this.controls, required this.bookmarks, required this.seek});

  /// The pane's controls: a tap on the line, and its scrubbing, are theirs.
  final EpubControls controls;

  /// The book's bookmarks.
  final EpubBookmarks bookmarks;

  /// Goes to a place in the book.
  final ValueChanged<ScrollAnchor> seek;

  EpubDocument? _document;
  EpubProgress? _measure;
  ValueNotifier<EpubProgressHere>? _here;

  /// The book's measure; null before it is read.
  EpubProgress? get measure => _measure;

  /// Where the reader is; null before the book is read.
  EpubProgressHere? get here => _here?.value;

  /// Counts [document], which is the book now.
  EpubProgress open(EpubDocument document) {
    drop();
    final measure = document.progress();
    _document = document;
    _measure = measure;
    _here = ValueNotifier(epubProgressHere(document, measure, null));
    return measure;
  }

  /// The book is closed.
  void drop() {
    _here?.dispose();
    _here = null;
    _measure = null;
    _document = null;
  }

  /// Moves the line to where the view is: the line at its [top], or the book's
  /// end once the view can go no further.
  void follow(ScrollAnchor? top, {required bool atEnd}) {
    final document = _document;
    final measure = _measure;
    final here = _here;
    if (document == null || measure == null || here == null) return;
    here.value = epubProgressHere(document, measure, top, atEnd: atEnd);
  }

  /// The book's progress line, once the book is read and has text. A tap shows
  /// its next view on every book at once, and has it kept by [keep].
  EpubProgressBuilder? line({required ValueChanged<EpubProgressView>? keep}) {
    final measure = _measure;
    final here = _here;
    if (measure == null || here == null || measure.isEmpty) return null;
    return ({required shape, heading}) => EpubProgressLine(
      progress: measure,
      here: here,
      view: EpubLooks.look.progress,
      onView: keep == null
          ? null
          : (view) {
              showEpubProgressView(view);
              keep(view);
            },
      onControls: controls.tap,
      onSeek: seek,
      onScrub: (active) => controls.scrub(active: active),
      bookmarks: bookmarks,
      shape: shape,
      heading: heading,
    );
  }
}
