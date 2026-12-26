import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the guide, on the site, where it says more of what is on screen.
final class GuideButton extends StatelessWidget {
  /// Opens [page] of the user guide, as `projects#fields`.
  const new(this.page, {super.key});

  /// The page, without its extension, and the heading in it.
  final String page;

  /// Where [page] is.
  @visibleForTesting
  Uri get address {
    final [name, ...heading] = page.split('#');
    return Uri(
      scheme: 'https',
      host: 'nihmar.github.io',
      path: '/Niman/docs/user/$name.html',
      fragment: heading.firstOrNull,
    );
  }

  @override
  Widget build(BuildContext context) => IconButton(
    key: const Key('guide'),
    icon: const Icon(Icons.help_outline),
    tooltip: AppStrings.guideOpen,
    onPressed: () =>
        unawaited(launchUrl(address, mode: LaunchMode.externalApplication)),
  );
}
