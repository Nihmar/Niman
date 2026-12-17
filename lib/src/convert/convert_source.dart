/// One thing to convert (#1548): a note, a folder of notes, a book or a web
/// page.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/convert/convert_options.dart';
import 'package:niman/src/import/html/html_file.dart';
import 'package:path/path.dart' as p;

/// What a file is by its extension; null when nothing can become of it.
ConvertKind? convertKindOf(String path) {
  final extension = p.extension(path).toLowerCase();
  if (extension == '.md') return ConvertKind.note;
  if (extension == '.epub') return ConvertKind.book;
  if (isHtmlFile(path)) return ConvertKind.page;
  return null;
}

/// A note, a folder, a book or a page, as it was handed in.
@immutable
final class ConvertSource {
  /// A source of [kind] at [path].
  const new({
    required this.kind,
    required this.path,
    this.isFolder = false,
    this.inLibrary = true,
    this.name,
    this.parent,
  });

  /// What it is. A folder is [ConvertKind.note]: it holds notes.
  final ConvertKind kind;

  /// A note's or folder's path, library-relative and slash-separated ('' is
  /// the library); a book's or page's, absolute.
  final String path;

  /// Whether it is a folder of notes.
  final bool isFolder;

  /// Whether the file is in the open library: what lets its results go
  /// beside it.
  final bool inLibrary;

  /// The library folder a file in the library is in, library-relative; null
  /// for a file outside it: where its results go to start with.
  final String? parent;

  /// What a book or page is called when its file is not: the name a share
  /// came with, rather than its copy's.
  final String? name;

  /// What a person calls it: [name], or the file's own name.
  String get label {
    final named = name;
    if (named != null && named.trim().isNotEmpty) return p.basename(named);
    return p.posix.basename(path.replaceAll(r'\', '/'));
  }
}
