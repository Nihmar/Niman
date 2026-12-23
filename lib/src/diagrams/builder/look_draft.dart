/// The statements that give a flowchart's steps and groups their looks
/// (#1584): `classDef`, `class` and `style`, as they are written.
library;

import 'package:flutter/foundation.dart';

/// One look statement.
@immutable
sealed class LookDraft {
  const new({this.leading = false, this.kept = const []});

  /// Whether it is written before the first step: where the reader found
  /// it, or after everything else.
  final bool leading;

  /// The lines kept as written after it.
  final List<String> kept;

  /// This statement with [kept] after it.
  LookDraft withKept(List<String> kept);

  /// The statement as Mermaid writes it.
  String get text;

  @override
  bool operator ==(Object other) =>
      other is LookDraft &&
      other.text == text &&
      other.leading == leading &&
      listEquals(other.kept, kept);

  @override
  int get hashCode => Object.hash(text, leading, Object.hashAll(kept));

  @override
  String toString() => 'LookDraft($text)';
}

/// `classDef <names> <look>`: what a class looks like.
final class ClassDefDraft extends LookDraft {
  /// Gives the classes [names] the [look].
  const new(this.names, this.look, {super.leading, super.kept});

  /// The classes it defines.
  final List<String> names;

  /// The properties, as written.
  final String look;

  @override
  String get text => 'classDef ${names.join(',')} $look';

  @override
  ClassDefDraft withKept(List<String> kept) =>
      ClassDefDraft(names, look, leading: leading, kept: kept);
}

/// `class <ids> <classes>`: which classes steps and groups have.
final class ClassUseDraft extends LookDraft {
  /// Gives [ids] the [classes].
  const new(this.ids, this.classes, {super.leading, super.kept});

  /// The steps and groups it names.
  final List<String> ids;

  /// The classes it gives them.
  final List<String> classes;

  @override
  String get text => 'class ${ids.join(',')} ${classes.join(',')}';

  @override
  ClassUseDraft withKept(List<String> kept) => withIds(ids, kept: kept);

  /// This statement naming [ids].
  ClassUseDraft withIds(List<String> ids, {List<String>? kept}) =>
      ClassUseDraft(ids, classes, leading: leading, kept: kept ?? this.kept);
}

/// `style <id> <look>`: what one step or group looks like.
final class StyleDraft extends LookDraft {
  /// Gives [id] the [look].
  const new(this.id, this.look, {super.leading, super.kept});

  /// The step or group.
  final String id;

  /// The properties, as written.
  final String look;

  @override
  String get text => 'style $id $look';

  @override
  StyleDraft withKept(List<String> kept) => withLook(look, kept: kept);

  /// This statement giving [look].
  StyleDraft withLook(String look, {List<String>? kept}) =>
      StyleDraft(id, look, leading: leading, kept: kept ?? this.kept);
}
