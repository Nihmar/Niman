/// A file an operation was about to replace is not the one it was told of.
library;

/// The file at [path] was changed by something else — a sync, another
/// program — since the stamp the caller holds was taken, so replacing it
/// would overwrite what it does not know.
final class FileChangedOnDisk implements Exception {
  /// The file at [path] changed.
  const new(this.path);

  /// The file's absolute path.
  final String path;

  @override
  String toString() => 'FileChangedOnDisk: "$path" is not the file it was';
}
