/// Where the device keeps the thumbnails (#1521).
library;

import 'dart:io';

import 'package:niman/src/core/sealed/device_folders.dart';
import 'package:path/path.dart' as p;

/// The folder of the thumbnails' cache on this device: in the application's
/// cache folder, which the system may empty, and never in a library.
Future<Directory> thumbnailCacheDirectory() async =>
    Directory(p.join(await DeviceFolders.cacheNow(), 'opds-thumbnails'));
