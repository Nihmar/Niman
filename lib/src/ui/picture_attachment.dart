/// A picture of the library in the note pane: viewed, and, where the library
/// can write it, edited (#1480).
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/preview/picture_file.dart';
import 'package:niman/src/ui/attachment_bar.dart';
import 'package:niman/src/ui/attachment_picture.dart';
import 'package:niman/src/ui/file_tree_context.dart';
import 'package:niman/src/ui/ocr/ocr_area_flows.dart';
import 'package:niman/src/ui/ocr/ocr_file_actions.dart';
import 'package:niman/src/ui/ocr/ocr_file_controls.dart';
import 'package:niman/src/ui/picture_edit.dart';
import 'package:niman/src/ui/picture_edit_save.dart';
import 'package:niman/src/ui/picture_editor.dart';
import 'package:niman/src/ui/strings.dart';

/// The picture at [path] and its row; the row's button swaps the picture for
/// the editor, which swaps it back when it is done.
final class PictureAttachment extends StatefulWidget {
  /// Shows the picture at [path], an absolute path. [editable] says it is in
  /// a library, which can write the result of an edit.
  const new({
    required this.path,
    required this.launcher,
    this.ocr,
    this.editable = false,
    super.key,
  });

  /// The picture's absolute path.
  final String path;

  /// The OS seam behind the button to the system's application.
  final OsLauncher launcher;

  /// Recognizes the picture's text (#594); null offers none.
  final OcrFileActions? ocr;

  /// Whether the picture can be edited.
  final bool editable;

  @override
  State<PictureAttachment> createState() => _PictureAttachmentState();
}

final class _PictureAttachmentState extends State<PictureAttachment> {
  bool _editing = false;
  bool _canReplace = false;
  late PictureSaver _saver;

  @override
  void didUpdateWidget(PictureAttachment oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) _editing = false;
  }

  Future<void> _edit() async {
    _saver = PictureSaver(
      ProviderScope.containerOf(
        context,
        listen: false,
      ).read(librarySessionProvider),
    );
    final canReplace = await _saver.canReplace();
    if (!mounted) return;
    setState(() {
      _canReplace = canReplace;
      _editing = true;
    });
  }

  Future<void> _saveCopy(Uint8List bytes, String extension) async {
    final messenger = ScaffoldMessenger.of(context);
    final name = await _saver.saveCopy(widget.path, bytes, extension);
    messenger.showSnackBar(
      SnackBar(content: Text(AppStrings.pictureSaved(name))),
    );
  }

  Future<void> _replace(Uint8List bytes, String extension) async {
    final messenger = ScaffoldMessenger.of(context);
    await _saver.replace(widget.path, bytes);
    messenger.showSnackBar(SnackBar(content: Text(AppStrings.pictureReplaced)));
  }

  @override
  Widget build(BuildContext context) {
    if (_editing) {
      return PictureEditor(
        path: widget.path,
        saveCopy: _saveCopy,
        replace: _canReplace && keepsFormat(_extension) ? _replace : null,
        onDone: () => setState(() => _editing = false),
      );
    }
    return Column(
      children: [
        Expanded(child: AttachmentPicture(path: widget.path)),
        AttachmentBar(
          path: widget.path,
          launcher: widget.launcher,
          actions: [
            // Turning and cutting are done on pixels, which an SVG has not.
            if (widget.editable && !isSvgFile(widget.path))
              IconButton(
                key: const Key('picture-edit-button'),
                tooltip: AppStrings.pictureEditAction,
                icon: const Icon(Icons.crop_rotate),
                visualDensity: VisualDensity.compact,
                onPressed: () => unawaited(_edit()),
              ),
            if (widget.ocr case final ocr? when isRecognizableFile(widget.path))
              OcrFileControls(
                actions: ocr,
                path: widget.path,
                onArea: () =>
                    unawaited(recognizePictureArea(context, widget.path)),
              ),
          ],
        ),
      ],
    );
  }

  String get _extension {
    final dot = widget.path.lastIndexOf('.');
    return dot < 0 ? '' : widget.path.substring(dot);
  }
}
