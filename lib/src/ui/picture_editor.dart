/// Rotating and cropping a picture of the library (#1480): the picture, a
/// frame over it, the turns, and the ways to keep the result.
library;

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/picture_crop_overlay.dart';
import 'package:niman/src/ui/picture_edit.dart';
import 'package:niman/src/ui/strings.dart';

/// Keeps what the editor made of a picture: [bytes], in the format
/// [extension] names. Throws when it cannot.
typedef PictureKeep = Future<void> Function(Uint8List bytes, String extension);

/// The editor of the picture at [path], an absolute path.
final class PictureEditor extends StatefulWidget {
  /// Edits the picture at [path]. [saveCopy] keeps the result as a file
  /// beside it, [replace] in its place (null where that is not offered: the
  /// library has no trash, or the format is not one that is written back),
  /// and [onDone] says the editor is finished with, saved or not.
  const new({
    required this.path,
    required this.saveCopy,
    required this.onDone,
    this.replace,
    super.key,
  });

  /// The picture's absolute path.
  final String path;

  /// Keeps the result as a file of its own.
  final PictureKeep saveCopy;

  /// Keeps the result in the original's place, with the old one in the
  /// trash.
  final PictureKeep? replace;

  /// The editor is finished with.
  final VoidCallback onDone;

  @override
  State<PictureEditor> createState() => _PictureEditorState();
}

final class _PictureEditorState extends State<PictureEditor> {
  static const Rect _whole = Rect.fromLTRB(0, 0, 1, 1);

  late final ImageProvider _image = ResizeImage(
    FileImage(File(widget.path)),
    width: 2048,
    height: 2048,
    policy: ResizeImagePolicy.fit,
  );
  ImageStream? _stream;
  late final ImageStreamListener _listener = ImageStreamListener(
    (info, _) {
      final image = info.image;
      if (mounted) {
        setState(() => _size = Size(image.width + 0.0, image.height + 0.0));
      }
    },
    onError: (error, stack) {
      if (mounted) setState(() => _failed = true);
    },
  );

  Size? _size;
  bool _failed = false;
  int _turns = 0;
  Rect _crop = _whole;
  bool _busy = false;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _stream = _image.resolve(ImageConfiguration.empty)..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  PictureEdit get _edit =>
      PictureEdit(quarterTurns: _turns, crop: _crop == _whole ? null : _crop);

  void _turn(int by) => setState(() {
    _turns = (_turns + by) % 4;
    // A frame drawn on the picture as it was lies somewhere else once it
    // is turned: the turned picture starts whole.
    _crop = _whole;
  });

  Future<void> _keep(PictureKeep keep, String extension) async {
    setState(() {
      _busy = true;
      _error = false;
    });
    try {
      final bytes = await editPicture(widget.path, _edit);
      await keep(bytes, extension);
      if (mounted) widget.onDone();
    } on Object {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = _size;
    final turned = _turns.isOdd && size != null ? size.flipped : size;
    final replace = widget.replace;
    return Column(
      key: const Key('picture-editor'),
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: _failed
                  ? Icon(Icons.broken_image_outlined, color: theme.hintColor)
                  : turned == null
                  ? const CircularProgressIndicator()
                  : AspectRatio(
                      aspectRatio: turned.width / turned.height,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          RotatedBox(
                            key: const Key('picture-editor-image'),
                            quarterTurns: _turns,
                            child: Image(image: _image, fit: BoxFit.fill),
                          ),
                          PictureCropOverlay(
                            crop: _crop,
                            onChanged: (crop) => setState(() => _crop = crop),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
        if (_error)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              AppStrings.pictureEditFailed,
              key: const Key('picture-editor-error'),
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                IconButton(
                  key: const Key('picture-rotate-left'),
                  tooltip: AppStrings.pictureRotateLeft,
                  icon: const Icon(Icons.rotate_left),
                  onPressed: _busy ? null : () => _turn(-1),
                ),
                IconButton(
                  key: const Key('picture-rotate-right'),
                  tooltip: AppStrings.pictureRotateRight,
                  icon: const Icon(Icons.rotate_right),
                  onPressed: _busy ? null : () => _turn(1),
                ),
                TextButton(
                  key: const Key('picture-crop-reset'),
                  onPressed: _busy || _crop == _whole
                      ? null
                      : () => setState(() => _crop = _whole),
                  child: Text(AppStrings.homeReset),
                ),
                TextButton(
                  key: const Key('picture-cancel'),
                  onPressed: _busy ? null : widget.onDone,
                  child: Text(AppStrings.actionCancel),
                ),
                if (replace != null)
                  TextButton(
                    key: const Key('picture-replace'),
                    onPressed: _busy || _edit.isIdentity
                        ? null
                        : () => unawaited(_keep(replace, _extension)),
                    child: Text(AppStrings.pictureReplace),
                  ),
                FilledButton(
                  key: const Key('picture-save-copy'),
                  onPressed: _busy || _edit.isIdentity
                      ? null
                      : () => unawaited(_keep(widget.saveCopy, _extension)),
                  child: Text(AppStrings.pictureSaveCopy),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// The extension the result is written with.
  String get _extension => editedExtension(_original);

  String get _original {
    final name = widget.path;
    final dot = name.lastIndexOf('.');
    return dot < 0 ? '' : name.substring(dot);
  }
}
