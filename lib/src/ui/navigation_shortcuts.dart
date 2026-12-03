/// The keys that move through a note (#1395) and fold it (#1396), apart from
/// `app_shortcuts.dart` to keep that registry under its size: Go to line and
/// Go to heading, the next and the previous heading, Toggle fold.
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/ui/app_shortcuts.dart';

/// Shipped with the other app keys, in this order.
///
/// `Ctrl+G` is VS Code's Go to line, `⌃G` on a Mac as in Xcode, where `⌘L` is
/// Select line; Go to heading is its Shift variant, `Ctrl+Shift+O` being Open
/// file. The next and the previous heading take `Ctrl+PageDown` and
/// `Ctrl+PageUp`, leaving `Ctrl+Alt+↑` and `Ctrl+Alt+↓` — and on a Mac
/// `⌥⌘↑` and `⌥⌘↓` — for the cursors above and below; a Mac has `⌃⌘↓` and
/// `⌃⌘↑`, the keys of Expand selection's family, in their place.
///
/// Toggle fold is VS Code's `Ctrl+Shift+[`, `⌥⌘[` on a Mac, where `⇧⌘[` is the
/// previous tab of every app. Fold all and Unfold all ship with no key, as in
/// VS Code, where they are chords, which the keys here do not have.
const List<AppShortcut> navigationShortcuts = <AppShortcut>[
  AppShortcut(
    AppCommand.goToLine,
    SingleActivator(LogicalKeyboardKey.keyG, control: true),
    apple: SingleActivator(LogicalKeyboardKey.keyG, control: true),
  ),
  AppShortcut(
    AppCommand.goToHeading,
    SingleActivator(LogicalKeyboardKey.keyG, control: true, shift: true),
    apple: SingleActivator(LogicalKeyboardKey.keyG, control: true, shift: true),
  ),
  AppShortcut(
    AppCommand.nextHeading,
    SingleActivator(LogicalKeyboardKey.pageDown, control: true),
    apple: SingleActivator(
      LogicalKeyboardKey.arrowDown,
      control: true,
      meta: true,
    ),
  ),
  AppShortcut(
    AppCommand.previousHeading,
    SingleActivator(LogicalKeyboardKey.pageUp, control: true),
    apple: SingleActivator(
      LogicalKeyboardKey.arrowUp,
      control: true,
      meta: true,
    ),
  ),
  AppShortcut(
    AppCommand.toggleFold,
    SingleActivator(LogicalKeyboardKey.bracketLeft, control: true, shift: true),
    apple: SingleActivator(
      LogicalKeyboardKey.bracketLeft,
      alt: true,
      meta: true,
    ),
  ),
];
