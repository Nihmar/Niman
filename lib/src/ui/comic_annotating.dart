/// Annotating a comic from its pane (#1420): a page, or an area drawn on it,
/// with the picture of what was annotated; the marks of the comic's
/// annotations; a link to an area.
///
/// The pane only wires this in. It holds what changes as a comic is
/// annotated — the area drawn, the marks followed — and does what the row's
/// button and the area's menu ask: the picture is cropped from the page on an
/// isolate, and the annotation is handed to the shell's flow, which asks for
/// the comment and writes the picture and the note.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/annotations/annotation_picture.dart';
import 'package:niman/src/comic/comic_area.dart';
import 'package:niman/src/comic/comic_crop.dart';
import 'package:niman/src/comic/comic_source.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/ocr/ocr_page_source.dart' show decodeOcrBytes;
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/annotation_mark_chooser.dart';
import 'package:niman/src/ui/comic_areas.dart';
import 'package:niman/src/ui/comic_page_layer.dart';
import 'package:niman/src/ui/comic_pane.dart';
import 'package:niman/src/ui/comic_picture.dart' show ComicLayerBuilder;
import 'package:niman/src/ui/comic_progress_line.dart' show ComicHere;
import 'package:niman/src/ui/file_marks.dart';
import 'package:niman/src/ui/ocr/ocr_area_dialog.dart';
import 'package:niman/src/ui/place_link_button.dart';
import 'package:niman/src/ui/strings.dart';

/// The annotating of the comic that [owner], its pane, shows.
final class ComicAnnotating {
  /// Annotates what [owner] shows.
  new(this.owner);

  static const AppLogger _log = AppLogger(name: 'comic');

  /// The pane.
  final State<ComicPane> owner;

  /// The area being drawn or pointed at, and the marks.
  final ComicAreas areas = ComicAreas();

  /// The marks of the comic, while it is in a library that has them.
  FileMarks? get marks => _marks;
  FileMarks? _marks;

  /// Told of when the marks change.
  VoidCallback? onMarks;

  ComicPane get _pane => owner.widget;

  /// The comic's library-relative path; null outside a library.
  String? get _key {
    final path = _pane.path;
    return path == null ? null : _pane.positions?.keyOf(path);
  }

  /// Whether the comic can be annotated: it is in a library whose shell
  /// takes annotations.
  bool get enabled => _pane.onAnnotate != null && _key != null;

  /// Whether text recognition is offered on this comic (#1479).
  bool get recognizes => _pane.ocr != null;

  /// Follows the marks of the comic the pane shows now.
  void follow() {
    _marks?.dispose();
    _marks = null;
    areas.marks = const [];
    final source = _pane.marks;
    final key = _key;
    if (source == null || key == null) return;
    _marks = FileMarks(source, key)
      ..addListener(() {
        areas.marks = _marks?.marks ?? const [];
        onMarks?.call();
      });
  }

  /// What is drawn over each page of [session].
  ComicLayerBuilder layerFor(ComicSource session) =>
      (page, alignment) => ComicPageLayer(
        session: session,
        page: page,
        alignment: alignment,
        areas: areas,
        onMarks: _openMarks,
        draws: enabled,
      );

  /// Opens what [marks] stand for: their note, or a choice between them.
  void _openMarks(List<AnnotationMark> marks, Rect anchor) {
    final source = _pane.marks;
    final key = _key;
    if (source == null || key == null) return;
    final following = _marks;
    unawaited(
      openAnnotationMarks(
        owner.context,
        marks,
        source,
        path: key,
        linkType: _pane.linkType,
        anchor: anchor,
      ).then((_) => following?.refresh()),
    );
  }

  /// Annotates the page in view of [session], [here] saying which are; with a
  /// pair on screen, the one the reader picks from a menu at [anchor].
  Future<void> annotatePage(
    ComicSource session,
    ComicHere here,
    Rect? anchor,
  ) async {
    final page = await _pageOf(here, anchor);
    if (page != null) await _annotate(session, page, null);
  }

