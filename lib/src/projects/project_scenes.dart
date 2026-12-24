/// The scenes of a project a note is in (#1591): the ones that name it in a
/// property.
library;

import 'package:niman/src/frontmatter/typed_note.dart';
import 'package:niman/src/links/link_query.dart';
import 'package:niman/src/links/property_links.dart' show wholeLinkOf;
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/projects/project_sections.dart';

/// The scenes among [notes] by the path of each note a property of theirs
/// links to, in the order of [notes].
///
/// One batch of lookups for the lot: a novel has a few hundred scenes, each
/// with a handful of links.
Future<Map<String, List<TypedNote>>> scenesByNote(
  List<TypedNote> notes,
  QueryResolver links,
) async {
  final asked = <TypedNote, Set<LinkQuery>>{
    for (final note in notes)
      if (note.type == sceneNoteType)
        note: {
          for (final values in note.fields.values)
            for (final value in values)
              if (wholeLinkOf(value) case final link?)
                ?linkQueryOf(link, note.path),
        },
  };
  final found = await links.resolveQueries([
    for (final queries in asked.values) ...queries,
  ]);
  final out = <String, List<TypedNote>>{};
  for (final MapEntry(key: scene, value: queries) in asked.entries) {
    final named = {
      for (final query in queries)
        if (found[query] case ResolvedNote(:final note)) note.path,
    };
    for (final path in named) {
      (out[path] ??= []).add(scene);
    }
  }
  return out;
}
