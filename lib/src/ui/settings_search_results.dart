import 'package:flutter/material.dart';
import 'package:niman/src/ui/settings_search_entry.dart';
import 'package:niman/src/ui/strings.dart';

/// What the settings search found, ready to be listed: an answer, its value
/// as it is now, and the keyword that found it when its title does not say.
typedef SettingsSearchResult = ({
  SettingsSearchEntry entry,
  String? value,
  String? reason,
});

/// The results of the settings search (issue #104): each with where it is and
/// its current value, opening its place.
final class SettingsSearchResults extends StatelessWidget {
  /// Lists [results], opened by [onOpen].
  const new({
    required this.results,
    required this.elsewhere,
    required this.onOpen,
    super.key,
  });

  /// What was found, best first.
  final List<SettingsSearchResult> results;

  /// The ways on when nothing was found.
  final List<SettingsSearchResult> elsewhere;

  /// Opens the place of an answer.
  final ValueChanged<SettingsSearchEntry> onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nothing = results.isEmpty;
    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text(
            key: const Key('settings-search-count'),
            nothing
                ? AppStrings.settingsSearchNothing
                : AppStrings.settingsSearchResults(results.length),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        for (final result in nothing ? elsewhere : results)
          _ResultTile(result: result, onOpen: onOpen),
      ],
    );
  }
}

/// One answer: its title, and under it where it is, what found it and its
/// value — under the title and not beside it, where a long value would leave
/// the title no room.
final class _ResultTile extends StatelessWidget {
  new({required this.result, required this.onOpen})
    : super(
        key: Key(
          'settings-search-${(result.entry.rowKey as ValueKey<String>).value}',
        ),
      );

  final SettingsSearchResult result;
  final ValueChanged<SettingsSearchEntry> onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (:entry, :value, :reason) = result;
    final note = entry.disabledNote;
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final size = style?.fontSize ?? 12;
    final scale = MediaQuery.textScalerOf(context).scale(size) / size;
    return ListTile(
      enabled: note == null,
      leading: Icon(
        entry.icon(),
        color: note == null ? theme.colorScheme.primary : null,
      ),
      title: Text(entry.title),
      subtitle: Text.rich(
        TextSpan(
          text: entry.place,
          children: [
            if (reason != null) ...[
              const TextSpan(text: ' · '),
              TextSpan(
                text: reason,
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            for (final part in [?value, ?note]) TextSpan(text: ' · $part'),
          ],
        ),
        style: style,
        // Two lines' worth of text, in as many lines as the text size makes
        // of it: a long path is cut, its size is not what cuts it.
        maxLines: (2 * scale).ceil(),
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => onOpen(entry),
    );
  }
}
