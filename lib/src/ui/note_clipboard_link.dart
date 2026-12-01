/// Ctrl/⌘+K over a line of selected text with a URL on the clipboard (#1397):
/// the link is written with that address, in one undo step, rather than
/// left for the writer to type it.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/editor/link_paste.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/markdown/surface_controller.dart';

/// The link button's first try: a clipboard URL over the selected text.
final class NoteClipboardLink {
  /// A link written into the note [surface] holds.
  const new({
    required this.surface,
    required this.canInsert,
    required this.activeFormats,
    this.readClipboard = _readPlainText,
  });

  /// The note on the editor surface, or null before one is open.
  final MarkdownSurfaceController? Function() surface;

  /// Whether the note takes an edit from outside the editor.
  final bool Function() canInsert;

  /// The formats on at the caret: a selection in a link is left to the
  /// button, which takes the link off.
  final ValueListenable<Set<ToolbarItem>> activeFormats;

  /// Reads the clipboard's plain text.
  final Future<String?> Function() readClipboard;

  static Future<String?> _readPlainText() async =>
      (await Clipboard.getData(Clipboard.kTextPlain))?.text;

  /// Whether a line is selected that a clipboard URL could link: the button
  /// then reads the clipboard before it does what it always did.
  bool get offered => _line() != null;

  /// The selected text, when there is a line of it to link.
  String? _line() {
    final surface = this.surface();
    if (!canInsert() || surface == null) return null;
    if (activeFormats.value.contains(ToolbarItem.link)) return null;
    final at = surface.selection.clampTo(surface.buffer.length);
    if (at.isCollapsed) return null;
    final selected = surface.buffer.substring(at.start, at.end);
    if (selected.contains('\n') || selected.trim().isEmpty) return null;
    return selected;
  }

  /// Links the selected line to the URL on the clipboard: true when it did,
  /// false when the button is to do what it always did.
  ///
  /// The clipboard is read only with a line selected, so a button pressed on
  /// a caret never reads it. A selection that is not the one asked about
  /// when the clipboard answers is left alone.
  Future<bool> insert() async {
    final selected = _line();
    if (selected == null) return false;
    final url = clipboardUrl(await readClipboard());
    if (url == null || _line() != selected) return false;
    final link = linkOverSelection(selected, url);
    if (link == null) return false;
    surface()?.replaceSelection(link);
    return true;
  }
}
