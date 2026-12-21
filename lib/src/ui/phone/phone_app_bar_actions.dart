/// What every place's app bar carries on the right, in one order and at the
/// same places: Search, the open notes' button, then the place's own control
/// in a slot of its own. A place with nothing of its own leaves the slot empty
/// rather than close it, so nothing moves under a thumb from one place to the
/// next.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tour/tour_steps.dart';
import 'package:niman/src/ui/tour/tour_targets.dart';

/// The right of a place's app bar.
final class PhoneAppBarActions extends StatelessWidget {
  /// The actions: [onSearch] opens Search, [openNotes] is the button of the
  /// notes left open (null while there are none), [own] the place's control.
  const new({required this.onSearch, this.openNotes, this.own, super.key});

  /// The width of the place's slot: one icon button.
  static const double slot = kMinInteractiveDimension;

  /// Opens Search.
  final VoidCallback onSearch;

  /// The open notes' button, or null.
  final Widget? openNotes;

  /// The place's own control, or null.
  final Widget? own;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TourTarget(
          id: TourTargets.search,
          child: IconButton(
            key: const Key('phone-search'),
            tooltip: AppStrings.tabSearch,
            icon: const Icon(Icons.search),
            onPressed: onSearch,
          ),
        ),
        ?openNotes,
        SizedBox(width: slot, child: own),
      ],
    );
  }
}
