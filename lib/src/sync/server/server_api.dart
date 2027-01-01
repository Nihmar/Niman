import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:niman/src/core/certificate_trust.dart';
import 'package:niman/src/sync/server/server_failure.dart';

/// The requests to one sync server (`server/http.go`), failing as
/// [ServerFailure]s.
final class ServerApi {
  /// The requests to the server at [url], as the device [token] is of; none
  /// for the calls made before there is one.
  ///
  /// [fingerprint] is the certificate the user confirmed for this server
  /// (#454), when the device cannot verify it.
  new(
    this.url, {
    this.token,
    this.fingerprint,
    this.timeout = const Duration(seconds: 30),
  }) : _trust = CertificateTrust(
         host: url.host,
         trustedFingerprint: fingerprint,
       ) {
    _http
      ..connectionTimeout = timeout
      ..idleTimeout = const Duration(seconds: 60)
      ..userAgent = 'Niman'
      ..badCertificateCallback = _trust.onBadCertificate;
  }

  /// The server's address, with no path of its own unless a proxy gives it
  /// one.
  final Uri url;

  /// The device's token.
  final String? token;

  /// The certificate the user confirmed.
  final String? fingerprint;

  /// How long to wait for the server, each time.
  final Duration timeout;

  final HttpClient _http = HttpClient();
  final CertificateTrust _trust;

  bool _closed = false;

  /// Bytes sent and received, for a run's report.
  int sent = 0;

  /// See [sent].
  int received = 0;

  /// The address of [path] with [query].
  Uri at(String path, [Map<String, String>? query]) => url.replace(
    pathSegments: [
      ...url.pathSegments.where((s) => s.isNotEmpty),
      'v1',
      ...path.split('/'),
    ],
    queryParameters: query,
  );

  /// Sends [method] to [path] and reads the JSON answer.
  Future<Map<String, Object?>> call(
    String method,
    String path, {
    Object? body,
    Map<String, String>? query,
  }) async {
    final bytes = await _send(
      method,
      at(path, query),
      body == null ? null : utf8.encode(jsonEncode(body)),
      json: true,
    );
    try {
      final value = jsonDecode(utf8.decode(bytes));
      if (value is Map<String, Object?>) return value;
    } on FormatException {
      // Any other site's page.
    }
    throw const ServerFailure(502, 'not-a-niman-server');
  }

  /// Reads the object [hash] of [space].
  Future<Uint8List> object(String space, String hash) =>
      _send('GET', at('spaces/$space/objects/$hash'), null);

  /// Keeps [data] as the object [hash] of [space].
  Future<void> putObject(String space, String hash, Uint8List data) =>
      _send('PUT', at('spaces/$space/objects/$hash'), data);

  Future<Uint8List> _send(
    String method,
    Uri uri,
    List<int>? body, {
    bool json = false,
  }) async {
    if (_closed) throw const ServerFailure.offline('closed');
    try {
      _trust.forgetRefused();
      final request = await _http.openUrl(method, uri).timeout(timeout);
      if (token case final token?) {
        request.headers.set('Authorization', 'Bearer $token');
      }
      // A redirect would take the token along to who knows where.
      request.followRedirects = false;
      if (body != null) {
        request
          ..contentLength = body.length
          ..headers.set(
            'Content-Type',
            json ? 'application/json' : 'application/octet-stream',
          )
          ..add(body);
        sent += body.length;
      }
      // The server may take its time over a large commit; a line gone dead
      // must still end.
      final response = await request.close().timeout(timeout * 4);
      final bytes = BytesBuilder(copy: false);
      await response.timeout(timeout).forEach(bytes.add);
      received += bytes.length;
      final answer = bytes.takeBytes();
      if (response.statusCode == 200) return answer;
      throw _refused(response.statusCode, answer);
    } on ServerFailure {
      rethrow;
    } on TlsException catch (e) {
      final refused = _trust.refused;
      if (refused != null || CertificateTrust.certificateRefused(e)) {
        throw ServerFailure.certificate(url.host, refused?.fingerprint);
      }
      throw ServerFailure.offline('$e');
    } on TimeoutException {
      throw const ServerFailure.offline('timed out');
    } on IOException catch (e) {
      throw ServerFailure.offline('$e');
    }
  }

  static ServerFailure _refused(int status, Uint8List answer) {
    try {
      final json = jsonDecode(utf8.decode(answer));
      if (json is Map<String, Object?> && json['error'] is String) {
        return ServerFailure(status, json['error']! as String, json);
      }
    } on FormatException {
      // A proxy's page, or another server altogether.
    }
    return ServerFailure(status, 'not-a-niman-server');
  }

  /// Opens the live channel.
  Future<WebSocket> live() async {
    final uri = at('live');
    try {
      final socket = await WebSocket.connect(
        '${uri.replace(scheme: uri.scheme == 'https' ? 'wss' : 'ws')}',
        headers: {'Authorization': 'Bearer $token'},
        customClient: _http,
      ).timeout(timeout);
      return socket..pingInterval = const Duration(seconds: 30);
    } on WebSocketException catch (e) {
      throw ServerFailure.offline('$e');
    } on IOException catch (e) {
      throw ServerFailure.offline('$e');
    } on TimeoutException {
      throw const ServerFailure.offline('timed out');
    }
  }

  /// Ends the connections.
  void close() {
    _closed = true;
    _http.close(force: true);
  }
}
