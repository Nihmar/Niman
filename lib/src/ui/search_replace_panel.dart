import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/search/replace.dart';
import 'package:niman/src/search/search_repo.dart' show ContainsProgress;
import 'package:niman/src/ui/app_switch.dart';
import 'package:niman/src/ui/search_replace_flow.dart';
import 'package:niman/src/ui/search_scan_bar.dart';
import 'package:niman/src/ui/strings.dart';

/// The inline replace panel under the query box (T-M3-10): replacement
/// text, the case and regular-expression toggles, the scope/occurrence
/// summary, and the confirm action.
///
/// The state is the [flow]'s; the panel draws it.
final class SearchReplacePanel extends StatelessWidget {
  /// Creates the panel for replacing [term] as [flow] says.
  const new({required this.flow, required this.term, super.key});

  /// The mode's state: the replacement field, the toggles, the preview.
  final SearchReplaceFlow flow;

  /// The term being replaced, the replacement field's hint.
  final String term;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final only = flow.onlyPath;
    final notes = flow.preview;
    final busy = flow.busy;
    final error = flow.regex ? flow.problem : null;
    final occurrences = notes.fold<int>(
      0,
      (sum, note) => sum + note.occurrences,
    );
    final hasMatches = notes.isNotEmpty;
    final noteCount = notes.length;
    final capped = flow.capped;
    final String scope;
    if (only != null) {
      scope = AppStrings.replaceScopeNote(only);
    } else if (noteCount == 0) {
      scope = AppStrings.replaceScopeWholeLibrary;
    } else if (capped) {
      scope = AppStrings.replaceScopeCapped(noteCount);
    } else {
      scope = AppStrings.replaceScopeNotes(noteCount);
    }
    final confirmLabel = only != null
        ? AppStrings.replaceInThisNote
        : '${AppStrings.replaceConfirm} '
              '(${hasMatches ? '$occurrences${capped ? '+' : ''}' : '…'})';
    final scan = flow.scanning;
    final running = flow.progress;
    return Container(
      key: const Key('replace-panel'),
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.find_replace,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  key: const Key('replace-with'),
                  controller: flow.replacement,
                  decoration: InputDecoration(
                    labelText: AppStrings.replaceWithLabel,
                    hintText: term,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              IconButton(
                key: const Key('replace-close'),
                tooltip: AppStrings.replaceCancel,
                icon: const Icon(Icons.close),
                onPressed: flow.leave,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      AppStrings.replaceCaseSensitive,
                      style: theme.textTheme.bodySmall,
                    ),
                    AppSwitch(
                      key: const Key('replace-case'),
                      value: flow.caseSensitive,
                      onChanged: (value) =>
                          unawaited(flow.setCaseSensitive(value: value)),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      AppStrings.editorFindRegexTooltip,
                      style: theme.textTheme.bodySmall,
                    ),
                    AppSwitch(
                      key: const Key('replace-regex'),
                      value: flow.regex,
                      onChanged: (value) =>
                          unawaited(flow.setRegex(value: value)),
                    ),
                  ],
                ),
              ),
              if (busy)
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              FilledButton(
                key: const Key('replace-confirm'),
                onPressed: busy || !hasMatches ? null : flow.run,
                child: Text(confirmLabel),
              ),
            ],
          ),
          Text(
            error ?? '$scope — ${_hint(flow.mode)}',
            key: const Key('replace-hint'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: error == null
                  ? theme.colorScheme.onSurfaceVariant
                  : theme.colorScheme.error,
            ),
          ),
          // The preview is being read: how far, and the way to stop it.
          if (scan != null)
            SearchScanBar(
              scan: ContainsProgress(
                hits: const [],
                scanned: scan.scanned,
                total: scan.total,
              ),
              onStop: flow.stopScan,
            ),
          // The replace is going through the notes.
          if (running != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: LinearProgressIndicator(
                key: const Key('replace-progress'),
                value: running.total > 0 ? running.done / running.total : null,
                minHeight: 2,
              ),
            ),
        ],
      ),
    );
  }

  /// What the mode replaces, said under the panel.
  static String _hint(ReplaceMode mode) => switch (mode) {
    ReplaceMode.words => AppStrings.replaceWholeWordsHint,
    ReplaceMode.contains => AppStrings.replaceContainsHint,
    ReplaceMode.regex => AppStrings.replaceRegexHint,
  };
}
