/// The navigation drawn from the layout being edited, for looking at only:
/// the phone's bar in a thin frame, or the wide window's rail.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/ui/phone/phone_bar_view.dart';
import 'package:niman/src/ui/phone/phone_plan.dart';
import 'package:niman/src/ui/rail/rail_metrics.dart';
import 'package:niman/src/ui/rail/shell_rail.dart';
import 'package:niman/src/ui/shell_navigation.dart';

/// The preview of [layout]: what the shell will show, not a picture of it.
final class SettingsNavigationPreview extends StatelessWidget {
  /// The rail when [wide], else the phone's bar.
  const new({
    required this.layout,
    required this.features,
    required this.wide,
    super.key,
  });

  /// The layout being edited.
  final NavigationLayout layout;

  /// The library's features.
  final Features features;

  /// Whether the rail is drawn.
  final bool wide;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ExcludeFocus(
      child: IgnorePointer(
        key: const Key('navigation-preview'),
        child: wide ? _rail() : _bar(context),
      ),
    ),
  );

  Widget _rail() {
    final visible = visibleDestinations(layout, features: features);
    return SizedBox(
      // Room for every item the rail holds: each destination, the library,
      // New and the trash, 52 high with the names.
      height:
          (visible.length + 3) * (RailMetrics.itemHeight + RailMetrics.gap) +
          12,
      child: ShellRail(
        destinations: visible,
        current: visible.first.tab,
        onDestinationSelected: (_) {},
      ),
    );
  }

  Widget _bar(BuildContext context) {
    final bar = phonePlan(layout, features: features).bar;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        // The bar's own inset under it is the screen's foot, not this frame's.
        child: MediaQuery.removePadding(
          context: context,
          removeBottom: true,
          child: PhoneBarView(
            places: bar,
            selected: bar.first.tab,
            moreSelected: false,
            onSelected: (_) {},
            onMore: () {},
          ),
        ),
      ),
    );
  }
}
