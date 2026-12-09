import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:niman/src/diagrams/diagram_file_name.dart';
import 'package:niman/src/markdown/render/diagram_save_scope.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/ui/diagram_export_flow.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// A diagram of the note saved as an image: the Save as image button of the
/// read pane's diagrams and of `live`'s.
///
/// The file is named here, from the note and the diagram — its title, or
/// its number among the note's diagrams, read from the buffer the pane it
/// was asked from draws — and handed to the library's [saver].
final class NoteDiagramSave {
  /// Saves the diagrams of the note at the absolute [notePath] through
  /// [saver], from the note view's [context]; [readBuffer] is the buffer the
  /// read pane draws, [editorBuffer] the editor's, null before it is open.
  const new({
    required this.saver,
    required this.notePath,
    required this.context,
    required this.readBuffer,
    required this.editorBuffer,
  });

  /// The library's way of saving a diagram; null offers no saving.
  final DiagramSaver? Function() saver;

  /// The note's absolute path.
  final String Function() notePath;

  /// The note view's context: it outlives a diagram the editor scrolls away.
  final BuildContext Function() context;

  /// The read pane's buffer.
  final SourceBuffer Function() readBuffer;

  /// The editor's buffer, or null.
  final SourceBuffer? Function() editorBuffer;

  /// Whether the note's diagrams can be saved.
  bool get offered => saver() != null;

  /// Saves a diagram of the read pane: a stable tear-off, so what is built
  /// on it is not told to draw again.
  void requestFromRead(DiagramSaveRequest request) =>
      unawaited(_save(request, readBuffer()));

  /// Saves a diagram of `live`.
  void requestFromEditor(DiagramSaveRequest request) =>
      unawaited(_save(request, editorBuffer()));

  Future<void> _save(DiagramSaveRequest request, SourceBuffer? buffer) async {
    final saver = this.saver();
    if (saver == null) return;
    final path = notePath();
    await saver(
      context(),
      notePath: path,
      stem: stemFor(request, p.basenameWithoutExtension(path), buffer),
      request: request,
    );
  }

  /// The name, without extension, of the file the diagram [request] asks
  /// for is saved as, from the note named [note] whose text [buffer] holds.
  static String stemFor(
    DiagramSaveRequest request,
    String note,
    SourceBuffer? buffer,
  ) {
    final line = request.fenceLine;
    final title = mermaidTitle(request.source);
    return diagramFileStem(
      note: note,
      word: AppStrings.diagramTitle,
      title: title,
      number: title != null || line == null || buffer == null
          ? null
          : mermaidNumberAt(buffer.lineAt, buffer.lineCount, line),
    );
  }
}
