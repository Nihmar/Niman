/// The bookmarks of a file read by its pages, a PDF or a comic (#1574): a
/// page, and in a PDF that has text the words the view begins at.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/ui/file_bookmarks.dart';
import 'package:niman/src/ui/place_link_button.dart';
import 'package:niman/src/ui/reader_contents/reader_bookmarks.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// A bookmark of a file read by its pages, and the page it is on, from 1.
typedef PageBookmark = ({int page, AnnotationMark mark});

/// The place being read: its page, from 1, and the words there, where the page
/// has text.
typedef PagePlace = ({int page, ({int start, int end, String quote})? words});

/// What the bookmarks of a file read by its pages ask of the pane that shows
/// it.
abstract interface class BookmarkedPages {
  /// The file's absolute path; null for a comic that is no file.
  String? get path;

  /// The file's library-relative path; null outside a library.
  String? get key;

  /// Whether the library keeps marks of its files.
  bool get annotates;

  /// How the library writes links.
  LinkType get linkType;

  /// How many pages there are; 0 while the file is opened.
  int get pageCount;

  /// The title of the contents [page] is under; null with none.
  String? titleOf(int page);

  /// Whether [bookmark] is on screen.
  bool sees(PageBookmark bookmark);

  /// The place being read; null while the file is opened.
  Future<PagePlace?> read();

  /// Goes to [bookmark].
  void goTo(PageBookmark bookmark);
}

/// The bookmarks among [marks] of a file of [pageCount] pages, in its order:
/// by page, then by the words they are on. One on a page the file no longer
/// has is left out.
List<PageBookmark> pageBookmarks(List<AnnotationMark> marks, int pageCount) {
  final found = [
    for (final mark in marks)
      if (mark.isBookmark)
        if (mark.place case PdfLocation(:final page) when page <= pageCount)
          (page: page, mark: mark),
  ];
  int start(int index) => switch (found[index].mark.place) {
    PdfLocation(:final chars?) => chars.start,
    _ => 0,
  };
  // Two on one place keep the order of their notes, which a sort does not.
  final order = [for (var i = 0; i < found.length; i++) i]
    ..sort((a, b) {
      final byPage = found[a].page.compareTo(found[b].page);
      if (byPage != 0) return byPage;
      final byWords = start(a).compareTo(start(b));
      return byWords == 0 ? a.compareTo(b) : byWords;
    });
  return [for (final i in order) found[i]];
}

/// The bookmarks of the PDF or the comic one pane reads.
final class PageBookmarks extends FileBookmarks {
  /// The bookmarks of the file [pages] shows.
  new({required this.pages, required super.marks, required super.context});

  /// The pane's side of it.
  final BookmarkedPages pages;

  List<AnnotationMark>? _marks;
  int _count = 0;
  int _titled = 0;
  int _wasTitled = 0;
  List<PageBookmark> _found = const [];

  /// The page (from 1) of each of the [rows], for the ticks of the progress
  /// track.
  List<int> get rowPages => [for (final bookmark in _found) bookmark.page];

  @override
  bool get offered => pages.annotates || outside;

  @override
  bool get outside => pages.key == null;

  @override
  bool get ready => marks() != null && pages.pageCount > 0;

  @override
  LinkType get linkType => pages.linkType;

  @override
  String get path => pages.path ?? '';

  /// The file's contents were read: what names a page may be another.
  void retitled() {
    _titled++;
    follow();
  }

  @override
  void read() {
    final marks = this.marks()?.marks ?? const <AnnotationMark>[];
    final count = pages.pageCount;
    final changed =
        !identical(marks, _marks) || count != _count || _titled != _wasTitled;
    if (changed) {
      _marks = marks;
      _count = count;
      _wasTitled = _titled;
      final found = pageBookmarks(marks, count);
      if (!listEquals(found, _found)) _found = found;
    }
    show(
      _found.indexWhere(pages.sees),
      rows: changed ? [for (final bookmark in _found) _row(bookmark)] : null,
    );
  }

  ReaderBookmark _row(PageBookmark bookmark) {
    final PageBookmark(:page, :mark) = bookmark;
    final share = math.min(page * 100 ~/ math.max(_count, 1), 100);
    return ReaderBookmark(
      name: _nameOf(bookmark),
      words: mark.quote,
      at: '${AppStrings.comicPageLabel(page)}, $share%',
    );
  }

  /// A bookmark's name: its own, or the one it would be given.
  String _nameOf(PageBookmark bookmark) =>
      switch (bookmark.mark.label?.trim()) {
        final label? when label.isNotEmpty => label,
        _ => _nameAt(bookmark.page, worded: bookmark.mark.quote.isNotEmpty),
      };

  /// What a place is called until the reader says otherwise: its chapter,
  /// where the page has text and the file has contents, or its page.
  String _nameAt(int page, {required bool worded}) =>
      (worded ? pages.titleOf(page) : null) ?? AppStrings.comicPageLabel(page);

  @override
  Future<Annotation?> place() async {
    final key = pages.key;
    final at = await pages.read();
    if (key == null || at == null) return null;
    final words = at.words;
    return Annotation(
      path: key,
      place: PdfLocation(
        page: at.page,
        chars: words == null ? null : (start: words.start, end: words.end),
      ),
      label: _nameAt(at.page, worded: words != null),
      quote: words?.quote ?? '',
      bookmark: true,
    );
  }

  @override
  void open(int index) => pages.goTo(_found[index]);

  @override
  AnnotationMark markAt(int index) => _found[index].mark;

  @override
  String nameAt(int index) => _nameOf(_found[index]);

  @override
  PlaceToLink? linkAt(int index) {
    final key = pages.key;
    if (key == null) return null;
    final bookmark = _found[index];
    return (
      path: key,
      place: PdfLocation(page: bookmark.page),
      label: '${p.url.basenameWithoutExtension(key)}, ${_nameOf(bookmark)}',
    );
  }
}
