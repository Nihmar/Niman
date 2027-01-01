/// An attachment, shown in the note pane rather than handed to another
/// application: a picture, zoomed and panned, a PDF, page by page, an
/// EPUB, read like a note ([EpubPane]), or a comic archive, its pages
/// turned ([ComicPane]).
///
/// The tree lists every file of a library, and a picture, a PDF, a book or
/// a comic picked there opened as a note that is not text — a message, and on a
/// desktop a button to the system's application, with nothing at all on a
/// phone. The common ones are shown here instead, on every platform; the
/// rest still get the message and the button.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/annotation_mark_source.dart';
import 'package:niman/src/comic/comic_files.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/editor/note_column.dart';
import 'package:niman/src/epub/editing/epub_edit_saver.dart';
import 'package:niman/src/epub/epub_progress.dart';
import 'package:niman/src/preview/picture_file.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/ui/comic_look_target.dart';
import 'package:niman/src/ui/comic_pane.dart';
import 'package:niman/src/ui/epub_look_target.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/file_tree_context.dart';
import 'package:niman/src/ui/full_screen.dart';
import 'package:niman/src/ui/ocr/ocr_file_actions.dart';
import 'package:niman/src/ui/ocr/ocr_scan_text.dart';
import 'package:niman/src/ui/pdf_document_view.dart';
import 'package:niman/src/ui/picture_attachment.dart';
import 'package:niman/src/ui/shelf/rewrite/open_book_rewrite.dart';
import 'package:path/path.dart' as p;

/// Whether the file at [path] is an attachment the pane shows: a picture
/// ([drawnPictures]), a PDF, an EPUB or a comic archive.
///
/// With the readers off under [features] (#1109) a PDF, an EPUB and a comic
/// are not: they take the path of any file the pane does not show — the
/// message that it is not a text note and, where the platform has one, the
/// hand-off to the system's application. A picture is shown whatever the
/// readers say.
bool isShownAttachment(String path, [Features features = const Features()]) {
  final extension = p.extension(path).toLowerCase();
  return drawnPictures.contains(extension) || isReadFile(path, features);
}

/// Whether the file at [path] is one a reader shows, and keeps the place of:
/// a PDF, an EPUB or a comic archive, with the readers on under [features].
bool isReadFile(String path, [Features features = const Features()]) =>
    (p.extension(path).toLowerCase() == '.pdf' ||
        isBook(path) ||
        isComicFile(path)) &&
    features.isOn(LibraryFeature.readers);

/// Whether the file at [path] is a book, read by [EpubPane].
bool isBook(String path) => p.extension(path).toLowerCase() == '.epub';

/// The attachment at [path], an absolute path, in the note pane.
final class AttachmentView extends StatelessWidget {
  /// Shows the file at [path].
  const new({
    required this.path,
    this.launcher = const OsLauncher(),
    this.column = NoteColumn.off,
    this.onEditEpubLook,
    this.onEditComicLook,
    this.onEpubTextScale,
    this.onEpubProgressView,
    this.positions,
    this.anchor,
    this.find,
    this.reloadToken = 0,
    this.linkType = LinkType.wikilink,
    this.onAnnotate,
    this.onConvertBook,
    this.onRewriteBook,
    this.marks,
    this.ocr,
    this.fullScreen,
    this.spellCheck,
    this.saveSeams,
    this.fileChanges,
    super.key,
  });

  /// The attachment's absolute path.
  final String path;

  /// The OS seam behind the button to the system's application.
  final OsLauncher launcher;

  /// The shell's note column: a book is set in it like a note.
  final NoteColumn column;

  /// Opens the sheet that sets how the books look ([EpubPane.onEditLook]).
  final EpubLookRequest? onEditEpubLook;

  /// Opens the sheet that sets how the comics look and read
  /// ([ComicPane.onEditLook]).
  final ComicLookRequest? onEditComicLook;

  /// Keeps the books' text size a pinch or a zoom key reached
  /// ([EpubPane.onTextScale]).
  final ValueChanged<double>? onEpubTextScale;

  /// Keeps the view of the books' progress line
  /// ([EpubPane.onProgressView]).
  final ValueChanged<EpubProgressView>? onEpubProgressView;

