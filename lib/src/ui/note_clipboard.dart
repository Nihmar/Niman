/// What a note does with the clipboard before it is plain text: the files it
/// attaches (#1249, #1250), and the paste ([NotePaste]).
library;

import 'package:flutter/material.dart';
import 'package:niman/src/capture/paste/clipboard_files.dart';
import 'package:niman/src/capture/paste/clipboard_html.dart';
import 'package:niman/src/capture/paste/platform_clipboard_files.dart';
import 'package:niman/src/capture/paste/platform_clipboard_html.dart';
import 'package:niman/src/library/attachment_store.dart';
import 'package:niman/src/ui/capture/paste_markdown_flow.dart'
    show readPlainClipboard;
import 'package:niman/src/ui/note_attach.dart';
import 'package:niman/src/ui/note_editor_options.dart';
import 'package:niman/src/ui/note_inserts.dart';
import 'package:niman/src/ui/note_paste.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:path/path.dart' as p;

/// A note's files and paste, reached through callbacks.
final class NoteClipboard {
  /// The clipboard of the note the callbacks reach.
  new({
    required this.services,
    required this.options,
    required this.path,
    required this.canInsert,
    required this.inserts,
    required this.caretInCode,
    required this.convertsHtml,
    required this.messenger,
  });

  /// The note's services.
  final NoteServices Function() services;

  /// The editor's options.
  final NoteEditorOptions Function() options;

  /// The note's path.
  final String Function() path;

  /// Whether the note takes an insert.
  final bool Function() canInsert;

  /// What goes into the note from outside the editor's own keys.
  final NoteInserts inserts;

  /// Whether the caret is in code, where a paste stays text.
  final bool Function() caretInCode;

  /// Whether a plain paste converts a web page's HTML: the setting, with
  /// the library's web capture on (#1397).
  final bool Function() convertsHtml;

  /// Where a snackbar goes, or null while the note is not on screen.
  final ScaffoldMessengerState? Function() messenger;

  /// Files pasted or dropped on the note, copied into the attachments
  /// folder and linked at the caret (#1249, #1250).
  late final NoteAttach attach = NoteAttach(
    libraryRoot: () => services().libraryRoot,
    notePath: path,
    linkType: () => options().linkType,
    // Without the suggester, the file's name: a note's without `.md`, as a
    // wikilink names it, anything else's with its extension.
    wikiTarget: (target) async =>
        await services().wikilinkSuggester?.targetOf(target) ??
        (p.extension(target).toLowerCase() == '.md'
            ? p.basenameWithoutExtension(target)
            : p.basename(target)),
    importFile: (root, source) =>
        services().importImage?.call(root, source) ??
        importImageToLibrary(
          libraryRoot: root,
          sourcePath: source,
          attachmentsFolder: options().attachmentsFolder,
        ),
    insert: inserts.insertAttachmentLinks,
    messenger: messenger,
  );

  /// The platform's reader of the files on the clipboard (#1249).
  late final ClipboardFilesReader files = platformClipboardFiles();

  /// The platform's reader of the clipboard's HTML (#531).
  late final ClipboardHtmlReader html = platformClipboardHtml();

  /// The editor's paste, before it is plain text: spreadsheet cells
  /// become a table (#1248), a URL over a line of text a link (#1397), and
  /// a web page's HTML, when the library asks for it, Markdown (#1397).
  late final NotePaste paste = NotePaste(
    canInsert: canInsert,
    clipboardFiles: () => services().readClipboardFiles?.call() ?? files.read(),
    attach: attach.attach,
    caretInCode: caretInCode,
    surroundings: inserts.surroundings,
    selectedText: () => inserts.selectedText,
    plainText: readPlainClipboard,
    clipboardHtml: () => services().readClipboardHtml?.call() ?? html.read(),
    convertsHtml: convertsHtml,
    pasteText: inserts.pasteText,
    replacePasted: inserts.replacePasted,
    messenger: messenger,
  );
}
