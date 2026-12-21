/// The widgets a place is drawn with, kept for as long as what they are
/// drawn from stays the same.
///
/// The shell builds again for a note opened, a tab switched, a toggle: a
/// column or a page it made afresh each time was a new widget for Flutter
/// to walk, hidden ones included. Handing back the instance it made last
/// time skips that subtree.
library;

import 'package:flutter/widgets.dart';

/// The built widgets, one per key, each with the inputs it was made from.
final class KeptBuilds {
  final Map<Object, ({Object? inputs, Widget widget})> _kept = {};

  /// The widget kept under [key] while [inputs] are equal to the ones it was
  /// made from, else the one [build] makes, which is kept in its place.
  ///
  /// [inputs] are what [build] reads and nothing listens to: a record of
  /// values with an equality of their own, not of closures.
  Widget keep(Object key, Object? inputs, Widget Function() build) {
    final kept = _kept[key];
    if (kept != null && kept.inputs == inputs) return kept.widget;
    final widget = build();
    _kept[key] = (inputs: inputs, widget: widget);
    return widget;
  }

  /// Lets go of every widget whose key is not in [keys].
  void retain(Set<Object> keys) =>
      _kept.removeWhere((key, _) => !keys.contains(key));
}
