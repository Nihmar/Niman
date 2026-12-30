/// Where the device keeps the covers (#1522).
library;

import 'dart:io';

import 'package:niman/src/core/sealed/device_folders.dart';
import 'package:path/path.dart' as p;

/// The most the covers' folder holds.
const int coverCacheMaxBytes = 128 * 1024 * 1024;

/// The folder of the covers on this device: in the application's cache
/// folder, which the system may empty, never in a library, never synced.
Future<Directory> coverCacheDirectory() async =>
    Directory(p.join(await DeviceFolders.cacheNow(), 'shelf-covers'));
