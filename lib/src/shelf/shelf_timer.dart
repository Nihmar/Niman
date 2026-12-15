/// How the Shelf's background work waits (#1522).
library;

import 'dart:async';

/// Runs [run] once, [delay] from now. `Timer.new` in the app; a test hands in
/// one it fires by hand, so that no test waits on a clock.
typedef ShelfTimer = Timer Function(Duration delay, void Function() run);
