import 'package:flutter/material.dart';
import 'package:niman/src/ui/selection_bar/other_apps_page.dart';
import 'package:niman/src/ui/selection_bar/selection_command.dart';
import 'package:niman/src/ui/selection_bar/selection_offer.dart';
import 'package:niman/src/ui/selection_bar/text_app.dart';
import 'package:niman/src/ui/selection_bar/text_app_icon.dart';
import 'package:niman/src/ui/selection_bar/text_apps.dart';
import 'package:niman/src/ui/strings.dart';

/// What the *More* sheet was closed with.
sealed class SelectionMoreChoice {
  const new();
}

/// A command of the selection.
final class SelectionMoreCommand extends SelectionMoreChoice {
  /// [command] was chosen.
  const new(this.command);

  /// The command.
  final SelectionCommand command;
}

/// An app to hand the selection to.
final class SelectionMoreApp extends SelectionMoreChoice {
  /// [app] was chosen.
  const new(this.app);

  /// The app.
  final TextApp app;
}

/// Opens the sheet of what [offer] has beyond the bar, for the selected
/// [text]: its other commands, then the [apps] of Android or what iOS does
/// with a text. Answers what was chosen, null for nothing.
///
/// The keyboard's focus stays on the page: taken by the sheet, the text's
/// selection would be dropped under it.
Future<SelectionMoreChoice?> showSelectionMoreSheet(
  BuildContext context, {
  required SelectionOffer offer,
  required String text,
  TextApps? apps,
}) => showModalBottomSheet<SelectionMoreChoice>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  requestFocus: false,
  builder: (context) =>
      SelectionMoreSheet(offer: offer, text: text, apps: apps),
);

/// The *More* sheet, and *Other apps* as a page of it.
final class SelectionMoreSheet extends StatefulWidget {
  /// The sheet of [offer] for [text], with [apps] where the system has some.
  const new({required this.offer, required this.text, this.apps, super.key});

  /// What the surface offers.
  final SelectionOffer offer;

  /// The text selected.
  final String text;

  /// The apps that take it.
  final TextApps? apps;

  @override
  State<SelectionMoreSheet> createState() => _SelectionMoreSheetState();
}

final class _SelectionMoreSheetState extends State<SelectionMoreSheet> {
  bool _otherApps = false;

  void _choose(SelectionMoreChoice choice) => Navigator.pop(context, choice);

  void _back() => setState(() => _otherApps = false);

  @override
  Widget build(BuildContext context) {
    final apps = widget.apps;
    return PopScope(
      canPop: !_otherApps,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _back();
      },
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.75,
          ),
          child: _otherApps && apps != null
              ? OtherAppsPage(
                  apps: apps,
                  onBack: _back,
                  onChosen: (app) => _choose(SelectionMoreApp(app)),
                )
              : _more(context, apps),
        ),
      ),
    );
  }

  Widget _more(BuildContext context, TextApps? apps) {
    final theme = Theme.of(context);
    final system = widget.offer.at(SelectionPlace.system);
    final any = apps != null && apps.apps.isNotEmpty;
    return SingleChildScrollView(
      key: const Key('selection-more'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              '“${_line(widget.text)}”',
              key: const Key('selection-more-quote'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final command in widget.offer.at(SelectionPlace.more))
            _command(command),
          if (any || system.isNotEmpty)
            Divider(
              indent: 16,
              endIndent: 16,
              color: theme.colorScheme.outlineVariant,
            ),
          for (final command in system) _command(command),
          if (any) ...[
            for (final app in apps.pinned)
              ListTile(
                key: Key('selection-app-${app.id}'),
                leading: TextAppIcon(app: app, size: 24),
                title: Text(app.name),
                onTap: () => _choose(SelectionMoreApp(app)),
              ),
            ListTile(
              key: const Key('selection-other-apps'),
              leading: const Icon(Icons.apps),
              title: Text(AppStrings.otherApps),
              subtitle: Text(AppStrings.otherAppsCount(apps.apps.length)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => setState(() => _otherApps = true),
            ),
          ],
        ],
      ),
    );
  }

  Widget _command(SelectionCommand command) => ListTile(
    key: Key('selection-more-${command.kind.name}'),
    leading: Icon(command.kind.icon),
    title: Text(command.label),
    onTap: () => _choose(SelectionMoreCommand(command)),
  );

  /// The start of [text] on one line: as much as a line could show, a whole
  /// book's text not gone through for it.
  static String _line(String text) {
    final start = text.length > 400 ? text.substring(0, 400) : text;
    return start.trim().replaceAll(RegExp(r'\s+'), ' ');
  }
}
