/// Writing the templates of the types the app brings (#1589, #1603).
library;

import 'package:niman/src/frontmatter/yaml_scalar.dart';

/// A field: its key, its label, and the line that says what it is.
typedef TypeField = (String key, String label, String? kind);

/// The line of a field picked from [values].
String typeChoice(List<String> values) {
  final items = [for (final v in values) yamlString(v, inFlow: true)];
  return 'choice: [${items.join(', ')}]';
}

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
