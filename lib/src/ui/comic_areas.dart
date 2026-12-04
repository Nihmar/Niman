/// What is drawn on a comic's pages besides the pages (#1420): the area the
/// reader is drawing or adjusting, the area a link points at, and the marks
/// of the notes that annotated the comic.
///
/// An area is a rectangle of fractions of its page, so that it stays where it
/// is on the page whatever the page is drawn at.
library;

import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show LayerLink;
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/comic/comic_area.dart';
import 'package:niman/src/reading/book_location.dart';

/// How long the area a link pointed at stays outlined.
const Duration comicFlashDuration = Duration(seconds: 4);

/// The area being drawn, the one a link pointed at, and the marks.
final class ComicAreas extends ChangeNotifier {
  Offset? _anchor;
  int? _page;
  Rect? _area;
  bool _drawing = false;
  int? _flashPage;
  Rect? _flashArea;
  Timer? _flashing;
  List<AnnotationMark> _marks = const [];
  bool _disposed = false;

  /// Ties the area's menu to the area, wherever the page it is on is drawn.
  final LayerLink link = LayerLink();

  /// The page (from 0) the area is on; null when there is none.
  int? get page => _page;

  /// The area, as fractions of its page; null when there is none.
  Rect? get area => _area;

  /// Whether the reader is still drawing it, a finger or a button down.
  bool get drawing => _drawing;

  /// Whether an area is there, drawn or being drawn.
  bool get selected => _page != null && _area != null;

  /// The page (from 0) the last followed link's area is on.
  int? get flashPage => _flashPage;

  /// The area the last followed link pointed at, fractions of its page.
  Rect? get flashArea => _flashArea;

  /// The marks of the comic's annotations, as last read.
  List<AnnotationMark> get marks => _marks;

  set marks(List<AnnotationMark> value) {
    if (listEquals(value, _marks)) return;
    _marks = value;
    notifyListeners();
  }

  /// The marks of page [page] (from 0).
  List<AnnotationMark> marksOf(int page) => [
    for (final mark in _marks)
      if (mark.place case final PdfLocation place when place.page == page + 1)
        mark,
  ];

  /// Starts an area on page [page] at [at], a fraction of it.
  void begin(int page, Offset at) {
    _anchor = clampToPage(at);
    _page = page;
    _area = Rect.fromPoints(_anchor!, _anchor!);
    _drawing = true;
    notifyListeners();
  }

  /// Takes hold of [corner] of the area, to move it: the corner across stays
  /// where it is.
  void hold(ComicCorner corner) {
    final area = _area;
    if (area == null) return;
    _anchor = corner.oppositeOf(area);
    _drawing = true;
    notifyListeners();
  }

  /// Draws the area out to [to], a fraction of its page.
  void extend(Offset to) {
    final from = _anchor;
    if (!_drawing || from == null) return;
    _area = areaBetween(from, to);
    notifyListeners();
  }

  /// Lets go of the area: it stays when it spans enough of the page, and is
  /// dropped when it does not.
  void release() {
    if (!_drawing) return;
    _drawing = false;
    final area = _area;
    if (area == null || !isUsableArea(area)) {
      _page = null;
      _area = null;
    }
    notifyListeners();
  }

  /// Drops the area; false when there was none.
  bool clear() {
    if (_page == null && _area == null) return false;
    _page = null;
    _area = null;
    _anchor = null;
    _drawing = false;
    notifyListeners();
    return true;
  }

  /// Outlines the area [place] names for a few seconds; nothing for a place
  /// with no area, which also takes the last outline away.
  void flash(PdfLocation place) {
    _flashing?.cancel();
    final area = place.area;
    if (area == null) {
      if (_flashArea == null) return;
      _flashPage = null;
      _flashArea = null;
    } else {
      _flashPage = place.page - 1;
      _flashArea = unitRectOf(area);
      _flashing = Timer(comicFlashDuration, () {
        if (_disposed) return;
        _flashPage = null;
        _flashArea = null;
        notifyListeners();
      });
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _flashing?.cancel();
    super.dispose();
  }
}
