import 'package:flutter/foundation.dart';

/// Whether this device offers the Files list's check boxes on every row
/// (#1549): the desktops. A phone and a tablet have the selection instead,
/// whose boxes come when it starts.
bool get offersTreeBoxes => switch (defaultTargetPlatform) {
  TargetPlatform.linux ||
  TargetPlatform.windows ||
  TargetPlatform.macOS => true,
  _ => false,
};
