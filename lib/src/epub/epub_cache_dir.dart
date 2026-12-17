/// Where the converted books and their pictures are kept (#1481).
library;

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// The folder of the app's cache the books' pictures go under; the converted
/// text is kept beside them, and the library search reads it from there
/// (#1510).
Future<String> epubCacheDir() async =>
    p.join((await getApplicationCacheDirectory()).path, 'epub');
