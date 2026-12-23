import 'package:flutter/material.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_area_features.dart';
import 'package:niman/src/ui/settings_rows.dart';

/// A heading with its rows under it, on a page whose sections serve different
/// features: the heading goes with the last of its rows.
final class SettingsRowsSection extends StatelessWidget {
  /// The section [title] of [rows].
  const new({
    required this.title,
    required this.rows,
    this.scope,
    this.intro,
    super.key,
  });

  /// The heading.
  final String title;

  /// Where the rows are kept, when the page mixes them.
  final SettingsScope? scope;

  /// A line under the heading, or null.
  final String? intro;

  /// The rows, each with the key that says which feature it belongs to.
  final List<HighlightRow> rows;

  @override
  Widget build(BuildContext context) {
    if (!rows.any((row) => SettingsRowFeatures.shows(context, row.key))) {
      return const SizedBox.shrink();
    }
    final intro = this.intro;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsSection(title, scope: scope),
        if (intro != null) SettingsIntro(intro),
        ...rows,
      ],
    );
  }
}
