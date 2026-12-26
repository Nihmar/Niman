import 'package:flutter/material.dart';
import 'package:niman/src/ui/format_panel_tab.dart';

/// The format panel's three sections side by side, each under its name (#1413):
/// a tablet's panel, where there is nothing to turn to.
final class FormatPanelColumns extends StatelessWidget {
  /// The sections, each built by [page].
  const new({required this.page, super.key});

  /// Builds a tab's page.
  final Widget Function(FormatPanelTab tab) page;

  /// The widest the three are together: past it the tiles only grow apart.
  static const double _maxWidth = 1120;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: Row(
            children: [
              for (final tab in FormatPanelTab.values) ...[
                if (tab.index > 0) const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(tab.label, style: style),
                      ),
                      const SizedBox(height: 6),
                      Expanded(child: page(tab)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
