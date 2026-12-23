/// The key of the readers' bookmarks (#1573).
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/key_map.dart';

/// The key that bookmarks the place read, or takes its bookmark away, in the
/// readers: `Ctrl+Shift+D`, `⌘⇧D` on a Mac. It is the readers' own, as *Look
/// up*'s is. Null when the reader has bound a command of the app to it, which
/// keeps it.
SingleActivator? bookmarkShortcut() {
  final keys = hostKeys(
    const SingleActivator(LogicalKeyboardKey.keyD, control: true, shift: true),
  );
  return AppKeyMap.current.value.commandsOn(keys).isEmpty ? keys : null;
}
