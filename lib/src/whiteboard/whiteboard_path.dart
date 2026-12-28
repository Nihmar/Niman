/// Whether a file is a whiteboard: a `.canvas` file, while the library's
/// Whiteboards feature is on (#1609).
library;

import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';

/// Whether [path] is a `.canvas` file.
bool isWhiteboardPath(String path) => path.toLowerCase().endsWith('.canvas');

/// The name to make a whiteboard with from what was [typed], where its
/// extension is not written twice; null when nothing is left.
String? whiteboardNameOf(String typed) {
  final name = typed.trim();
  final base = isWhiteboardPath(name)
      ? name.substring(0, name.length - '.canvas'.length).trim()
      : name;
  return base.isEmpty ? null : base;
}

/// Whether [path] is shown as a whiteboard under [features]: off, it opens
/// as text, as it did before.
bool isWhiteboardFile(String path, Features features) =>
    isWhiteboardPath(path) && features.isOn(LibraryFeature.whiteboards);
