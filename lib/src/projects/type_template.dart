/// Writing the templates of the types the app brings (#1589, #1603, #1604).
library;

import 'package:niman/src/frontmatter/yaml_scalar.dart';
import 'package:niman/src/ui/strings.dart';

/// A field: its key, its label, and the line that says what it is.
typedef TypeField = (String key, String label, String? kind);

/// The line of a field picked from [values].
String typeChoice(List<String> values) {
  final items = [for (final v in values) yamlString(v, inFlow: true)];
  return 'choice: [${items.join(', ')}]';
}

/// The property that says how far a note is, one of [values], and where it
/// shows.
(TypeField, String) typeStatus(List<String> values) => (
  ('status', AppStrings.novelStatus, typeChoice(values)),
  '[list, whiteboard]',
);

/// The text of an Overview: a `view` block of these lines under each title,
/// and alone where that is empty: the parts of an Overview have heads of their
/// own.
String typeOverview(List<(String title, String lines)> blocks) => [
  for (final (title, lines) in blocks)
    '${title.isEmpty ? '' : '## $title\n\n'}```view\n$lines\n```\n',
].join('\n');

/// The text of a note with nothing yet under [titles].
String typeSections(List<String> titles) =>
    [for (final title in titles) '\n## $title\n'].join();

/// The template of the notes of a kind: `type:` [type], filed in the project's
/// [folder] as [filename], with [fields], each with where it shows besides the
/// note, and [keys], what a new note already says.
String typeTemplate({
  required String type,
  String? folder,
  String? filename,
  List<(TypeField, String? show)> fields = const [],
  Map<String, String> keys = const {},
  String body = '',
}) {
  final out = StringBuffer('---\n');
  if (folder != null || filename != null || fields.isNotEmpty) {
    out.write('niman:\n');
  }
  if (folder != null) {
    final path = folder.isEmpty ? '{{project}}' : '{{project}}/$folder';
    out.write('  folder: ${yamlDoubleQuoted(path)}\n');
  }
  if (filename != null) out.write('  filename: ${yamlString(filename)}\n');
  if (fields.isNotEmpty) out.write('  fields:\n');
  for (final ((key, label, kind), show) in fields) {
    out.write('    $key:\n      label: ${yamlString(label)}\n');
    if (kind != null) out.write('      $kind\n');
    if (show != null) out.write('      show: $show\n');
  }
  out.write('type: $type\n');
  for (final key in {
    for (final ((key, _, _), _) in fields) key,
    ...keys.keys,
  }) {
    final value = keys[key] ?? '';
    out.write(value.isEmpty ? '$key:\n' : '$key: ${yamlString(value)}\n');
  }
  return (out..write('---\n$body')).toString();
}
