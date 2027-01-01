/// The phone's bar, live: the places and More from the navigation, marked from
/// where the phone is. It is the one bar under the tabs, More, the pages and
/// the open note, so it is made once and listens for itself: a note opening or
/// closing does not make a new one.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/sync/sync_service.dart';
import 'package:niman/src/ui/phone/phone_bar_view.dart';
import 'package:niman/src/ui/phone/phone_navigation.dart';
import 'package:niman/src/ui/rail/rail_sync_badge.dart';
import 'package:niman/src/ui/tour/tour_steps.dart';
import 'package:niman/src/ui/tour/tour_targets.dart';

/// The bar over [phone].
final class PhoneBar extends StatelessWidget {
  /// The bar of [phone]; [sync] is what More's badge tells of.
  const new({required this.phone, required this.sync, super.key});

  /// Where the phone is.
  final PhoneNavigation phone;

  /// The library's sync, or null without one.
  final SyncService? sync;

  @override
  Widget build(BuildContext context) {
    final sync = this.sync;
    return TourTarget(
      id: TourTargets.nav,
      child: ListenableBuilder(
        listenable: Listenable.merge([
          phone.nav.tabListenable,
          phone.more,
          AppLanguages.revision,
        ]),
        builder: (context, _) {
          final selected = phone.selected;
          return PhoneBarView(
            places: phone.plan.bar,
            selected: selected.tab,
            moreSelected: selected.more,
            onSelected: phone.selectPlace,
            onMore: phone.openMore,
            moreBadge: sync == null ? null : RailSyncBadge(sync: sync),
            compact: MediaQuery.orientationOf(context) == Orientation.landscape,
          );
        },
      ),
    );
  }
}
