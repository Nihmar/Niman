/// A picture on a whiteboard (#1609): a card's, and a group's background.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/core/picture_changes.dart';
import 'package:niman/src/preview/decode_bound.dart';
import 'package:niman/src/preview/picture_file.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_held.dart';

/// How a picture fills its box: JSON Canvas's `backgroundStyle`.
enum WhiteboardPictureFit {
  /// It fills the box, what does not fit cut away.
  cover,

  /// It is shown whole, its proportions kept.
  ratio,

  /// It is repeated at its own size.
  repeat;

  /// The fit a group's `backgroundStyle` names; one not known covers.
  static WhiteboardPictureFit of(String? style) => switch (style) {
    'ratio' => ratio,
    'repeat' => repeat,
    _ => cover,
  };
}

/// The factor a picture is decoded by for a surface zoomed at [zoom]: the
/// smallest power of two that is at least [zoom].
///
/// A power of two and not the zoom itself: a zoom that goes on for a hundred
/// frames decodes a picture once each time it doubles, not at every frame.
double whiteboardDecodeScale(double zoom) {
  if (!zoom.isFinite || zoom <= 0) return 1;
  // The log of an exact power of two lands a hair above the integer.
  final exponent = (math.log(zoom) / math.ln2 - 1e-9).ceil();
  return math.pow(2, exponent.clamp(-4, 4)).toDouble();
}

/// The picture at [path], filling the box it is given as [fit] says and
/// decoded at the size it is shown at (#1194), the surface's [zoom] and the
/// screen's pixel ratio counted. Its file is read off the UI isolate.
final class WhiteboardPicture extends StatelessWidget {
  /// Shows the picture at the absolute [path].
  const new({
    required this.path,
    required this.placeholder,
    this.fit = WhiteboardPictureFit.cover,
    this.zoom = 1,
    this.label,
    this.held,
    super.key,
  });

  /// The picture's absolute path.
  final String path;

  /// What stands in for a file that is no picture after all.
  final Widget placeholder;

  /// How it fills its box.
  final WhiteboardPictureFit fit;

  /// How much the surface scales the box it is laid out in.
  final double zoom;

  /// What a screen reader calls it; null for one that only decorates.
  final String? label;

  /// The pictures already decoded: then only those are shown, and nothing is
  /// read.
  final WhiteboardHeld? held;

  /// The longest side a repeated picture is decoded at: it is drawn at its
  /// own size whatever the box, so nothing else bounds it.
  static const int maxTile = 2048;

  BoxFit get _box => switch (fit) {
    WhiteboardPictureFit.cover => BoxFit.cover,
    WhiteboardPictureFit.ratio => BoxFit.contain,
    WhiteboardPictureFit.repeat => BoxFit.none,
  };

  Alignment get _alignment =>
      fit == WhiteboardPictureFit.repeat ? Alignment.topLeft : Alignment.center;

  ImageRepeat get _repeat => fit == WhiteboardPictureFit.repeat
      ? ImageRepeat.repeat
      : ImageRepeat.noRepeat;

  @override
  Widget build(BuildContext context) {
    if (held case final held?) {
      final image = held.pictures[path];
      if (image == null) return placeholder;
      return SizedBox.expand(
        child: RawImage(
          image: image,
          fit: _box,
          alignment: _alignment,
          repeat: _repeat,
        ),
      );
    }
    final ratio =
        MediaQuery.devicePixelRatioOf(context) * whiteboardDecodeScale(zoom);
    return LayoutBuilder(
      builder: (context, constraints) {
        final box = constraints.biggest;
        final width = decodeBound(box.width, ratio);
        final height = decodeBound(box.height, ratio);
        final file = pictureFile(path);
        // A picture written anew under its name (#1480) is a new image.
        return ValueListenableBuilder<int>(
          valueListenable: PictureChanges.revision,
          builder: (context, revision, _) => Image(
            key: ValueKey(revision),
            image: switch (fit) {
              WhiteboardPictureFit.cover => pictureCovering(
                file,
                width: width,
                height: height,
              ),
              WhiteboardPictureFit.ratio => pictureWithin(
                file,
                width: width,
                height: height,
              ),
              // An SVG is drawn at its own size as it is.
              WhiteboardPictureFit.repeat when file is SvgFileImage => file,
              WhiteboardPictureFit.repeat => ResizeImage(
                file,
                width: maxTile,
                height: maxTile,
                policy: ResizeImagePolicy.fit,
              ),
            },
            width: box.width,
            height: box.height,
            fit: _box,
            alignment: _alignment,
            repeat: _repeat,
            semanticLabel: label,
            excludeFromSemantics: label == null,
            // Decoded again for a deeper zoom, it keeps the frame it has.
            gaplessPlayback: true,
            errorBuilder: (context, error, stack) => placeholder,
          ),
        );
      },
    );
  }
}
