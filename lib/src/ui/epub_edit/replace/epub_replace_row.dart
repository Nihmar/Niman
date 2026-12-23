/// One hit of a replace in the whole book (#1537): its tick, its chapter and
/// the words around it, the ones that go struck through and the ones that come
/// underlined. A hit that cannot be edited is greyed, with a lock and why.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/epub_edit/epub_change_styles.dart';
import 'package:niman/src/ui/epub_find_results.dart';
import 'package:niman/src/ui/strings.dart';

/// The row of a hit.
final class EpubReplaceRow extends StatelessWidget {
  /// The hit in [snippet], of the chapter [chapter], to become [replacement].
  const new({
    required this.chapter,
    required this.snippet,
    required this.replacement,
    required this.chosen,
    this.locked,
    this.onChanged,
    super.key,
  });

  /// The chapter's title.
  final String chapter;

  /// The hit and the words around it.
  final EpubFindSnippet snippet;

  /// What takes its place.
  final String replacement;

  /// Whether it is ticked.
  final bool chosen;

  /// Why it cannot be replaced; null when it can.
  final String? locked;

  /// Ticks it or leaves it out; null when it cannot be.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final toggle = change == null ? null : () => change(!chosen);
    return Semantics(
      container: true,
      checked: chosen,
      enabled: toggle != null,
      label: _spoken,
      onTap: toggle,
      excludeSemantics: true,
      child: InkWell(
        onTap: toggle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The row is what is pressed and what takes the keyboard.
              ExcludeFocus(
                child: Checkbox(
                  value: chosen,
                  onChanged: change == null ? null : (on) => change(on!),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(child: _words(context)),
            ],
          ),
        ),
      ),
    );
  }

  String get _spoken => [
    chapter,
    '${snippet.before}${snippet.match}${snippet.after}',
    locked ?? AppStrings.epubReplaceRow(snippet.match, replacement),
  ].join('\n');

  Widget _words(BuildContext context) {
    final theme = Theme.of(context);
    final quiet = theme.colorScheme.onSurfaceVariant;
    final small = theme.textTheme.labelMedium?.copyWith(color: quiet);
    final reason = locked;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(chapter, style: small),
        const SizedBox(height: 2),
        Text.rich(
          TextSpan(
            style: theme.textTheme.bodyMedium?.copyWith(
              color: reason == null ? null : quiet,
            ),
            children: [
              TextSpan(text: snippet.before),
              if (reason != null)
                TextSpan(
                  text: snippet.match,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                )
              else ...[
                TextSpan(
                  text: snippet.match,
                  style: removedWordsStyle(context),
                ),
                if (replacement.isNotEmpty) ...[
                  // Apart, so that the two words are not read as one.
                  const TextSpan(text: '\u200A'),
                  TextSpan(text: replacement, style: addedWordsStyle(context)),
                ],
              ],
              TextSpan(text: snippet.after),
            ],
          ),
        ),
        if (reason != null) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.lock_outline, size: 14, color: quiet),
              const SizedBox(width: 4),
              Expanded(child: Text(reason, style: small)),
            ],
          ),
        ],
      ],
    );
  }
}