  /// Reads the text of the page being read; with a pair on screen it asks
  /// which, from a menu at [anchor] (#1479).
  Future<void> recognizePage(
    ComicSource session,
    ComicHere here,
    Rect? anchor,
  ) async {
    final page = await _pageOf(here, anchor);
    if (page != null) await _recognize(session, page, null);
  }

  /// Reads the text of the area drawn (#1479).
  Future<void> recognizeArea(ComicSource session) async {
    final page = areas.page;
    final area = areas.area;
    if (page == null || area == null) return;
    final kept = pageAreaOf(area);
    areas.clear();
    if (kept != null) await _recognize(session, page, kept);
  }

  Future<void> _recognize(ComicSource session, int page, PageArea? area) async {
    final context = owner.context;
    await showOcrAreaText(
      context,
      pixels: () async => await decodeOcrBytes(await session.page(page)),
      area: area == null
          ? null
          : Rect.fromLTRB(
              area.left / 100,
              area.top / 100,
              area.right / 100,
              area.bottom / 100,
            ),
      // The annotation quotes what was read, with the picture of the area.
      onAnnotate: enabled
          ? (text) => unawaited(_annotate(session, page, area, quote: text))
          : null,
    );
  }

  /// Annotates the area drawn, and puts it away.
  Future<void> annotateArea(ComicSource session) async {
    final page = areas.page;
    final area = areas.area;
    if (page == null || area == null) return;
    final kept = pageAreaOf(area);
    areas.clear();
    if (kept != null) await _annotate(session, page, kept);
  }

  /// Copies a link to the area drawn, and puts it away.
  Future<void> copyAreaLink() async {
    final page = areas.page;
    final area = areas.area;
    final key = _key;
    final kept = area == null ? null : pageAreaOf(area);
    if (page == null || key == null || kept == null) return;
    areas.clear();
    await copyPlaceLink(owner.context, (
      path: key,
      place: PdfLocation(page: page + 1, area: kept),
      label: AppStrings.comicPageLabel(page + 1),
    ), _pane.linkType);
  }

  /// The page [here] means: the one on screen, or the one a menu at [anchor]
  /// picks of a pair; null when none is.
  Future<int?> _pageOf(ComicHere here, Rect? anchor) async {
    if (here.last == here.first) return here.first;
    return await showActionSheet<int>(
      owner.context,
      anchor: anchor,
      items: (context) => [
        for (final at in [here.first, here.last])
          ListTile(
            key: Key('comic-annotate-page-${at + 1}'),
            title: Text(AppStrings.comicPageLabel(at + 1)),
            onTap: () => Navigator.of(context).pop(at),
          ),
      ],
    );
  }

  /// Hands the annotation of page [page] (from 0), or of [area] of it, to the
  /// shell, with the picture of it when one can be made.
  Future<void> _annotate(
    ComicSource session,
    int page,
    PageArea? area, {
    String quote = '',
  }) async {
    final key = _key;
    final annotate = _pane.onAnnotate;
    if (key == null || annotate == null) return;
    AnnotationPicture? picture;
    try {
      picture = AnnotationPicture(
        bytes: await cropPage(await session.page(page), area),
        name: '${_pane.title} - p${page + 1}',
      );
    } on Object catch (error) {
      _log.warning('no picture of page ${page + 1} of ${_pane.title}: $error');
      if (owner.mounted) {
        ScaffoldMessenger.maybeOf(owner.context)?.showSnackBar(
          SnackBar(content: Text(AppStrings.annotationPictureFailed)),
        );
      }
    }
    if (!owner.mounted) return;
    annotate(
      Annotation(
        path: key,
        place: PdfLocation(page: page + 1, area: area),
        label: AppStrings.comicPageLabel(page + 1),
        quote: quote,
        picture: picture,
      ),
    );
  }

  /// Lets go of the marks and the area.
  void dispose() {
    _marks?.dispose();
    _marks = null;
    areas.dispose();
  }
}
