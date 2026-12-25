/// The app's side of a run (#1548): the settings read once before it starts,
/// and the things only the UI isolate can do, gathered into what the steps
/// are handed.
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/convert/convert_env.dart';
import 'package:niman/src/convert/convert_todo_sources.dart';
import 'package:niman/src/convert/note_file_builder.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/core/text_scale.dart';
import 'package:niman/src/export/export_folder.dart';
import 'package:niman/src/library/library_written.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/ui/convert_words.dart';
import 'package:niman/src/ui/export_seams.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_export_pictures.dart';

/// Reads what a run needs of [session]'s open library.
///
/// The theme is read from [context] here, while it is certainly valid: the
/// drawn PDF of a machine with no print engine is painted with it, and the
/// run outlives the screen it started on.
Future<ConvertEnv> convertEnvOf(
  BuildContext context, {
  required LibrarySession session,
  required ExportSeams seams,
  required String root,
  required String libraryName,
  required String? engine,
  required String? outsideFolder,
  required LinkSource? linkSource,
  required ConvertTodoSources? todoBlocks,
  ConvertBook? book,
}) async {
  final ops = session.ops!;
  final settings = session.librarySettings;
  final theme = markdownThemeOf(context, scaler: noteTextScalerOf(context));
  final paper = await session.appSettings.pdfPaper;
  return ConvertEnv(
    root: root,
    libraryName: libraryName,
    language: AppLanguages.resolved.id,
    words: convertWords(),
    builder: NoteFileBuilder(
      pdfPrinter: seams.pdfPrinter,
      epubExport: seams.epubExport,
      theme: theme,
      language: AppLanguages.resolved.id,
      paper: paper,
      kanban: settings.features.value.isOn(LibraryFeature.kindKanban),
      linkSource: linkSource,
      whiteboards: whiteboardPicturesOf(session, root: root, links: linkSource),
      todoBlocks: todoBlocks,
      pageEpub: seams.pageEpub,
    ),
    engine: engine,
    attachments: await ops.attachmentsFolder,
    linkType: await settings.linkType,
    readNote: ops.readNote,
    readNoteBytes: ops.readNoteBytes,
    wrote: (files) => session.wrote(root: root, files: files),
    indexMade: ({required made, required note, attachments}) =>
        indexLibraryWritten(
          session,
          root: root,
          made: made,
          note: note,
          attachments: attachments,
        ),
    saveFile: seams.saveExportFile,
    startFolder: exportStartFolder(await settings.exportFolder, root),
    outsideFolder: outsideFolder,
    book: book,
  );
}
