/// Annotating a PDF or a book from its pane (#284), without leaving it.
///
/// The pane says what is annotated — the place, and the passage when there
/// is one; this asks for the comment over the file ([showAnnotationSheet]),
/// writes it into the file's companion note ([CompanionNotes]), and says so,
/// offering the note. The reader stays where they were: opening the note is
/// a step of its own.
///
/// Every open note is saved first, and the one on screen re-read after:
/// the companion may be open in another pane, and its editor would write
/// its own copy back over the annotation.
///
/// It is also where a pane asks where its file was annotated (#285), how
/// a mark opens its note, where a passage is highlighted, a highlight
/// recoloured, removed or annotated (#626), and where a place is bookmarked
/// (#1573).
///
/// And where the files the reader reaches the end of are marked as read
/// (#1524, [FinishOnArrival]), while the library annotates.
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/annotations/annotation_mark_source.dart';
import 'package:niman/src/annotations/annotation_picture.dart';
import 'package:niman/src/annotations/bookmark_notes.dart';
import 'package:niman/src/annotations/companion_notes.dart';
import 'package:niman/src/annotations/finish_on_arrival.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/library/session.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/ui/annotation_sheet.dart';
import 'package:niman/src/ui/highlight_cards_flow.dart';
import 'package:niman/src/ui/library_verdicts.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:path/path.dart' as p;

