/// Which files are comic archives (#1420).
library;

import 'package:path/path.dart' as p;

/// The extensions of a comic archive: a zip, a RAR, a 7z and a tar.
const Set<String> comicExtensions = {'.cbz', '.cbr', '.cb7', '.cbt'};

/// Whether [path] names a comic archive, by its extension.
bool isComicFile(String path) =>
    comicExtensions.contains(p.extension(path).toLowerCase());
