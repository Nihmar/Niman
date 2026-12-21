// How a widget test reaches a destination on the phone: the places in its bar
// are pressed, the others — Search, Settings, Books, Study — are reached the
// way the phone gives, and the quick note is put in the bar, as Settings does.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/library/session.dart';

import 'shell_harness.dart';

/// Opens the destination called [name] (`files`, `search`, `settings`, ...):
/// its place in the bar when it has one, else the phone's way to it.
Future<void> openPlace(WidgetTester tester, String name) async {
  final inBar = find.byKey(Key('tab-$name'));
  if (inBar.evaluate().isNotEmpty) {
    await tester.tap(inBar);
  } else if (name == 'search') {
    await tester.tap(find.byKey(const Key('phone-search')));
  } else {
    if (find.byKey(const Key('more-sheet')).evaluate().isEmpty) {
      await tester.tap(find.byKey(const Key('tab-more')));
      await settle(tester);
    }
    await tester.tap(
      find.byKey(
        Key(name == 'settings' ? 'more-settings' : 'more-place-$name'),
      ),
    );
  }
  await settle(tester);
}

/// Puts the quick note in the phone's bar, after the first three places, and
/// lets the shell place it.
Future<void> quickNoteInBar(WidgetTester tester, LibrarySession session) async {
  await session.ops!.setNavigation(
    const NavigationLayout(bar: ['home', 'files', 'todo', 'quicknote']),
    onDevice: false,
  );
  session.notify();
  await settle(tester);
}

/// Chooses [item] (`filter`, `sort` or `help`) from the menu the Todo place's
/// app bar holds them in.
Future<void> todoMenuItem(WidgetTester tester, String item) async {
  await tester.tap(find.byKey(const Key('todo-menu')));
  await settle(tester);
  await tester.tap(find.byKey(Key('todo-menu-$item')));
  await settle(tester);
}
