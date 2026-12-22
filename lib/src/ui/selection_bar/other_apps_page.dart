import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/selection_bar/text_app.dart';
import 'package:niman/src/ui/selection_bar/text_app_icon.dart';
import 'package:niman/src/ui/selection_bar/text_apps.dart';
import 'package:niman/src/ui/strings.dart';

/// *Other apps*, the second page of the selection's *More* sheet: every app
/// that takes a text, the pinned ones first, each with the pin that puts it
/// on the first page.
final class OtherAppsPage extends StatefulWidget {
  /// The page of [apps]; [onChosen] is told the one tapped, [onBack] the way
  /// back to *More*.
  const new({
    required this.apps,
    required this.onChosen,
    required this.onBack,
    super.key,
  });

  /// The apps.
  final TextApps apps;

  /// Told the app tapped.
  final ValueChanged<TextApp> onChosen;

  /// Goes back to *More*.
  final VoidCallback onBack;

  @override
  State<OtherAppsPage> createState() => _OtherAppsPageState();
}

final class _OtherAppsPageState extends State<OtherAppsPage> {
  /// The two groups as the page opened: a pin says at once that it is on,
  /// and its row joins the others the next time, not from under the thumb.
  late final List<TextApp> _pinned = widget.apps.pinned;
  late final List<TextApp> _others = [
    for (final app in widget.apps.apps)
      if (!widget.apps.isPinned(app)) app,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      key: const Key('other-apps'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 16, 4),
          child: Row(
            children: [
              IconButton(
                key: const Key('other-apps-back'),
                tooltip: AppStrings.otherAppsBack,
                icon: const Icon(Icons.arrow_back),
                onPressed: widget.onBack,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  AppStrings.otherApps,
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
        ),
        Flexible(
          child: ListenableBuilder(
            listenable: widget.apps,
            builder: (context, _) => ListView(
              shrinkWrap: true,
              children: [
                if (_pinned.isNotEmpty) _Heading(AppStrings.otherAppsPinned),
                for (final app in _pinned) _row(theme, app),
                if (_others.isNotEmpty) _Heading(AppStrings.otherAppsAll),
                for (final app in _others) _row(theme, app),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Text(
                    AppStrings.otherAppsPinHint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _row(ThemeData theme, TextApp app) {
    final pinned = widget.apps.isPinned(app);
    return ListTile(
      key: Key('other-app-${app.id}'),
      contentPadding: const EdgeInsets.only(left: 16, right: 4),
      leading: TextAppIcon(app: app, size: 32),
      title: Text(app.name, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: IconButton(
        key: Key('other-app-pin-${app.id}'),
        tooltip: pinned ? AppStrings.paletteUnpin : AppStrings.palettePin,
        isSelected: pinned,
        icon: Icon(
          Icons.push_pin_outlined,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        selectedIcon: Icon(Icons.push_pin, color: theme.colorScheme.primary),
        onPressed: () => unawaited(widget.apps.toggle(app)),
      ),
      onTap: () => widget.onChosen(app),
    );
  }
}

/// The name of a group of apps.
final class _Heading extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 2),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
