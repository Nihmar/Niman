/// Where the converted books and their pictures are kept (#1481).
library;

import 'package:niman/src/core/sealed/device_folders.dart';
import 'package:path/path.dart' as p;

/// The folder of the app's cache the books' pictures go under; the converted
/// text is kept beside them, and the library search reads it from there
/// (#1510).
Future<String> epubCacheDir() async =>
    p.join(await DeviceFolders.cacheNow(), 'epub');
