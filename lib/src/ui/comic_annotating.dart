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
import 'package:niman/src/comic/comic_session.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/annotation_mark_chooser.dart';
import 'package:niman/src/ui/comic_areas.dart';
import 'package:niman/src/ui/comic_page_layer.dart';
import 'package:niman/src/ui/comic_pane.dart';
import 'package:niman/src/ui/comic_picture.dart' show ComicLayerBuilder;
import 'package:niman/src/ui/comic_progress_line.dart' show ComicHere;
import 'package:niman/src/ui/file_marks.dart';
import 'package:niman/src/ui/place_link_button.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The annotating of the comic that [owner], its pane, shows.
final class ComicAnnotating {
  /// Annotates what [owner] shows.
  new(this.owner);

  static const AppLogger _log = AppLogger(name: 'comic');

  /// The pane.
  final State<ComicPane> owner;

  /// The area being drawn or pointed at, and the marks.
  final ComicAreas areas = ComicAreas();

  FileMarks? _marks;

  ComicPane get _pane => owner.widget;

  /// The comic's library-relative path; null outside a library.
  String? get _key => _pane.positions?.keyOf(_pane.path);

  /// Whether the comic can be annotated: it is in a library whose shell
  /// takes annotations.
  bool get enabled => _pane.onAnnotate != null && _key != null;

  /// Follows the marks of the comic the pane shows now.
  void follow() {
    _marks?.dispose();
    _marks = null;
    areas.marks = const [];
    final source = _pane.marks;
    final key = _key;
    if (source == null || key == null) return;
    _marks = FileMarks(source, key)
      ..addListener(() => areas.marks = _marks?.marks ?? const []);
  }

  /// What is drawn over each page of [session].
  ComicLayerBuilder layerFor(ComicSession session) =>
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
    ComicSession session,
    ComicHere here,
    Rect? anchor,
  ) async {
    var page = here.first;
    if (here.last != here.first) {
      final picked = await showActionSheet<int>(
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
      if (picked == null) return;
      page = picked;
    }
    await _annotate(session, page, null);
  }

  /// Annotates the area drawn, and puts it away.
  Future<void> annotateArea(ComicSession session) async {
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

  /// Hands the annotation of page [page] (from 0), or of [area] of it, to the
  /// shell, with the picture of it when one can be made.
  Future<void> _annotate(ComicSession session, int page, PageArea? area) async {
    final key = _key;
    final annotate = _pane.onAnnotate;
    if (key == null || annotate == null) return;
    AnnotationPicture? picture;
    try {
      picture = AnnotationPicture(
        bytes: await cropPage(await session.page(page), area),
        name: '${p.basenameWithoutExtension(_pane.path)} - p${page + 1}',
      );
    } on Object catch (error) {
      _log.warning('no picture of page ${page + 1} of ${_pane.path}: $error');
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
