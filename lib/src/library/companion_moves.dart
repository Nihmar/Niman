/// The companion notes of what a rename or a move carries (#1573).
///
/// A companion names its file in a property, `annotates:`, which is no link
/// of the note's text: `rewriteMovedLinks` does not read it and the index
/// keeps no edge for it. Left as it was, a book renamed had no companion any
/// more, and with it went its annotations, bookmarks, stars and review.
///
/// It follows as the links do, by the same rules: the note is asked before
/// the move which file it names, and written after it, the value in the form
/// it was written in and nothing else of the block touched.
library;

import 'package:niman/src/annotations/companion_notes.dart';
import 'package:niman/src/frontmatter/fields.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/frontmatter/yaml_scalar.dart';
import 'package:niman/src/links/link_moves.dart';
import 'package:niman/src/links/moved_links.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/links/rewrite.dart';
import 'package:yaml/yaml.dart';

/// The companions of the files [moves] carries, by their path before the
/// move, each with what its `annotates:` resolved to: asked while the index
/// still says it.
Future<Map<String, MovedLinks>> companionsOfMoved(
  LinkMoves moves, {
  required FieldSource fields,
  required QueryResolver resolver,
}) async {
  final asked = <LinkQuery>{};
  for (final (:note, :value) in await fields.fieldValues(CompanionNotes.key)) {
    final query = CompanionNotes.queryOf(value, from: note.path);
    if (moves.mayName(query.target, markdown: query.markdown)) asked.add(query);
  }
  if (asked.isEmpty) return const {};
  final old = <String, Map<(String, bool), String>>{};
  final resolved = await resolver.resolveQueries(asked);
  for (final MapEntry(key: query, value: outcome) in resolved.entries) {
    if (outcome is! ResolvedNote || !moves.moved(outcome.note.path)) continue;
    (old[query.from!] ??= {})[(query.target, query.markdown)] =
        outcome.note.path;
  }
  return {
    for (final MapEntry(key: note, value: named) in old.entries)
      note: MovedLinks.resolved(named),
  };
}

/// The companion [text] with its `annotates:` following [moves], or [text]
/// itself when nothing of it changes. [named] is what it resolved to before
/// the move ([companionsOfMoved]); the rest is as [rewriteMovedLinks] has it.
String rewriteMovedCompanion(
  String text, {
  required String from,
  required String at,
  required LinkMoves moves,
  required MovedLinks named,
  String? renamedFrom,
  String? renamedTo,
}) {
  final block = frontmatterBlock(text);
  if (block == null) return text;
  final YamlNode doc;
  try {
    doc = loadYamlNode(block.text);
  } on Object {
    return text;
  }
  if (doc is! YamlMap) return text;

  String moved(String value) => rewriteMovedLinks(
    value,
    from: from,
    at: at,
    moves: moves,
    resolved: named,
    renamedFrom: renamedFrom,
    renamedTo: renamedTo,
  );
  // The YAML starts on the line after the opening fence.
  final base = text.indexOf('\n') + 1;
  final edits = <(int, int, String)>[];
  void follow(YamlNode node, {required bool inFlow}) {
    if (node is YamlList) {
      final flow = inFlow || node.style == CollectionStyle.FLOW;
      for (final item in node.nodes) {
        follow(item, inFlow: flow);
      }
      return;
    }
    if (node is! YamlScalar) return;
    final value = '${node.value ?? ''}'.trim();
    if (value.isEmpty || _isBlock(node.style)) return;
    // A path on its own is read as a wikilink's is.
    final bare = !value.startsWith('[');
    final written = bare ? '[[$value]]' : value;
    final next = moved(written);
    if (next == written) return;
    final plain = bare ? next.substring(2, next.length - 2) : next;
    edits.add((
      base + node.span.start.offset,
      base + node.span.end.offset,
      node.style == ScalarStyle.DOUBLE_QUOTED
          ? yamlDoubleQuoted(plain)
          : yamlString(plain, inFlow: inFlow),
    ));
  }

  for (final MapEntry(:key, :value) in doc.nodes.entries) {
    final name = key is YamlNode ? key.value : key;
    if ('$name'.trim().toLowerCase() == CompanionNotes.key) {
      follow(value, inFlow: doc.style == CollectionStyle.FLOW);
    }
  }
  var out = text;
  for (final (start, end, value) in edits.reversed) {
    out = out.replaceRange(start, end, value);
  }
  return out;
}

/// Whether a value is written as a block of lines, which names no file.
bool _isBlock(ScalarStyle style) =>
    style == ScalarStyle.LITERAL || style == ScalarStyle.FOLDED;
