import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/attachments/thumbnails/attachment_thumbnails.dart';
import 'package:niman/src/comic/picture_size.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/ui/file_icon.dart';

/// What stands for an attachment in a row or a tile (#1580): its picture when
/// it is one, and the icon of its family until the picture is there, when it
/// cannot be made, and for every other file.
///
/// It fills the place its parent gives it, the same before and after the
/// picture comes. The thumbnail is asked for when this is first drawn and
/// given up when it leaves the screen, so a tile scrolled past makes nothing.
///
/// It is decorative: the row it is in says the file's name.
final class AttachmentThumb extends StatefulWidget {
  /// The thumb of [file], its picture asked of [thumbnails] (none asks for
  /// none) and drawn by [fit].
  const new({
    required this.file,
    required this.thumbnails,
    required this.fit,
    super.key,
  });

  /// The file.
  final Attachment file;

  /// Where the picture is asked for.
  final AttachmentThumbnails? thumbnails;

  /// How the picture fills the place.
  final BoxFit fit;

  @override
  State<AttachmentThumb> createState() => _AttachmentThumbState();
}

final class _AttachmentThumbState extends State<AttachmentThumb> {
  CoverRequest? _request;
  Uint8List? _bytes;
  PictureSize? _size;

  /// Whether a frame of a picture of this file was drawn: from then on one is
  /// on screen, and the icon does not come back while another is decoded.
  bool _drawn = false;

  @override
  void initState() {
    super.initState();
    _ask();
  }

  @override
  void didUpdateWidget(AttachmentThumb oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = oldWidget.file;
    final now = widget.file;
    final other =
        before.path != now.path || oldWidget.thumbnails != widget.thumbnails;
    if (!other && before.size == now.size && before.modified == now.modified) {
      return;
    }
    _request?.cancel();
    // The same file, changed, keeps its picture until the new answer: the
    // thumb does not blink.
    if (other) _show(null);
    _ask();
  }

  @override
  void dispose() {
    _request?.cancel();
    super.dispose();
  }

  void _ask() {
    final request = _request = widget.thumbnails?.request(widget.file);
    if (request == null) return _show(null);
    unawaited(
      request.bytes.then((bytes) {
        if (!mounted || !identical(_request, request)) return;
        if (bytes == null && _bytes == null) return;
        setState(() => _show(bytes));
      }),
    );
  }

  void _show(Uint8List? bytes) {
    _bytes = bytes;
    _size = bytes == null ? null : pictureSizeOf(bytes);
    if (bytes == null) _drawn = false;
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LayoutBuilder(
      builder: (context, constraints) {
        final place = constraints.biggest;
        final icon = _icon(context, place);
        final bytes = _bytes;
        return SizedBox(
          width: place.width.isFinite ? place.width : null,
          height: place.height.isFinite ? place.height : null,
          child: bytes == null
              ? icon
              : Image.memory(
                  bytes,
                  key: const Key('attachment-thumb-image'),
                  fit: widget.fit,
                  cacheWidth: _decodedWidth(
                    place * MediaQuery.devicePixelRatioOf(context),
                  ),
                  gaplessPlayback: true,
                  frameBuilder: (_, picture, frame, synchronously) {
                    if (frame != null || synchronously) _drawn = true;
                    return _drawn ? picture : icon;
                  },
                  errorBuilder: (_, _, _) => icon,
                ),
        );
      },
    ),
  );

  Widget _icon(BuildContext context, Size place) => Center(
    child: Icon(
      fileIconFor(widget.file.name),
      size: place.shortestSide.isFinite
          ? (place.shortestSide * 0.4).clamp(20, 48)
          : 24,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );

  /// The width the picture is decoded at to fill [place], in pixels: not its
  /// own, or a list of small rows would hold every picture whole. It goes by
  /// eighths, so a window being resized does not decode at every step.
  int? _decodedWidth(Size place) {
    final size = _size;
    if (size == null || !place.isFinite) return null;
    final scale = math.max(
      place.width / size.width,
      place.height / size.height,
    );
    final eighths = (scale * 8).ceil().clamp(1, 8);
    return (size.width * eighths / 8).ceil();
  }
}
