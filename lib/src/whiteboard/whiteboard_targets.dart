/// The library files a whiteboard names (#1612): the `file` of a card and the
/// `background` of a group, read from the root of the library.
///
/// The index, a rename, *Links to this note* and the surface all ask here, so
/// the file a card opens is the file its link was drawn to.
library;

import 'package:niman/src/links/link_path.dart';
import 'package:niman/src/links/resolver.dart';

/// The question the `file` or `background` [written] asks the resolver, or
/// null when it names no file of the library.
///
/// A path in a `.canvas` file is a plain path, not a Markdown href: a `#` or a
/// `%` in it is part of the file's name, so both are escaped for the resolver,
/// which reads an href.
LinkQuery? canvasFileQuery(String? written) {
  final path = written?.trim() ?? '';
  if (path.isEmpty || LinkPaths.hasScheme(path)) return null;
  final href = path.replaceAll('%', '%25').replaceAll('#', '%23');
  if (LinkPaths.markdownTarget(href) == null) return null;
  return (target: href, from: '', markdown: true);
}

/// The library-relative path of the file each of [files] names, by the text
/// it is written with; one that is not in the library is left out.
Future<Map<String, String>> resolveCanvasFiles(
  Iterable<String> files,
  QueryResolver resolver,
) async {
  final queries = <String, LinkQuery>{
    for (final file in files) file: ?canvasFileQuery(file),
  };
  if (queries.isEmpty) return const {};
  final resolved = await resolver.resolveQueries(queries.values.toSet());
  return {
    for (final MapEntry(key: file, value: query) in queries.entries)
      if (resolved[query] case ResolvedNote(:final note)) file: note.path,
  };
}
