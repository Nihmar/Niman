import 'dart:isolate';

import 'package:drift/isolate.dart' show DriftIsolate;
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/sync/survey/sync_survey.dart';
import 'package:niman/src/sync/survey/sync_surveyor.dart';
import 'package:niman/src/sync/sync_store.dart';
import 'package:niman/src/sync/transfers/inline_sync_transfers.dart';
import 'package:niman/src/sync/transfers/transfer_messages.dart';
import 'package:niman/src/sync/webdav/webdav_client_config.dart';

/// What the worker isolate of a survey starts from.
typedef _Start = ({
  SyncSurveyRequest request,
  WebDavClientConfig config,
  DriftIsolate database,
  SendPort events,
});

/// The word the worker sends when both sides are listed.
const _comparing = 'comparing';

/// Surveys the library of [request] on an isolate of its own
/// ([SyncSurveyor]), and answers with the plan and what it reads.
///
/// On the UI isolate the listings of two folders of six thousand files held
/// the frames of a phone for 600 ms each, once a minute, while the user was
/// typing (2026-12-24): the text had to catch up. The worker opens a
/// connection of its own from [config], reads the sync state over the app's
/// one connection to [database], and ends with the answer, which is handed
/// over and not copied.
///
/// [onComparing] is called when both sides are listed, and [onCost] once with
/// what the survey spent, also when it fails. A failure is thrown here as the
/// worker met it.
Future<SyncSurvey> surveyOnWorker(
  SyncSurveyRequest request, {
  required WebDavClientConfig config,
  required DriftIsolate database,
  required void Function() onComparing,
  required void Function(SyncSurveyCost cost) onCost,
}) async {
  final events = RawReceivePort((Object? message) {
    switch (message) {
      case TransferLog():
        AppLog.record(message.severity, message.name, message.message);
      case _comparing:
        onComparing();
      case final SyncSurveyCost cost:
        onCost(cost);
    }
  }, 'sync-survey-events');
  try {
    return await _run((
      request: request,
      config: config,
      database: database,
      events: events.sendPort,
    ));
  } finally {
    events.close();
  }
}

/// Apart from [surveyOnWorker], whose callbacks a closure made there would
/// try to take along.
Future<SyncSurvey> _run(_Start start) =>
    runApart(() => _survey(start), debugName: 'sync-survey');

Future<SyncSurvey> _survey(_Start start) async {
  final events = start.events;
  AppLog.forwardTo = (severity, name, message) =>
      events.send(TransferLog(severity, name, message));
  final client = start.config.build();
  final db = AppDatabase(await start.database.connect());
  final surveyor = SyncSurveyor(
    request: start.request,
    store: SyncStore(db),
    client: client,
    transfers: InlineSyncTransfers(client, onCancel: client.close),
  );
  try {
    return await surveyor.run(onComparing: () => events.send(_comparing));
  } finally {
    events.send(surveyor.cost);
    client.close();
    // The app's connection stays open: this ends only the worker's share.
    await db.close();
  }
}
