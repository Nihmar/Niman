/// What the app's own type has and the library's copy of it has not (#1601):
/// a type is copied once, and one copied by an earlier version stays without
/// what came later until it is asked for.
library;

import 'package:niman/src/core/files.dart';
import 'package:niman/src/frontmatter/parser.dart' show frontmatterTypeOf;
import 'package:niman/src/library/session.dart';
import 'package:niman/src/projects/built_in_types.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/project_fields_reader.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/type_edits.dart';

/// One thing to add: a whole kind of note, or a field to one.
final class TypeAddition {
  /// The kind of note [name], made with [text].
  const new kind({required this.name, required String this.text})
    : template = null,
      field = null;

  /// [field] of the kind of note [template] makes: a new one, or the one it
  /// has, showing in more places.
  const new field({
    required this.name,
    required ProjectTemplate this.template,
    required ProjectField this.field,
  }) : text = null;

  /// What the kind of note is called.
  final String name;

  /// The template to make; null when there is one.
  final String? text;

  /// The template of the library that lacks [field].
  final ProjectTemplate? template;

  /// The field, as it is to be.
  final ProjectField? field;
}

/// What the type of the app called [type] has over [own], the library's
/// templates of it. Nothing for a type of the user's own, for one the library
/// has not copied, and for a template that cannot be read.
List<TypeAddition> typeAdditions(String type, List<ProjectTemplate> own) {
  final builtIn = builtInType(type);
  if (builtIn == null || own.isEmpty) return const [];
  final out = <TypeAddition>[];
  for (final MapEntry(key: name, value: text) in builtIn.templates().entries) {
    final kind = frontmatterTypeOf(text)?.toLowerCase();
    final theirs = own.where((it) => it.type == kind).firstOrNull;
    if (theirs == null) {
      out.add(TypeAddition.kind(name: name, text: text));
      continue;
    }
    final declared = theirs.declaration;
    if (declared.error != null || declared.mistakes.isNotEmpty) continue;
    for (final field in readProjectFields(text).fields) {
      final has = declared.fields
          .where((it) => it.key.toLowerCase() == field.key.toLowerCase())
          .firstOrNull;
      if (has != null && has.show.containsAll(field.show)) continue;
      out.add(
        TypeAddition.field(
          name: name,
          template: theirs,
          field: has == null
              ? field
              : ProjectField(
                  key: has.key,
                  label: has.label,
                  kind: has.kind,
                  choices: has.choices,
                  linksTo: has.linksTo,
                  show: {...has.show, ...field.show},
                ),
        ),
      );
    }
  }
  return out;
}

/// [text], the template of the additions [added], with their fields.
String? withAddedFields(String text, Iterable<TypeAddition> added) {
  String? out = text;
  for (final TypeAddition(:field) in added) {
    if (out == null || field == null) return out;
    final has = readProjectFields(out).fields.any((it) => it.key == field.key);
    out = writeField(out, field, from: has ? field.key : null);
  }
  return out;
}

/// Makes the templates of the kinds among [added], beside [own].
Future<void> addKinds(
  LibrarySession session,
  List<ProjectTemplate> own,
  Iterable<TypeAddition> added,
) async {
  for (final TypeAddition(:name, :text) in added) {
    if (text == null) continue;
    final _ = await session.ops?.createNote(
      parentPath: parentOf(own.first.path),
      name: name,
      content: text,
    );
  }
}
