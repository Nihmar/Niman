import 'dart:async';
import 'dart:io';

import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/sync/server/server_account.dart';
import 'package:niman/src/sync/server/server_connection.dart';
import 'package:niman/src/sync/server/server_failure.dart';
import 'package:niman/src/sync/server/server_url.dart';
import 'package:niman/src/sync/sync_secrets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// The one [ServerConnection] a library keeps while its destination is on a
/// sync server: started by the first run that needs it, and kept for the live
/// channel.
final class ServerHost {
  /// A host with nothing started, for accounts in [secrets]; [forget] drops
  /// what the library agreed on with the server, when that went back in time.
  new(SyncSecretStore secrets, {required this.forget})
    : accounts = ServerAccountStore(secrets);

  /// Forgets what was agreed with the server.
  final Future<void> Function() forget;

  /// Where the accounts are.
  final ServerAccountStore accounts;

  /// The folder that holds what devices remember of a space; a test puts its
  /// own, null for nothing.
  static Future<String?> Function() folder = _supportFolder;

  static Future<String?> _supportFolder() async {
    final folder = Directory(
      p.join((await getApplicationSupportDirectory()).path, 'sync-server'),
    );
    await folder.create(recursive: true);
    return folder.path;
  }

  ServerConnection? _connection;
  Future<ServerConnection>? _starting;
  final StreamController<ServerEvent> _events =
      StreamController<ServerEvent>.broadcast();

  /// The connection there is, or null.
  ServerConnection? get current => _connection;

  /// What happens on whichever connection there is.
  Stream<ServerEvent> get events => _events.stream;

  /// The connection for [destination], started now when there is none; throws
  /// a [ServerFailure] when this device has no account there.
  Future<ServerConnection> serve(SyncDestination destination) async {
    await _starting?.then<void>((_) {}, onError: (Object _) {});
    final place = serverPlace(destination.url)!;
    final open = _connection;
    if (open != null &&
        !open.closed &&
        open.space == place.space &&
        open.account.url == place.server) {
      return open;
    }
    final starting = _starting = _start(place.server, place.space);
    try {
      return await starting;
    } finally {
      _starting = null;
    }
  }

  Future<ServerConnection> _start(Uri server, String space) async {
    await drop();
    final account = await accounts.read(server);
    if (account == null) throw const ServerFailure(401, 'no-account');
    final connection = await ServerConnection.start(
      account,
      space,
      folder: await folder(),
    );
    connection.events.listen((event) async {
      if (event is ServerWentBack) {
        if (identical(_connection, connection)) _connection = null;
        await connection.close();
        await forget();
      }
      if (!_events.isClosed) _events.add(event);
    });
    return _connection = connection;
  }

  /// Ends the connection there is; the next run starts another.
  Future<void> drop() async {
    final open = _connection;
    _connection = null;
    await open?.close();
  }

  /// Ends it for good.
  Future<void> close() async {
    await drop();
    await _events.close();
  }
}
