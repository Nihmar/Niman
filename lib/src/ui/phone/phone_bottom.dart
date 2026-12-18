/// What sits under the phone's pages: the bar, with a sync's progress above
/// it on Notes — or, while rows are marked there, the selection's bar in its
/// place.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/sync/sync_service.dart';
import 'package:niman/src/ui/phone/phone_bar.dart';
import 'package:niman/src/ui/phone/phone_navigation.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/sync/sync_status.dart';

/// The bottom of the phone's shell.
final class PhoneBottom extends StatelessWidget {
  /// The bottom over [phone]; [selection] is the selection's bar and its
  /// marks, [sync] the library's.
  const new({
    required this.phone,
    required this.selecting,
    required this.selection,
    required this.sync,
    super.key,
  });

  /// Where the phone is.
  final PhoneNavigation phone;

  /// Whether rows of Notes are marked.
  final ValueListenable<bool> selecting;

  /// The selection's bar.
  final Widget Function() selection;

  /// The library's sync, or null.
  final SyncService? sync;

  @override
  Widget build(BuildContext context) {
    final sync = this.sync;
    return ListenableBuilder(
      listenable: Listenable.merge([
        selecting,
        phone.nav.tabListenable,
        phone.more,
      ]),
      builder: (context, _) {
        final picking =
            selecting.value &&
            !phone.more.value &&
            phone.nav.tab == ShellTab.files;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The same two slots in every state, so the bar keeps its element.
            if (sync != null &&
                !picking &&
                phone.selected.tab == ShellTab.files)
              SyncProgressStrip(sync: sync)
            else
              const SizedBox.shrink(),
            if (picking) selection() else PhoneBar(phone: phone, sync: sync),
          ],
        );
      },
    );
  }
}
