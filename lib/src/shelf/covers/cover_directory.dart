/// Where the device keeps the covers (#1522).
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// The most the covers' folder holds.
const int coverCacheMaxBytes = 128 * 1024 * 1024;

/// The folder of the covers on this device: in the application's cache
/// folder, which the system may empty, never in a library, never synced.
Future<Directory> coverCacheDirectory() async => Directory(
  p.join((await getApplicationCacheDirectory()).path, 'shelf-covers'),
);
