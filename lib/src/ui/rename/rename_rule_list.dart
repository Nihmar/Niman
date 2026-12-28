import 'package:flutter/material.dart';
import 'package:niman/src/ui/rename/rename_editing.dart';
import 'package:niman/src/ui/rename/rename_rule_fields.dart';
import 'package:niman/src/ui/rename/rename_words.dart';
import 'package:niman/src/ui/strings.dart';

/// The rules of a rename, from the first applied to the last, and the ones
/// that can be added.
final class RenameRuleList extends StatefulWidget {
  /// The rules of [editing]; [folded] shows the settings of one at a time.
  const new({required this.editing, required this.folded, super.key});

  /// The rename.
  final RenameEditing editing;

  /// Whether a rule is a line until it is opened: a phone's room.
  final bool folded;

  @override
  State<RenameRuleList> createState() => _RenameRuleListState();
}

final class _RenameRuleListState extends State<RenameRuleList> {
  /// The rule open, when they are folded.
  int? _open;

  @override
  Widget build(BuildContext context) {
    final editing = widget.editing;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (editing.rules.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              AppStrings.renameRulesEmpty,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        for (final (index, listed) in editing.rules.indexed)
          _rule(theme, index, listed),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final rule in newRenameRules)
              ActionChip(
                key: Key('rename-add-${rule.toJson()['rule']}'),
                avatar: const Icon(Icons.add),
                label: Text(renameRuleName(rule)),
                onPressed: () => setState(() => _open = editing.add(rule)),
              ),
          ],
        ),
      ],
    );
  }

  Widget _rule(ThemeData theme, int index, ListedRule listed) {
    final editing = widget.editing;
    final rule = listed.rule;
    final name = renameRuleName(rule);
    final open = !widget.folded || _open == listed.id;
    final says = renameRuleSays(rule);
    return Card(
      key: ValueKey(listed.id),
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Checkbox(
                  key: Key('rename-rule-on-$index'),
                  semanticLabel: name,
                  value: rule.on,
                  onChanged: (on) =>
                      editing.replace(index, rule.turned(on: on ?? false)),
                ),
                Expanded(
                  child: InkWell(
                    key: Key('rename-rule-$index'),
                    onTap: widget.folded
                        ? () => setState(() => _open = open ? null : listed.id)
                        : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: theme.textTheme.titleSmall),
                          if (!open && says.isNotEmpty)
                            Text(
                              says,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (open) ...[
                  IconButton(
                    key: Key('rename-rule-up-$index'),
                    tooltip: AppStrings.homeMoveUp,
                    icon: const Icon(Icons.keyboard_arrow_up),
                    onPressed: index == 0
                        ? null
                        : () => editing.move(index, up: true),
                  ),
                  IconButton(
                    key: Key('rename-rule-down-$index'),
                    tooltip: AppStrings.homeMoveDown,
                    icon: const Icon(Icons.keyboard_arrow_down),
                    onPressed: index == editing.rules.length - 1
                        ? null
                        : () => editing.move(index, up: false),
                  ),
                  IconButton(
                    key: Key('rename-rule-remove-$index'),
                    tooltip: AppStrings.diagramBuilderRemove,
                    icon: const Icon(Icons.close),
                    onPressed: () => editing.remove(index),
                  ),
                ],
              ],
            ),
            if (open)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                child: RenameRuleFields(
                  rule: rule,
                  onChanged: (rule) => editing.replace(index, rule),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
