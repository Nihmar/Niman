import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// What the templates of a project say of the fields of its notes.
final class ViewFields {
  /// Those of the kinds [query] asks for come first.
  factory(List<ProjectTemplate> templates, SearchQuery query) {
    final asked = {
      for (final filter in query.filters)
        if (filter.key == 'type' && !filter.negated) filter.value.toLowerCase(),
    };
    return ViewFields.ofKinds(templates, asked);
  }

  /// Those of the kinds [asked], each a `type:` lowercased, come first.
  new ofKinds(List<ProjectTemplate> templates, Set<String> asked)
    : _templates = [
        for (final it in templates)
          if (asked.contains(it.type)) it,
        for (final it in templates)
          if (!asked.contains(it.type)) it,
      ];

  final List<ProjectTemplate> _templates;

  /// The property of every field, as written.
  Iterable<String> get keys => {
    for (final template in _templates)
      for (final field in template.declaration.fields) field.key,
  };

  /// The field called [key], lowercased.
  ProjectField? of(String key) {
    for (final template in _templates) {
      for (final field in template.declaration.fields) {
        if (field.key.toLowerCase() == key) return field;
      }
    }
    return null;
  }

  /// What the notes of `type:` [type] are called.
  String kind(String type) {
    for (final template in _templates) {
      if (template.type == type.toLowerCase()) {
        return p.posix.basenameWithoutExtension(template.path);
      }
    }
    return type;
  }

  /// What the field [name] is called.
  String label(String name) => switch (name.toLowerCase()) {
    'title' => AppStrings.shelfSortTitle,
    'words' => AppStrings.manuscriptWords,
    'modified' => AppStrings.sortLastModified,
    'created' => AppStrings.sortDateCreated,
    'chapter' when of('chapter') == null => AppStrings.manuscriptChapter,
    'scenes' when of('scenes') == null => AppStrings.novelScenes,
    'text' when of('text') == null => AppStrings.whiteboardKindText,
    final key => of(key)?.label ?? name,
  };

  /// What the field [key] is picked from; none for one that is not a choice.
  List<String> choicesOf(String key) => of(key)?.choices ?? const [];
}
