import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

/// Loads Roboto, the face Android draws the app in, from the SDK's cache.
///
/// The test font is a box a letter wide, which sets every word twice as wide
/// as a real one: what fits on a line is measured in the font the app has.
Future<void> loadAppFont() async {
  final font = File(
    p.join(
      Platform.environment['FLUTTER_ROOT']!,
      'bin',
      'cache',
      'artifacts',
      'material_fonts',
      'Roboto-Regular.ttf',
    ),
  );
  final loader = FontLoader('Roboto')
    ..addFont(font.readAsBytes().then((b) => ByteData.view(b.buffer)));
  await loader.load();
}
