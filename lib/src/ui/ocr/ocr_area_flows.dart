/// Reading the text of an area of a picture or of a PDF's page (#1479): the
/// page is shown with a frame to put over the text, and what is under the
/// frame is read.
library;

import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:niman/src/ocr/ocr_page_source.dart';
import 'package:niman/src/ui/ocr/ocr_area_dialog.dart';
import 'package:niman/src/ui/picture_crop_overlay.dart';
import 'package:niman/src/ui/strings.dart';

/// Shows [image] under a frame, and resolves to the frame's place when it is
/// confirmed, fractions of the image's sides; null when it is not.
Future<Rect?> showOcrAreaPicker(
  BuildContext context, {
  required ImageProvider image,
}) => showDialog<Rect>(
  context: context,
  builder: (context) => _AreaPicker(image: image),
);

final class _AreaPicker extends StatefulWidget {
  const new({required this.image});

  final ImageProvider image;

  @override
  State<_AreaPicker> createState() => _AreaPickerState();
}

final class _AreaPickerState extends State<_AreaPicker> {
  Rect _crop = const Rect.fromLTRB(0.1, 0.1, 0.9, 0.9);
  double? _aspect;
  ImageStream? _stream;
  late final ImageStreamListener _listener = ImageStreamListener((info, _) {
    final image = info.image;
    if (mounted) setState(() => _aspect = image.width / image.height);
  });

  @override
  void initState() {
    super.initState();
    _stream = widget.image.resolve(ImageConfiguration.empty)
      ..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aspect = _aspect;
    return Dialog(
      key: const Key('ocr-area-picker'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: aspect == null
                  ? const SizedBox(
                      height: 160,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : AspectRatio(
                      aspectRatio: aspect,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image(image: widget.image, fit: BoxFit.fill),
                          PictureCropOverlay(
                            crop: _crop,
                            onChanged: (crop) => setState(() => _crop = crop),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(AppStrings.actionCancel),
                ),
                FilledButton(
                  key: const Key('ocr-area-pick'),
                  onPressed: aspect == null
                      ? null
                      : () => Navigator.of(context).pop(_crop),
                  child: Text(AppStrings.ocrRecognizeAction),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Reads an area of the picture at [path], an absolute path, that the reader
/// frames over it.
Future<void> recognizePictureArea(BuildContext context, String path) async {
  final area = await showOcrAreaPicker(
    context,
    image: ResizeImage(
      FileImage(File(path)),
      width: 2048,
      height: 2048,
      policy: ResizeImagePolicy.fit,
    ),
  );
  if (area == null || !context.mounted) return;
  await showOcrAreaText(
    context,
    pixels: () => decodeOcrImage(path),
    area: area,
  );
}

/// Reads an area of page [page] (from 1) of the PDF at [path], an absolute
/// path, that the reader frames over it.
Future<void> recognizePdfArea(
  BuildContext context,
  String path,
  int page,
) async {
  final OcrPixels rendered;
  final pages = await OcrPdfPages.open(path);
  try {
    rendered = await pages.render(page.clamp(1, pages.count));
  } finally {
    await pages.close();
  }
  // The pixels travel once: the picture of the page is made from the bytes,
  // and the reading gets a copy.
  final bytes = rendered.data.materialize().asUint8List();
  final image = await _imageOf(bytes, rendered);
  if (!context.mounted) return;
  final area = await showOcrAreaPicker(context, image: MemoryImage(image));
  if (area == null || !context.mounted) return;
  await showOcrAreaText(
    context,
    pixels: () async => (
      data: TransferableTypedData.fromList([bytes]),
      width: rendered.width,
      height: rendered.height,
      bgra: rendered.bgra,
      ppi: rendered.ppi,
    ),
    area: area,
  );
}

/// [bytes], the pixels of [shape], as a PNG the picker can show.
Future<Uint8List> _imageOf(Uint8List bytes, OcrPixels shape) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
  final descriptor = ui.ImageDescriptor.raw(
    buffer,
    width: shape.width,
    height: shape.height,
    pixelFormat: shape.bgra ? ui.PixelFormat.bgra8888 : ui.PixelFormat.rgba8888,
  );
  // Shown small: the picker is a dialog.
  final codec = await descriptor.instantiateCodec(
    targetWidth: shape.width > 1600 ? 1600 : shape.width,
  );
  final frame = await codec.getNextFrame();
  try {
    final png = await frame.image.toByteData(format: ui.ImageByteFormat.png);
    return png!.buffer.asUint8List();
  } finally {
    frame.image.dispose();
    codec.dispose();
    descriptor.dispose();
    buffer.dispose();
  }
}