/// The shell's side of annotating a file.
final class ShellAnnotationFlow
    implements AnnotationMarkSource, HighlightCardMaker {
  /// Annotates the files of [controller]'s library.
  new({
    required this.controller,
    required this.unsaved,
    required this.linkType,
    required this.onWritten,
    required this.onOpen,
  }) : _finishing = FinishOnArrival(
         arrivals: ReadingPositions.arrivals,
         root: () => controller.root,
         verdicts: () => libraryVerdicts(controller),
         beforeWrite: unsaved.saveAll,
         onWritten: onWritten,
       );

  /// The open library.
  final LibrarySession controller;

  /// The open notes, saved before the companion is written.
  final UnsavedTracker unsaved;

  /// How the library writes links.
  final LinkType Function() linkType;

  /// A companion was written: the note on screen may be it.
  final VoidCallback onWritten;

  /// Opens a note, the caret at an offset of its text.
  final void Function(String path, int offset) onOpen;

  static const AppLogger _log = AppLogger(name: 'annotations');

  final FinishOnArrival _finishing;

  /// Whether the readers annotate (#1109): off, they offer no annotating and
  /// draw no marks, the companion notes untouched.
  bool get enabled => libraryAnnotates(controller);

  /// Starts marking the files the reader reaches the end of as read (#1524).
  void watchReading() => _finishing.start();

  /// Stops marking them.
  void unwatchReading() => _finishing.stop();

  @override
  Future<List<AnnotationMark>> marksOf(String path) async {
    final ops = controller.ops;
    final fields = await controller.fieldSource;
    final links = await controller.linkSource;
    if (ops == null || fields == null || links == null) return const [];
    return await CompanionNotes(
      fields: fields,
      links: links,
      ops: ops,
    ).marksOf(path);
  }

  /// Every index change: a companion may have been written.
  @override
  Stream<Object?> get changes => controller.events;

  @override
  void open(AnnotationMark mark) => onOpen(mark.note, mark.offset);

  @override
  Future<HighlightColour> get colour async =>
      HighlightColour.fromId(await controller.ops?.highlightColour) ??
      HighlightColour.yellow;

  @override
  Future<void> highlight(Annotation annotation, {HighlightColour? colour}) =>
      _write((companions) async {
        final ops = controller.ops!;
        final written = await companions.write(
          annotation.highlighted(colour ?? await this.colour),
          folder: await ops.annotationsFolder,
          suffix: AppStrings.annotationNoteSuffix,
          linkType: linkType(),
        );
        if (colour != null) await ops.setHighlightColour(colour.id);
        _log.info('highlighted ${annotation.path} in ${written.path}');
      });

  @override
  Future<void> recolour(AnnotationMark mark, HighlightColour colour) =>
      _write((companions) async {
        await companions.recolour(mark, colour);
        await controller.ops!.setHighlightColour(colour.id);
      });

  @override
  Future<String> keepGathered(String path, String section) async {
    var note = '';
    await _write((companions) async {
      note = await companions.keepGathered(
        path,
        section,
        folder: await controller.ops!.annotationsFolder,
        suffix: AppStrings.annotationNoteSuffix,
      );
    });
    return note;
  }

  @override
  Future<void> removeHighlight(AnnotationMark mark) =>
      _write((companions) => companions.removeHighlight(mark));

  @override
  Future<void> annotateHighlight(AnnotationMark mark, String comment) => _write(
    (companions) => companions.annotateHighlight(
      mark,
      label: mark.label ?? AppStrings.highlightMark,
      comment: comment,
    ),
  );

  @override
  Future<void> addBookmark(Annotation bookmark) => _write((companions) async {
    final written = await companions.write(
      bookmark,
      folder: await controller.ops!.annotationsFolder,
      suffix: AppStrings.annotationNoteSuffix,
      linkType: linkType(),
    );
    _log.info('bookmarked ${bookmark.path} in ${written.path}');
  });

  @override
  Future<void> renameBookmark(AnnotationMark mark, String name) =>
      _write((companions) => BookmarkNotes(companions).rename(mark, name));

  @override
  Future<RemovedBookmark> removeBookmark(AnnotationMark mark) async {
    late final RemovedBookmark removed;
    await _write((companions) async {
      removed = await BookmarkNotes(companions).remove(mark);
    });
    return removed;
  }

  @override
  Future<void> putBackBookmark(RemovedBookmark removed) =>
      _write((companions) => BookmarkNotes(companions).putBack(removed));

  HighlightCardsFlow get _cards => HighlightCardsFlow(
    controller: controller,
    unsaved: unsaved,
    linkType: linkType,
    onWritten: onWritten,
  );

  @override
  bool get canMakeCards => _cards.enabled;

  @override
  Future<void> makeCards(
    BuildContext context,
    String path,
    List<AnnotationMark> marks,
  ) => _cards.make(context, path, marks);

  /// Makes cards of every highlight of the file at [path] (#1485).
  Future<void> makeBookCards(BuildContext context, String path) async {
    final marks = await marksOf(path);
    if (!context.mounted) return;
    await makeCards(context, path, marks);
  }

  /// Runs [change] on the open library's companions (#626): the open notes
  /// saved first, for an editor holding the companion not to write its
  /// copy back over the change, and the note on screen re-read after.
  Future<void> _write(
    Future<void> Function(CompanionNotes companions) change,
  ) async {
    final ops = controller.ops;
    final fields = await controller.fieldSource;
    final links = await controller.linkSource;
    if (ops == null || fields == null || links == null) {
      throw StateError('no library is open');
    }
    await unsaved.saveAll();
    await change(CompanionNotes(fields: fields, links: links, ops: ops));
    onWritten();
  }

  /// [annotation] with its picture written into the attachments folder
  /// (#1420); with none when it cannot be, the annotation going on without
  /// it. `made` is the picture's library-relative path when this call made
  /// the file, and null when there is none or it was already there.
  Future<({Annotation annotation, String? made})> _storePicture(
    Annotation annotation,
    NoteOperations ops,
  ) async {
    final picture = annotation.picture;
    final root = controller.root;
    if (picture == null || root == null) {
      return (annotation: annotation, made: null);
    }
    try {
      final stored = await storeAnnotationPicture(
        picture,
        libraryRoot: root,
        folder: await ops.attachmentsFolder,
      );
      return (
        annotation: annotation.withPicture(stored.picture),
        made: stored.created ? stored.picture.path : null,
      );
    } on Object catch (error) {
      _log.warning('could not store the picture of ${annotation.path}: $error');
      return (annotation: annotation, made: null);
    }
  }

  /// Removes the picture at library-relative [path], written for an
  /// annotation whose note was not: nothing links to it.
  Future<void> _discardPicture(String path) async {
    final root = controller.root;
    if (root == null) return;
    try {
      await File(p.join(root, path)).delete();
    } on Object catch (error) {
      _log.warning('could not remove the unlinked picture $path: $error');
    }
  }

  /// Asks for the comment on [annotation], and writes it.
  Future<void> annotate(BuildContext context, Annotation annotation) async {
    final comment = await showAnnotationSheet(
      context,
      label: annotation.label,
      quote: annotation.quote,
      // A passage annotated with a definition opens with it written in.
      comment: annotation.comment,
      picture: annotation.picture?.bytes,
    );
    if (comment == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final ops = controller.ops;
      final fields = await controller.fieldSource;
      final links = await controller.linkSource;
      if (ops == null || fields == null || links == null) {
        throw StateError('no library is open');
      }
      await unsaved.saveAll();
      final said = annotation.withComment(comment);
      final stored = await _storePicture(said, ops);
      final WrittenAnnotation written;
      try {
        written = await CompanionNotes(fields: fields, links: links, ops: ops)
            .write(
              stored.annotation,
              folder: await ops.annotationsFolder,
              suffix: AppStrings.annotationNoteSuffix,
              linkType: linkType(),
            );
      } on Object {
        final made = stored.made;
        if (made != null) await _discardPicture(made);
        rethrow;
      }
      _log.info('annotated ${annotation.path} in ${written.path}');
      onWritten();
      final lost =
          said.picture != null && stored.annotation.picture?.path == null;
      messenger.showSnackBar(
        SnackBar(
          // An action would keep it up until it is dismissed by hand (#508).
          persist: false,
          content: Text(
            lost
                ? '${AppStrings.annotationSaved} · '
                      '${AppStrings.annotationPictureFailed}'
                : AppStrings.annotationSaved,
          ),
          action: SnackBarAction(
            label: AppStrings.annotationOpenNote,
            onPressed: () => onOpen(written.path, written.offset),
          ),
        ),
      );
    } on Object catch (error) {
      _log.warning('could not annotate ${annotation.path}: $error');
      messenger.showSnackBar(
        SnackBar(content: Text(AppStrings.annotationFailed)),
      );
    }
  }
}
