/// What a paste into a note does before it is plain text: files copied in
/// a file manager are attached (#1249); cells copied from a spreadsheet, or
/// a CSV file's lines, become a Markdown table, and a snackbar offers the
/// text as it was (#1248). A URL pasted over a line of text makes the text a
/// link to it (#1397), and the snackbar offers the text as it was too. A web
/// page's HTML becomes Markdown when the library asks for it (#1397).
library;

import 'package:flutter/material.dart';
import 'package:niman/src/capture/paste/clipboard_html.dart';
import 'package:niman/src/capture/paste/paste_markdown.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/editor/block_padding.dart';
import 'package:niman/src/editor/link_paste.dart';
import 'package:niman/src/markdown/table/clipboard_table.dart';
import 'package:niman/src/ui/capture/paste_markdown_flow.dart'
    show offerPlainText;
import 'package:niman/src/ui/note_view_handle.dart' show PastedText;
import 'package:niman/src/ui/strings.dart';

/// The text just before and just after a note's selection, two characters
/// each ([padBlock]'s reading).
typedef SelectionSurroundings = ({String before, String after});

/// A note's paste, asked by the editor before it pastes text: true when it
/// took the clipboard.
final class NotePaste {
  /// A paste into the note the callbacks reach.
  const new({
    required this.canInsert,
    required this.clipboardFiles,
    required this.attach,
    required this.caretInCode,
    required this.surroundings,
    required this.selectedText,
    required this.plainText,
    required this.clipboardHtml,
    required this.convertsHtml,
    required this.pasteText,
    required this.replacePasted,
    required this.messenger,
  });

  /// Whether the note takes text now.
  final bool Function() canInsert;

  /// Reads the paths of the files on the clipboard (#1249).
  final Future<List<String>> Function() clipboardFiles;

  /// Copies files into the attachments folder and links them at the caret:
  /// true when there were files to attach.
  final Future<bool> Function(List<String> paths) attach;

  /// Whether the caret is in code, where a paste stays text.
  final bool Function() caretInCode;

  /// The text around the selection, or null when there is no note.
  final SelectionSurroundings? Function() surroundings;

  /// The text the selection holds, empty when there is none.
  final String Function() selectedText;

  /// Reads the clipboard's plain text.
  final Future<String?> Function() plainText;

  /// Reads the clipboard's HTML, and the page it came from.
  final Future<ClipboardHtml?> Function() clipboardHtml;

  /// Whether a plain paste converts the clipboard's HTML to Markdown.
  final bool Function() convertsHtml;

  /// Puts text in place of the selection, one undo step.
  final PastedText? Function(String text) pasteText;

  /// Puts text back in place of a paste, while the note still holds it.
  final void Function(PastedText pasted, String text) replacePasted;

  /// Where the snackbar goes.
  final ScaffoldMessengerState? Function() messenger;

  static const _log = AppLogger(name: 'paste');

  /// Takes the clipboard when it holds files, attached (#1249), a table, or
  /// a URL over a line of text (#1397): true when it did.
  ///
  /// Text that is not one of those is pasted here too, from the text just
  /// read: a clipboard of 40 MB is read once, not by this and again by the
  /// editor that asked (#1356).
  Future<bool> paste() async {
    if (!canInsert()) return false;
    final files = await clipboardFiles();
    if (files.isNotEmpty && await attach(files)) return true;
    if (caretInCode()) return false;
    final text = await plainText();
    if (text == null || text.isEmpty) return false;
    final table = tableFromClipboard(text);
    final around = surroundings();
    if (around == null) return false;
    if (table == null) return await _pasteText(text);
    final block = padBlock(
      table.toLines().join('\n'),
      before: around.before,
      after: around.after,
    );
    final pasted = pasteText(block);
    if (pasted == null) return false;
    _log.info('table: ${table.columns} columns, ${table.rows.length + 1} rows');
    _offerText(
      const Key('paste-table-done'),
      AppStrings.pastedAsTable,
      pasted,
      text,
    );
    return true;
  }

  /// Pastes [text]: as a link over the selected line when it is one URL, as
  /// Markdown when the clipboard carries HTML and the library converts it,
  /// otherwise as it is.
  Future<bool> _pasteText(String text) async {
    final url = clipboardUrl(text);
    final link = url == null ? null : linkOverSelection(selectedText(), url);
    if (link == null) {
      if (convertsHtml() && await _pasteHtml(text)) return true;
      return pasteText(text) != null;
    }
    final pasted = pasteText(link);
    if (pasted == null) return false;
    _offerText(
      const Key('paste-link-done'),
      AppStrings.pastedAsLink,
      pasted,
      text,
    );
    return true;
  }

  /// Pastes the clipboard's HTML as Markdown, linked to its page when the
  /// browser said which, and offers Undo, which puts [text] in its place:
  /// false when the HTML says nothing the plain text does not.
  Future<bool> _pasteHtml(String text) async {
    final choice = await chosenPaste(clip: await clipboardHtml(), plain: text);
    if (choice == null || !choice.markdown) return false;
    // HTML that comes to the text already — most of what an editor copies —
    // is not worth a conversion.
    if (choice.text.trim() == text.trim()) return false;
    final pasted = pasteText(choice.text);
    if (pasted == null) return false;
    _log.info('html: ${choice.text.length} characters of Markdown');
    offerPlainText(
      messenger(),
      choice,
      text,
      () => replacePasted(pasted, text),
    );
    return true;
  }

  /// Says what the paste made of the clipboard, with the action that puts
  /// the text back as it was.
  void _offerText(Key key, String message, PastedText pasted, String text) {
    messenger()
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          key: key,
          // An action would keep it up until it is dismissed by hand (#508).
          persist: false,
          content: Text(message),
          action: SnackBarAction(
            label: AppStrings.pasteAsText,
            onPressed: () => replacePasted(pasted, text),
          ),
        ),
      );
  }
}
