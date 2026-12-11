import 'dart:async';
import 'dart:io';

/// What a [FakeOpdsServer] saw of one request.
typedef FakeOpdsRequest = ({
  String path,
  String? authorization,
  String? accept,
});

/// A catalog on a loopback port, answering with whatever its handler writes,
/// and remembering every request it got (#1519).
final class FakeOpdsServer {
  new _(this._server, this.scheme, this._handler) {
    _server.listen((request) async {
      requests.add((
        path: request.uri.toString(),
        authorization: request.headers.value(HttpHeaders.authorizationHeader),
        accept: request.headers.value(HttpHeaders.acceptHeader),
      ));
      try {
        await _handler(request);
      } on Object {
        // The client hung up.
      }
      await request.response.close().catchError((Object _) {});
    });
  }

  /// A plain-HTTP server.
  static Future<FakeOpdsServer> start(
    FutureOr<void> Function(HttpRequest request) handler,
  ) async => FakeOpdsServer._(
    await HttpServer.bind(InternetAddress.loopbackIPv4, 0),
    'http',
    handler,
  );

  /// A TLS server presenting the certificate [context] holds.
  static Future<FakeOpdsServer> startSecure(
    SecurityContext context,
    FutureOr<void> Function(HttpRequest request) handler,
  ) async => FakeOpdsServer._(
    await HttpServer.bindSecure(InternetAddress.loopbackIPv4, 0, context),
    'https',
    handler,
  );

  final HttpServer _server;
  final String scheme;
  final FutureOr<void> Function(HttpRequest request) _handler;

  /// Every request received, in order.
  final List<FakeOpdsRequest> requests = [];

  /// `<scheme>://127.0.0.1:<port>`.
  Uri get origin => Uri.parse('$scheme://127.0.0.1:${_server.port}');

  /// The address of [path] on this server.
  Uri url(String path) => origin.resolve(path);

  /// Stops the server.
  Future<void> close() => _server.close(force: true);
}
