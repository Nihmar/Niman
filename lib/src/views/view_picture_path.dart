import 'package:niman/src/library/session.dart';
import 'package:niman/src/links/embed_path.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/property_links.dart' show wholeLinkOf;
import 'package:niman/src/views/view_answer.dart';
import 'package:path/path.dart' as p;

/// The file of the picture [value] names in the note of [row], a row of a
/// `view` block (#1599); null for none there is.
Future<String?> viewPicturePath(
  LibrarySession session,
  ViewRow row,
  String value,
) async {
  final root = session.root;
  if (root == null) return null;
  final target = switch (wholeLinkOf(value)) {
    WikiLink(:final ref) => ref.target,
    MarkdownLink(:final href) => href,
    null => value,
  };
  final note = p.join(root, p.joinAll(row.path.split('/')));
  return await resolveEmbedPath(target, note, root, await session.linkSource);
}
