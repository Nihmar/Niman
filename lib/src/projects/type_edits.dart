/// Changing the fields a template declares (#1601), in the template's own text:
/// its comments, its order and whatever this build does not know stay.
///
/// Every edit is read back before it is answered: one the template would not
/// say the same of is no edit, and answers null.
library;

import 'package:niman/src/frontmatter/edit.dart';
import 'package:niman/src/frontmatter/edit_nested.dart';
import 'package:niman/src/frontmatter/yaml_scalar.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/project_fields_reader.dart';
import 'package:niman/src/templates/directives.dart' show directivesKey;

/// Whether a field can be called [key]: a property of a note that says nothing
/// else to the app.
bool canBeFieldKey(String key) {
  final name = key.trim().toLowerCase();
  return name.isNotEmpty &&
      name != 'type' &&
      name != directivesKey &&
      !name.contains(RegExp(r'[\r\n]'));
}

/// [template] with [field] in the place of its field called [from], which it
/// may call something else, or after the others when [from] is null.
String? writeField(String template, ProjectField field, {String? from}) {
  final before = readProjectFields(template);
  final at = before.fields.indexWhere((it) => it.key == from);
  final was = at < 0 ? null : before.fields[at];
  if (!canBeFieldKey(field.key) || (from != null && was == null)) return null;
  if (before.fields.any(
    (it) => it != was && it.key.toLowerCase() == field.key.toLowerCase(),
  )) {
    return null;
  }
  var out = template;
  if (was != null && was.key != field.key) {
    out = renameFrontmatterKey(out, was.key, field.key);
  }
  out =
      _editFields(out, (fields) {
        final named = was == null
            ? setFrontmatterKey(fields, field.key, '')
            : renameFrontmatterKey(fields, was.key, field.key);
        return editFrontmatterMap(
          named,
          field.key,
          (settings) => _settings(settings, was, field),
        );
      }) ??
      '';
  if (out.isEmpty) return null;
  // The notes made from now on have the property, empty.
  if (!frontmatterEntries(out)
      .any((entry) => entry.key.toLowerCase() == field.key.toLowerCase())) {
    out = setFrontmatterKey(out, field.key, '');
  }
  return _checked(out, [
    for (final it in before.fields)
      if (it == was) field else it,
    if (was == null) field,
  ]);
}

/// [template] without its field called [key]. The property goes from the
/// template too; the notes that have it keep it.
String? removeField(String template, String key) {
  final before = readProjectFields(template).fields;
  final out = _editFields(
    template,
    (fields) => removeFrontmatterKey(fields, key),
  );
  if (out == null) return null;
  return _checked(removeFrontmatterKey(out, key), [
    for (final it in before)
      if (it.key != key) it,
  ]);
}

/// [template] with its field at [from] moved to [to], counted without it. The
/// lines of comment right over a field go with it.
String? moveField(String template, int from, int to) {
  final fields = [...readProjectFields(template).fields];
  final key = fields[from].key;
  fields.insert(to, fields.removeAt(from));
  final next = to + 1 < fields.length ? fields[to + 1].key : null;
  final out = _editFields(template, (inner) {
    final lines = inner.split('\n');
    final entries = frontmatterEntries(inner);
    int startOf(int at) {
      var start = entries[at].start;
      final least = at == 0 ? 1 : entries[at - 1].end;
      while (start > least && lines[start - 1].trimLeft().startsWith('#')) {
        start--;
      }
      return start;
    }

    final moved = entries.indexWhere((entry) => entry.key == key);
    final start = startOf(moved);
    final chunk = lines.sublist(start, entries[moved].end);
    final before = next == null
        ? entries.last.end
        : startOf(entries.indexWhere((entry) => entry.key == next));
    lines.insertAll(before, chunk);
    final gone = before <= start ? start + chunk.length : start;
    lines.removeRange(gone, gone + chunk.length);
    return lines.join('\n');
  });
  return out == null ? null : _checked(out, fields);
}

String? _editFields(String template, String? Function(String fields) edit) =>
    editFrontmatterMap(
      template,
      directivesKey,
      (niman) => editFrontmatterMap(niman, 'fields', edit),
    );

/// [out], if it declares [fields] and nothing it cannot be read to.
String? _checked(String out, List<ProjectField> fields) {
  final read = readProjectFields(out);
  if (read.error != null || read.mistakes.isNotEmpty) return null;
  if (read.fields.length != fields.length) return null;
  for (final (at, field) in fields.indexed) {
    final written = read.fields[at];
    if (written.key != field.key || !_sameSettings(written, field)) return null;
  }
  return out;
}

bool _sameSettings(ProjectField a, ProjectField b) {
  final (one, two) = (_written(a), _written(b));
  return one.keys.every((name) => one[name] == two[name]);
}

/// The settings of [field] as a template writes them; null for one it has not.
Map<String, String?> _written(ProjectField field) => {
  'label': field.label == field.key ? null : yamlString(field.label),
  'type':
      field.kind == ProjectFieldKind.text ||
          !ProjectFieldKind.named.containsValue(field.kind)
      ? null
      : field.kind.id,
  'choice': field.kind == ProjectFieldKind.choice ? _list(field.choices) : null,
  'link': field.kind == ProjectFieldKind.link ? field.linksTo ?? '' : null,
  'links': field.kind == ProjectFieldKind.links ? field.linksTo ?? '' : null,
  'show': switch (field.show.toList()) {
    [] => null,
    [final one] => yamlString(one),
    final all => _list(all),
  },
};

String _list(List<String> values) =>
    '[${values.map((value) => yamlString(value, inFlow: true)).join(', ')}]';

/// The [settings] of a field that was [was], for [field]: what is the same is
/// not touched.
String _settings(String settings, ProjectField? was, ProjectField field) {
  var out = settings;
  final before = was == null ? const <String, String?>{} : _written(was);
  _written(field).forEach((name, value) {
    if (value == before[name]) return;
    out = value == null
        ? removeFrontmatterKey(out, name)
        : setFrontmatterKey(out.isEmpty ? '---\n---\n' : out, name, value);
  });
  return out;
}

/// A template for the notes of `type:` [type], kept in [folder] of a project,
/// with no fields yet.
String newKindTemplate({required String type, required String folder}) =>
    '---\n'
    '$directivesKey:\n'
    '  folder: ${yamlDoubleQuoted('{{project}}/$folder')}\n'
    '  fields:\n'
    'type: ${yamlString(type)}\n'
    '---\n';
