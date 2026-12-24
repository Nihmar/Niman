/// Where the device keeps the attachments' thumbnails (#1580).
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// The most the thumbnails' folder holds: a photo's is some 60 KB, so about
/// two thousand pictures, many screens of the grid. Those of a larger library
/// are made again when they are scrolled back to, which costs less than a
/// folder that grows with it.
const int thumbnailCacheMaxBytes = 128 * 1024 * 1024;

/// The folder of the thumbnails on this device, beside the covers' and apart
/// from it, so a scroll through the pictures does not push the covers out: in
/// the application's cache folder, which the system may empty, never in a
/// library, never synced.
Future<Directory> thumbnailCacheDirectory() async => Directory(
  p.join((await getApplicationCacheDirectory()).path, 'attachment-thumbnails'),
);
