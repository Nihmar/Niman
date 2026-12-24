/// Whether a file is a whiteboard: a `.canvas` file, while the library's
/// Whiteboards feature is on (#1609).
library;

import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';

/// Whether [path] is a `.canvas` file.
bool isWhiteboardPath(String path) => path.toLowerCase().endsWith('.canvas');

/// Whether [path] is shown as a whiteboard under [features]: off, it opens
/// as text, as it did before.
bool isWhiteboardFile(String path, Features features) =>
    isWhiteboardPath(path) && features.isOn(LibraryFeature.whiteboards);
