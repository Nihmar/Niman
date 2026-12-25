/// The fields a template declares, read off its `niman:` block (#1589).
///
/// ```yaml
/// niman:
///   fields:
///     role:
///       label: Role
///       choice: [protagonist, ally, antagonist]
///     born:
///       type: story-date
///     home:
///       link: place
///     wants:
/// ```
///
/// One reading for the sheet of a note and for the template checker, so what
/// the checker marks is what the sheet cannot use.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/templates/directives.dart' show directivesKey;
import 'package:yaml/yaml.dart';

/// What is wrong with a declaration.
enum ProjectFieldProblem {
  /// `fields:`, or one of them, is not a set of settings: the key written.
  notSettings,

  /// `type:` is no kind of field: the kind written.
  unknownKind,

  /// A setting this build does not read: the setting written.
  unknownSetting,

  /// `choice:` is not a list of values: the field.
  choiceNotAList,
}

/// One mistake in the declaration, from [offset] of the template to [end].
@immutable
final class ProjectFieldMistake {
  /// Creates a mistake.
  const new(this.problem, this.written, {required this.offset, this.end = 0});

  /// What is wrong.
  final ProjectFieldProblem problem;

  /// The template's own text the problem names.
  final String written;

  /// Where the text at fault starts in the template.
  final int offset;

  /// Where it ends.
  final int end;
}

/// What a template declares.
@immutable
final class ProjectFieldDeclaration {
  /// Creates a declaration.
  const new({
    this.type,
    this.fields = const [],
    this.mistakes = const [],
    this.error,
  });

  /// The `type:` of the notes the template makes, lowercased; null for none.
  final String? type;

  /// The fields, in the order they are written: the order of the sheet.
  final List<ProjectField> fields;

  /// What could not be read. The fields it is about are left out.
  final List<ProjectFieldMistake> mistakes;

  /// Why the frontmatter does not parse, when it does not.
  final String? error;

  /// Whether a sheet can be drawn from it: something is declared, and nothing
  /// of it is in doubt.
  bool get usable => fields.isNotEmpty && mistakes.isEmpty && error == null;
}

/// The settings a field can have.
const Set<String> projectFieldSettings = {
  'label',
  'type',
  'choice',
  'link',
  'links',
  'show',
};

/// What the template [source] declares.
ProjectFieldDeclaration readProjectFields(String source) {
  final block = frontmatterBlock(source);
  if (block == null) return const ProjectFieldDeclaration();
  final (:frontmatter, :document) = readFrontmatterBlock(block.text);
  if (frontmatter.error case final error?) {
    return ProjectFieldDeclaration(error: error);
  }
  final type = frontmatter.type?.trim().toLowerCase();
  final declared = _childOf(_childOf(document, directivesKey), 'fields');
  if (declared == null || _isEmpty(declared)) {
    return ProjectFieldDeclaration(type: type);
  }
  final reader = _Reader(source.indexOf('\n') + 1);
  final fields = reader.fieldsOf(declared);
  return ProjectFieldDeclaration(
    type: type,
    fields: fields,
    mistakes: reader.mistakes,
  );
}

YamlNode? _childOf(YamlNode? node, String key) {
  if (node is! YamlMap) return null;
  for (final MapEntry(key: name, value: child) in node.nodes.entries) {
    if (_textOf(name).toLowerCase() == key) return child;
  }
  return null;
}

bool _isEmpty(YamlNode node) => node is YamlScalar && node.value == null;

/// A key or a scalar as text.
String _textOf(Object? node) =>
    '${node is YamlNode ? node.value : node}'.trim();

/// Reads the settings, keeping what it cannot read.
final class _Reader {
  new(this._offset);

  /// Where the YAML starts in the template.
  final int _offset;

  final List<ProjectFieldMistake> mistakes = [];

  void _mistake(ProjectFieldProblem problem, String written, Object? at) {
    final span = at is YamlNode ? at.span : null;
    mistakes.add(
      ProjectFieldMistake(
        problem,
        written,
        offset: _offset + (span?.start.offset ?? 0),
        end: _offset + (span?.end.offset ?? 0),
      ),
    );
  }

  List<ProjectField> fieldsOf(YamlNode declared) {
    if (declared is! YamlMap) {
      _mistake(ProjectFieldProblem.notSettings, 'fields', declared);
      return const [];
    }
    return [
      for (final MapEntry(key: name, value: settings) in declared.nodes.entries)
        ?_fieldOf(name, settings),
    ];
  }

  ProjectField? _fieldOf(Object? name, YamlNode settings) {
    final key = _textOf(name);
    // `wants:` alone is a line of text called by its key.
    if (_isEmpty(settings)) return ProjectField(key: key, label: key);
    if (settings is! YamlMap) {
      _mistake(ProjectFieldProblem.notSettings, key, name);
      return null;
    }
    final before = mistakes.length;
    var label = key;
    var kind = ProjectFieldKind.text;
    var choices = const <String>[];
    String? linksTo;
    var show = const <String>{};
    for (final MapEntry(key: written, value: node) in settings.nodes.entries) {
      final setting = _textOf(written).toLowerCase();
      if (!projectFieldSettings.contains(setting)) {
        _mistake(ProjectFieldProblem.unknownSetting, _textOf(written), written);
        continue;
      }
      if (_isEmpty(node) && setting != 'link' && setting != 'links') continue;
      switch (setting) {
        case 'label':
          label = _textOf(node);
        case 'type':
          final named = ProjectFieldKind.named[_textOf(node).toLowerCase()];
          if (named == null) {
            _mistake(ProjectFieldProblem.unknownKind, _textOf(node), node);
          } else {
            kind = named;
          }
        case 'choice':
          choices = _listOf(node);
          if (node is! YamlList || choices.isEmpty) {
            _mistake(ProjectFieldProblem.choiceNotAList, key, node);
          }
          kind = ProjectFieldKind.choice;
        case 'link' || 'links':
          kind = setting == 'link'
              ? ProjectFieldKind.link
              : ProjectFieldKind.links;
          linksTo = _isEmpty(node) ? null : _textOf(node).toLowerCase();
        case 'show':
          show = {for (final place in _listOf(node)) place.toLowerCase()};
      }
    }
    if (mistakes.length > before) return null;
    return ProjectField(
      key: key,
      label: label,
      kind: kind,
      choices: choices,
      linksTo: linksTo,
      show: show,
    );
  }

  /// The values of a list, or the one a scalar is.
  static List<String> _listOf(YamlNode node) => switch (node) {
    YamlList(:final nodes) => [
      for (final item in nodes)
        if (item is YamlScalar && item.value != null) _textOf(item),
    ],
    _ => [_textOf(node)],
  };
}
