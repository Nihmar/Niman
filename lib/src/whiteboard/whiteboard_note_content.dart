/// What a whiteboard's card shows of a note (#1609): its title, the fields of
/// a note with a type, and its first lines.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/frontmatter/typed_fields.dart';
import 'package:niman/src/markdown/inline/inline_parser.dart';
import 'package:niman/src/markdown/read_block.dart';
import 'package:niman/src/whiteboard/whiteboard_outline.dart';

/// A field of a note's frontmatter as a card writes it.
typedef WhiteboardNoteField = ({String name, String value});

/// The beginning of a note, read once for a card.
@immutable
final class WhiteboardNoteContent {
  /// A note called [title], with [fields] and the Markdown [body].
  const new({required this.title, this.fields = const [], this.body = ''});

  /// Reads the note at library-relative [path] from [head], its beginning
  /// with `\n` line endings; [startLine] is the line a card's `subpath`
  /// names, where its text starts.
  ///
  /// The frontmatter is never part of the text. A note without a `type:` has
  /// no fields: the keys of an ordinary note are about the note, not what it
  /// says.
  factory of(String head, {required String path, int? startLine}) {
    final name = whiteboardFileName(path);
    final block = frontmatterBlock(head);
    final after = block == null ? 0 : block.endLine + 1;
    final front = block == null ? null : parseFrontmatterBlock(block.text);
    final title = front?.title?.trim() ?? '';
    final shown = title.isEmpty ? name : title;
    final from = startLine == null || startLine < after ? after : startLine;
    var body = _cut(head, from);
    if (from == after) body = _withoutTitle(body, {shown, name});
    return WhiteboardNoteContent(
      title: shown,
      fields: block == null || (front?.type?.trim() ?? '').isEmpty
          ? const []
          : _fieldsOf(block.text),
      body: body,
    );
  }

  /// What the note is called: its `title:`, else its file's name.
  final String title;

  /// The fields of a note with a type, in the order they are written.
  final List<WhiteboardNoteField> fields;

  /// The Markdown of its first lines, at most [maxBody] characters.
  final String body;

  /// The longest [body]: more than the largest card shows at once.
  static const int maxBody = 16384;

  /// The keys that are not what the note says: what names, files and finds
  /// it, and what Niman keeps for its own views of it.
  static const Set<String> _notShown = {
    'type',
    'title',
    'tags',
    'aliases',
    'pinned',
    'lang',
    'limits',
    'collapsed',
    'annotates',
    'niman',
  };

  static List<WhiteboardNoteField> _fieldsOf(String source) => [
    for (final field in frontmatterFieldsIn(source).fields)
      if (!_notShown.contains(field.key.toLowerCase()))
        if (_valueOf(field) case final value when value.isNotEmpty)
          (name: field.key, value: value),
  ];

  /// A field's value as a reader sees it: `[[People/Teo|Teo]]` is `Teo`.
  static String _valueOf(FrontmatterField field) => [
    for (final value in field.values)
      if (value.trim().isNotEmpty)
        ReadInline.plainOf(InlineParser(value.trim()).parse()),
  ].join(', ');

  /// [head] from its line [from], cut to [maxBody] and without the blank
  /// lines it starts with.
  static String _cut(String head, int from) {
    var at = 0;
    for (var line = 0; line < from; line++) {
      final next = head.indexOf('\n', at);
      if (next < 0) return '';
      at = next + 1;
    }
    while (true) {
      final next = head.indexOf('\n', at);
      if (next < 0 || head.substring(at, next).trim().isNotEmpty) break;
      at = next + 1;
    }
    var end = at + maxBody;
    if (end >= head.length) return head.substring(at).trimRight();
    // Not in the middle of a character's two units.
    if (head.codeUnitAt(end - 1) & 0xFC00 == 0xD800) end--;
    return head.substring(at, end);
  }

  /// [body] without a first heading that only says the card's title again.
  static String _withoutTitle(String body, Set<String> titles) {
    if (!body.startsWith('# ')) return body;
    final end = body.indexOf('\n');
    final line = end < 0 ? body : body.substring(0, end);
    if (!titles.contains(whiteboardTextLines(line).firstOrNull)) return body;
    return end < 0 ? '' : body.substring(end + 1).trimLeft();
  }

  @override
  bool operator ==(Object other) =>
      other is WhiteboardNoteContent &&
      other.title == title &&
      other.body == body &&
      other.fields.length == fields.length &&
      other.fields.indexed.every((at) => at.$2 == fields[at.$1]);

  @override
  int get hashCode => Object.hash(title, body, Object.hashAll(fields));
}
