/// The pause of an export's isolate (#1548), as the two isolates that run a
/// conversion — loose files, and a zip or book — both keep it.
library;

import 'dart:isolate';

import 'package:niman/src/export/files/convert_messages.dart';
import 'package:niman/src/export/files/convert_stop.dart';

/// Listens on [mailbox] for the parent's word: `true` holds the run before its
/// next entry, `false` lets it go on, and anything else is the stop. The
/// parent is told what was heard on [events].
void listenForHold(ReceivePort mailbox, ConvertStop stop, SendPort events) {
  mailbox.listen((message) {
    switch (message) {
      case true:
        stop.pause();
        events.send(const ConvertHoldNotice(ConvertHold.heard));
      case false:
        stop.resume();
        events.send(const ConvertHoldNotice(ConvertHold.released));
      default:
        stop.request();
    }
  });
}

/// Waits while the run is paused, saying so once the entry in hand is done and
/// nothing is being written.
Future<void> holdWhilePaused(ConvertStop stop, SendPort events) async {
  if (stop.paused) events.send(const ConvertHoldNotice(ConvertHold.waiting));
  await stop.whileHeld();
}
