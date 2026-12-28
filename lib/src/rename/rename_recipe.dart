/// Rules kept together under a name, to be used again.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/core/settings/json_equality.dart';
import 'package:niman/src/rename/rename_rule.dart';

/// The rules there are to start from.
enum BuiltInRecipe {
  /// The date first, then the words: a folder of minutes.
  dateFirst([CleanRule(), DateRule(), CaseRule(RenameCase.sentence)]),

  /// Numbered as they are listed.
  numbered([CleanRule(), NumberRule()]),

  /// Who wrote it, then the name.
  authorFirst([
    CleanRule(),
    CaseRule(RenameCase.sentence),
    TemplateRule('{author} - {name}'),
  ]),

  /// No rule.
  empty([]);

  new(this.rules);

  /// Its rules.
  final List<RenameRule> rules;
}

/// A recipe of the user's, kept in the library's `.niman/settings.json`
/// (`renameRecipes`).
@immutable
final class RenameRecipe {
  /// [rules] under [name].
  const new(this.name, this.rules) : _raw = null;

  const new _unknown(this.name, this._raw) : rules = const [];

  /// What it is called.
  final String name;

  /// Its rules, from the first.
  final List<RenameRule> rules;

  /// The entry as it was read, for a recipe with a rule this version does not
  /// know: it is written back as it was and never used, because without that
  /// rule it would give other names than it was made for.
  final Map<Object?, Object?>? _raw;

  /// Whether this version knows all its rules.
  bool get isKnown => _raw == null;

  /// The recipes in [raw], the settings' list.
  static List<RenameRecipe> listFrom(Object? raw) => [
    if (raw is List<Object?>)
      for (final entry in raw)
        if (entry
            case {'name': final String name, 'rules': final List<Object?> rules}
            when name.trim().isNotEmpty)
          if (rules.map(RenameRule.fromJson).toList() case final read
              when !read.contains(null))
            RenameRecipe(name.trim(), read.nonNulls.toList())
          else
            RenameRecipe._unknown(name.trim(), entry),
  ];

  /// As the settings keep it.
  Map<String, Object?> toJson() =>
      _raw?.cast<String, Object?>() ??
      {
        'name': name,
        'rules': [for (final rule in rules) rule.toJson()],
      };

  @override
  bool operator ==(Object other) =>
      other is RenameRecipe && jsonDeepEquals(toJson(), other.toJson());

  @override
  int get hashCode => jsonStableHash(toJson());
}
