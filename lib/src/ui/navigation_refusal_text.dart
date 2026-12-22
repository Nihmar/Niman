/// What a refused move of the navigation says: under the row of a menu that
/// cannot be used, and in the message a refused drop leaves.
library;

import 'package:niman/src/ui/navigation_sections.dart';
import 'package:niman/src/ui/strings.dart';

/// Why the destination labelled [place] cannot go there.
String navigationRefusalText(NavigationRefusal refusal, String place) =>
    switch (refusal) {
      NavigationRefusal.barFull => AppStrings.navigationBarFull,
      NavigationRefusal.lastInBar => AppStrings.navigationLastInBar,
      NavigationRefusal.notInBar => AppStrings.navigationNotInBar(place),
      NavigationRefusal.alwaysShown => AppStrings.navigationAlwaysShown,
    };
