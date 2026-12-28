/// A file whose name is being changed by rules, and what a rule may put in
/// its name.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/core/files.dart';
import 'package:path/path.dart' as p;

/// A file, or a folder, among those being renamed.
@immutable
final class RenameFile {
  /// The entry at library-relative [path].
  const new(
    this.path, {
    this.isDir = false,
    this.author = '',
    this.date,
    this.linkedBy = const {},
  });

  /// Where it is, library-relative.
  final String path;

  /// Whether it is a folder, whose name has no extension.
  final bool isDir;

  /// Who wrote it, as its properties or its book say; empty when they do not.
  final String author;

  /// The date in its properties.
  final DateTime? date;

  /// The notes that link to it, by their row in the index.
  final Set<int> linkedBy;

  /// The folder it is in, library-relative; empty for the library itself.
  String get parent => parentOf(path);

  /// Its name without the extension, which no rule touches.
  String get name => isDir
      ? p.posix.basename(path)
      : splitFileName(p.posix.basename(path)).base;

  /// The extension with its dot; empty for a folder.
  String get extension =>
      isDir ? '' : splitFileName(p.posix.basename(path)).ext;

  /// The name of the folder it is in.
  String get folder => parent.isEmpty ? '' : p.posix.basename(parent);
}
