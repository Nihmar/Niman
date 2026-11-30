import 'package:flutter/material.dart';
import 'package:niman/src/dictionary/dictionary_entry.dart';
import 'package:niman/src/ui/strings.dart';

/// "Definition in English", under a headword the pack took from the English
/// Wiktionary because its own edition lacks it. Quiet: the senses are what
/// is being read, and the credit line stays the pack's.
final class FallbackNote extends StatelessWidget {
  /// The note for an entry; [size] is the body text's.
  const new({required this.size, super.key});

  /// The size of the body text; the note is a little smaller.
  final double size;

  /// Whether [entry] needs the note. Only English is ever a fallback, which
  /// is all the string says.
  static bool applies(DictionaryEntry entry) =>
      entry.isFallback && entry.definitions == 'en';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      AppStrings.lookUpDefinitionEnglish,
      key: const Key('lookup-fallback'),
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontStyle: FontStyle.italic,
        fontSize: size - 2,
      ),
    );
  }
}