  /// Where the library keeps where each book and PDF was left; null keeps
  /// none.
  final ReadingPositions? positions;

  /// The fragment of the link the file was opened by: a place in a book or
  /// a PDF (#282), which it opens at.
  final String? anchor;

  /// The words a hit of the library search found at [anchor]: a PDF or a book
  /// opens its find bar on the first of them (#1510). Each opening of a hit
  /// hands a list of its own, which is how the same hit asked for again is
  /// told from the same one handed again.
  final List<String>? find;

  /// Bumped when the same link is followed again.
  final int reloadToken;

  /// How the library writes links, for the one to the place being read in
  /// a book or a PDF.
  final LinkType linkType;

  /// Annotates a place of a book or a PDF in its companion note (#284);
  /// null offers no annotating.
  final void Function(Annotation annotation)? onAnnotate;

  /// Converts the book at the path it is handed into notes (#1138).
  final ValueChanged<String>? onConvertBook;

  /// Edits the details, or sets the cover, of the book at the path it is
  /// handed (#1538).
  final void Function(String path, BookRewrite what)? onRewriteBook;

  /// Where the library's books and PDFs were annotated (#285); null marks
  /// nothing.
  final AnnotationMarkSource? marks;

  /// Recognizes a PDF's or a picture's text (#594); null offers none.
  final OcrFileActions? ocr;

  /// Which book or comic is read in full screen ([EpubPane.fullScreen],
  /// [ComicPane.fullScreen]).
  final ValueNotifier<BookScreen?>? fullScreen;

  /// The app's spelling, for editing a book's text ([EpubPane.spellCheck]).
  final EditorSpellCheck? spellCheck;

  /// What the library gives a save of a book's text ([EpubPane.saveSeams]).
  final Future<EpubSaveSeams?> Function()? saveSeams;

  /// The files changed from outside ([EpubPane.fileChanges]).
  final Stream<Set<String>>? fileChanges;

  bool get _isPdf => p.extension(path).toLowerCase() == '.pdf';

  @override
  Widget build(BuildContext context) {
    // A book reads on the note's own ground, and brings its own row.
    if (isBook(path)) {
      return EpubPane(
        path: path,
        launcher: launcher,
        column: column,
        onEditLook: onEditEpubLook,
        onTextScale: onEpubTextScale,
        onProgressView: onEpubProgressView,
        positions: positions,
        anchor: anchor,
        find: find,
        reloadToken: reloadToken,
        linkType: linkType,
        onAnnotate: onAnnotate,
        onConvert: switch (onConvertBook) {
          final convert? => () => convert(path),
          null => null,
        },
        onRewrite: switch (onRewriteBook) {
          final rewrite? => (what) => rewrite(path, what),
          null => null,
        },
        marks: marks,
        fullScreen: fullScreen,
        spellCheck: spellCheck,
        saveSeams: saveSeams,
        fileChanges: fileChanges,
      );
    }
    // A comic reads on its own ground, and brings its own row.
    if (isComicFile(path)) {
      return ComicPane(
        path: path,
        launcher: launcher,
        column: column,
        onEditLook: onEditComicLook,
        positions: positions,
        anchor: anchor,
        reloadToken: reloadToken,
        linkType: linkType,
        onAnnotate: onAnnotate,
        marks: marks,
        ocr: ocr,
        fullScreen: fullScreen,
      );
    }
    final theme = Theme.of(context);
    return ColoredBox(
      color: theme.colorScheme.surfaceContainerLowest,
      // A PDF brings its own row, with the link to its page.
      child: _withText(
        _isPdf
            ? PdfDocumentView(
                path: path,
                launcher: launcher,
                linkType: linkType,
                positions: positions,
                anchor: anchor,
                find: find,
                reloadToken: reloadToken,
                onAnnotate: onAnnotate,
                marks: marks,
                ocr: ocr,
              )
            : PictureAttachment(
                path: path,
                launcher: launcher,
                ocr: ocr,
                // Only a picture of a library can be written back.
                editable: positions != null,
              ),
      ),
    );
  }

  /// [view] with its recognized text beside it, or under a switch, when
  /// the file has one (#595).
  Widget _withText(Widget view) => switch (ocr) {
    final ocr? => OcrScanText(actions: ocr, path: path, scan: view),
    null => view,
  };
}
