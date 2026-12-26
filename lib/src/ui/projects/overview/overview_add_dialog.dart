import 'package:flutter/material.dart';
import 'package:niman/src/projects/overview_blocks.dart';
import 'package:niman/src/projects/overview_panels.dart';
import 'package:niman/src/ui/strings.dart';

/// What to put in an Overview: a panel that is ready, or one to make, a view or
/// a text.
sealed class OverviewAddition {
  const new();
}

/// A panel as it is.
final class AddReadyPanel extends OverviewAddition {
  /// Adds [panel].
  const new(this.panel);

  /// The panel.
  final OverviewPanel panel;
}

/// A view made in its editor.
final class AddOwnView extends OverviewAddition {
  /// Asks for the view.
  const new();
}

/// A text to be written.
final class AddOwnText extends OverviewAddition {
  /// Asks for the text.
  const new();
}

/// Asks what to add to an Overview that has [panels]: one of [ready], the notes
/// of one of [kinds], or one made from nothing. Null when it is given up.
Future<OverviewAddition?> showOverviewAdd(
  BuildContext context, {
  required List<OverviewPanel> panels,
  required List<ReadyPanel> ready,
  required List<ReadyPanel> kinds,
}) => showDialog<OverviewAddition>(
  context: context,
  builder: (context) {
    final theme = Theme.of(context);
    // The same thing at another width, or under another title, is there.
    String asks(OverviewPanel panel) =>
        panel.sized(half: false).fence?.body ?? '';
    final there = {
      for (final panel in panels)
        if (panel.fence != null) '${panel.fence!.language} ${asks(panel)}',
    };
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
      child: Semantics(
        header: true,
        child: Text(text, style: theme.textTheme.titleSmall),
      ),
    );
    Widget choice(
      String id,
      IconData icon,
      String name,
      OverviewAddition addition, {
      bool has = false,
    }) => ListTile(
      key: Key('panel-add-$id'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      leading: Icon(icon),
      title: Text(name),
      subtitle: has ? Text(AppStrings.overviewPresent) : null,
      onTap: () => Navigator.pop(context, addition),
    );
    Widget choiceOf(ReadyPanel it, String id, IconData icon) => choice(
      id,
      icon,
      it.name,
      AddReadyPanel(it.panel),
      has: there.contains('${it.panel.fence!.language} ${asks(it.panel)}'),
    );
    return AlertDialog(
      key: const Key('panel-add-dialog'),
      title: Text(AppStrings.overviewAddPanel),
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      scrollable: true,
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            heading(AppStrings.viewParts),
            for (final (at, it) in ready.indexed)
              choiceOf(it, '$at', Icons.dashboard_outlined),
            if (kinds.isNotEmpty) ...[
              heading(AppStrings.overviewFromNotes),
              for (final it in kinds)
                choiceOf(
                  it,
                  it.panel.view!.find.replaceFirst('type:', ''),
                  Icons.table_rows_outlined,
                ),
            ],
            heading(AppStrings.overviewFromScratch),
            choice(
              'view',
              Icons.dataset_outlined,
              AppStrings.overviewOwnView,
              const AddOwnView(),
            ),
            choice(
              'text',
              Icons.notes_outlined,
              AppStrings.overviewOwnText,
              const AddOwnText(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.actionCancel),
        ),
      ],
    );
  },
);
