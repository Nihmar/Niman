/// The spelling pane's choice of the language a note is checked in (#1470).
library;

import 'package:flutter/material.dart';
import 'package:niman/src/spellcheck/spell_language.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/strings.dart';

/// What the spelling pane knows of the open note's language and does about
/// it: the `lang:` the note says it has, the languages the machine has a
/// dictionary for, and the choice of one — which writes `lang:` into the
/// note's properties.
final class SpellLanguageChoice {
  /// A choice over [current], [choices] and [choose].
  const new({
    required this.current,
    required this.choices,
    required this.choose,
  });

  /// The note's `lang:` as it is written, or null when it has none.
  final String? current;

  /// The languages the machine has a dictionary for, as tags.
  final Future<List<String>> Function() choices;

  /// Writes `tag` as the note's `lang:`, or takes it out when it is null.
  final void Function(String? tag) choose;
}

/// The pane's row for a [SpellLanguageChoice]: a label and a menu of the
/// languages, the library's own the first of them.
final class SpellLanguageRow extends StatefulWidget {
  /// The row over [choice]; `missing` says the note's language has no
  /// dictionary here.
  const new({required this.choice, required this.missing, super.key});

  /// What the row offers.
  final SpellLanguageChoice choice;

  /// Whether the note's language has no dictionary on this machine.
  final bool missing;

  @override
  State<SpellLanguageRow> createState() => _SpellLanguageRowState();
}

final class _SpellLanguageRowState extends State<SpellLanguageRow> {
  /// The languages the machine has, asked once: the search lists every
  /// dictionary folder.
  late final Future<List<String>> _choices = widget.choice.choices();

  @override
  Widget build(BuildContext context) {
    final choice = widget.choice;
    final missing = widget.missing;
    final theme = Theme.of(context);
    final current = choice.current == null
        ? null
        : languageTag(choice.current!) ?? choice.current;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 8, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppStrings.spellLanguageLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              // Loose: in the narrowest dock the choice gives up width and
              // shortens its name rather than pushing the row past the pane.
              Flexible(
                child: FutureBuilder<List<String>>(
                  future: _choices,
                  builder: (context, snapshot) {
                    final tags = <String>{...?snapshot.data, ?current}.toList()
                      ..sort();
                    return MenuChoiceButton<String?>(
                      key: const Key('spell-language'),
                      value: current,
                      onChanged: choice.choose,
                      options: [
                        (null, AppStrings.spellLanguageAuto),
                        for (final tag in tags) (tag, tag),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
          if (missing)
            Text(
              AppStrings.spellLanguageMissing,
              key: const Key('spell-language-missing'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
        ],
      ),
    );
  }
}
