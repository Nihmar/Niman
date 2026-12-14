/// The HTTP side of an OPDS client.
library;

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:niman/src/core/certificate_trust.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/opds/opds_auth_document.dart';
import 'package:niman/src/opds/opds_challenge.dart';
import 'package:niman/src/opds/opds_credentials.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/opds_response.dart';
import 'package:niman/src/opds/opds_stream.dart';

/// GETs from one catalog over one `HttpClient`: Basic authentication after
/// the server asks for it, redirects followed under the sync's origin
/// rules, the one certificate the user trusted, and every failure as an
/// [OpdsFailure].
///
/// Credentials go to the catalog's own origin and nowhere else, and neither
/// they nor the addresses (a Kavita key sits in the path) are logged.
final class OpdsTransport {
  /// The transport for the catalog at [catalog].
  ///
  /// [trustedFingerprint] is the one certificate (SHA-256, hex) accepted
  /// for the catalog's host when the device cannot verify it. An injected
  /// [httpClient] is the caller's to close.
  new({
    required this.catalog,
    this.credentials,
    String? trustedFingerprint,
    HttpClient? httpClient,
    this.timeout = const Duration(seconds: 30),
    this.maxBytes = 32 * 1024 * 1024,
  }) : _trust = CertificateTrust(
         host: catalog.host,
         trustedFingerprint: trustedFingerprint,
       ),
       _ownsHttp = httpClient == null,
       _http = httpClient ?? HttpClient() {
    _http
      ..connectionTimeout = timeout
      ..idleTimeout = const Duration(seconds: 15)
      ..userAgent = 'Niman'
      ..badCertificateCallback = _trust.onBadCertificate;
  }

  /// The catalog's address: the only origin the credentials are for.
  final Uri catalog;

  /// The account to answer a Basic challenge with, if any.
  final OpdsCredentials? credentials;

  /// How long to wait for a connection, an answer, and the next chunk of
  /// a body.
  final Duration timeout;

  /// The largest body accepted.
  final int maxBytes;

  final CertificateTrust _trust;
  final bool _ownsHttp;
  final HttpClient _http;

  // Once the catalog has accepted the credentials, they go with every
  // request to its origin, so a page is one round trip, not two.
  bool _authorized = false;

  static const int _maxRedirects = 5;
  static const int _maxChallengeBytes = 64 * 1024;
  static const String _authAccept =
      'application/opds-authentication+json, application/json;q=0.8';
  static const String _feedAccept =
      'application/opds+json, application/atom+xml;q=0.9, '
      'application/xml;q=0.8, text/xml;q=0.7, */*;q=0.5';
  static const AppLogger _log = AppLogger(name: 'opds');

  /// Closes the connections (only those of a transport that made them).
  void close() {
    if (_ownsHttp) _http.close(force: true);
  }

  /// The body of [url]; [accept] is the `Accept` header, a feed's by
  /// default.
  Future<OpdsResponse> get(Uri url, {String? accept}) async {
    final opened = await _open(url, accept: accept ?? _feedAccept);
    final bytes = await _read(opened.url, opened.response);
    return OpdsResponse(
      bytes: bytes,
      url: opened.url,
      contentType: opened.response.headers.contentType?.mimeType,
    );
  }

  /// The body of [url] as it arrives, for a file too large to hold: the
  /// same authentication, redirects and certificate rules as [get].
  ///
  /// The answer comes as soon as the headers do. The body is the caller's to
  /// listen to once: a chunk gap longer than [timeout] and a body past
  /// [maxBytes] end it with an [OpdsFailure]; cancelling the subscription
  /// closes the connection. A caller that does not listen must cancel, or the
  /// connection stays busy.
  ///
  /// The answer is asked for uncompressed, so a length that the server gives
  /// is the length of what arrives. [accept] is the `Accept` header; any
  /// type by default.
  Future<OpdsStream> stream(Uri url, {String accept = '*/*'}) async {
    final opened = await _open(url, accept: accept, identity: true);
    final response = opened.response;
    if (response.contentLength > maxBytes) {
      await _drain(response);
      throw OpdsProtocolFailure(
        'GET ${opened.url.host}: the answer is larger than $maxBytes bytes',
        status: response.statusCode,
      );
    }
    return OpdsStream(
      url: opened.url,
      contentType: response.headers.contentType?.mimeType,
      contentLength: response.contentLength < 0 ? null : response.contentLength,
      body: _limited(opened.url, response),
    );
  }

  /// Sends the request for [url] and follows it to a 2xx answer, whose body
  /// is not read yet. Anything else is thrown as an [OpdsFailure].
  Future<({HttpClientResponse response, Uri url})> _open(
    Uri url, {
    required String accept,
    bool identity = false,
    bool answerChallenge = true,
  }) async {
    var uri = url;
    var sendAuth = _authorized && _sameOrigin(uri, catalog);
    var challenged = false;
    for (var hop = 0; ; hop++) {
      final HttpClientResponse response;
      try {
        _trust.forgetRefused();
        final request = await _http.openUrl('GET', uri).timeout(timeout);
        request.followRedirects = false;
        request.headers.set(HttpHeaders.acceptHeader, accept);
        if (identity) {
          request.headers.set(HttpHeaders.acceptEncodingHeader, 'identity');
        }
        final account = credentials;
        if (sendAuth && account != null) {
          request.headers.set(
            HttpHeaders.authorizationHeader,
            account.basicHeader,
          );
        }
        response = await request.close().timeout(timeout);
      } on Object catch (e) {
        throw _failure(uri, e);
      }
      final status = response.statusCode;
      if (status == HttpStatus.unauthorized) {
        final challenge = await _challenge(
          uri,
          response,
          followLink: answerChallenge,
        );
        if (sendAuth) _authorized = false;
        if (!answerChallenge ||
            !_mayAnswer(
              uri,
              challenge,
              sendAuth: sendAuth,
              again: challenged,
            )) {
          throw OpdsAuthFailure(
            sendAuth
                ? 'GET ${uri.host}: the account was refused'
                : challenge.unsupported
                ? 'GET ${uri.host}: the catalog asks for a sign-in this app '
                      'does not speak'
                : 'GET ${uri.host}: the catalog needs an account',
            status: status,
            credentialsSent: sendAuth,
            unsupportedSignIn: !sendAuth && challenge.unsupported,
            catalogTitle: challenge.document?.title,
          );
        }
        sendAuth = true;
        challenged = true;
        continue;
      }
      if (const {301, 302, 303, 307, 308}.contains(status)) {
        final next = await _redirect(uri, response, hop);
        if (!_sameOrigin(next, uri)) sendAuth = false;
        uri = next;
        continue;
      }
      if (status >= 200 && status < 300) {
        if (sendAuth) _authorized = true;
        return (response: response, url: uri);
      }
      await _drain(response);
      throw _statusFailure(uri, status, sendAuth: sendAuth);
    }
  }

  /// Whether to answer a 401 at [uri] with the credentials: there are some,
  /// they have not been tried at this address, the challenge is Basic (by
  /// its header or by its authentication document), and [uri] is the
  /// catalog's own origin.
  bool _mayAnswer(
    Uri uri,
    OpdsChallenge challenge, {
    required bool sendAuth,
    required bool again,
  }) {
    if (credentials == null || sendAuth || again) return false;
    if (!_sameOrigin(uri, catalog)) return false;
    return challenge.basic;
  }

  /// What the 401 [response] from [uri] says about signing in, its body read
  /// or drained.
  ///
  /// The authentication document is the body when the answer says so, and
  /// else the one a `Link` header or the body's own links name, when
  /// [followLink] and the server did not ask for Basic itself: that one is
  /// fetched without the account, and only from the catalog's own origin.
  Future<OpdsChallenge> _challenge(
    Uri uri,
    HttpClientResponse response, {
    required bool followLink,
  }) async {
    final headers = response.headers[HttpHeaders.wwwAuthenticateHeader] ?? [];
    final type = response.headers.contentType?.mimeType ?? '';
    final json = OpdsAuthDocument.isMediaType(type) || type.contains('json');
    final body = json ? await _readAtMost(response) : null;
    if (!json) await _drain(response);
    var document = body == null ? null : OpdsAuthDocument.tryParse(body);
    final plain = OpdsChallenge.of(headers, document: document);
    if (document != null || plain.basic || !followLink) return plain;
    final link = OpdsAuthDocument.linkIn(
      response.headers['link'] ?? const [],
      body,
      uri,
    );
    if (link != null && _sameOrigin(link, catalog)) {
      document = await _fetchDocument(link);
    }
    return OpdsChallenge.of(headers, document: document);
  }

  Future<OpdsAuthDocument?> _fetchDocument(Uri link) async {
    try {
      final opened = await _open(
        link,
        accept: _authAccept,
        answerChallenge: false,
      );
      final body = await _readAtMost(opened.response);
      return body == null ? null : OpdsAuthDocument.tryParse(body);
    } on OpdsFailure {
      return null;
    }
  }

  /// [response]'s body when it is no larger than [_maxChallengeBytes], else
  /// null; the rest is drained either way, and a read that fails is null.
  Future<List<int>?> _readAtMost(HttpClientResponse response) async {
    final body = BytesBuilder(copy: false);
    var small = true;
    try {
      await for (final chunk in response.timeout(timeout)) {
        if (!small) continue;
        body.add(chunk);
        small = body.length <= _maxChallengeBytes;
      }
    } on Object {
      return null;
    }
    return small ? body.takeBytes() : null;
  }

  Future<Uri> _redirect(Uri uri, HttpClientResponse response, int hop) async {
    final location = response.headers.value(HttpHeaders.locationHeader);
    await _drain(response);
    if (location == null) {
      throw OpdsProtocolFailure(
        'GET ${uri.host}: a redirect without a Location',
        status: response.statusCode,
      );
    }
    if (hop >= _maxRedirects) {
      throw OpdsProtocolFailure(
        'GET ${uri.host}: more than $_maxRedirects redirects',
        status: response.statusCode,
      );
    }
    final Uri next;
    try {
      next = uri.resolve(location);
    } on FormatException {
      throw OpdsProtocolFailure(
        'GET ${uri.host}: an unparsable redirect',
        status: response.statusCode,
      );
    }
    if (next.scheme != 'http' && next.scheme != 'https') {
      throw OpdsProtocolFailure(
        'GET ${uri.host}: a redirect to a ${next.scheme} address',
        status: response.statusCode,
      );
    }
    return next;
  }

  Future<Uint8List> _read(Uri uri, HttpClientResponse response) async {
    if (response.contentLength > maxBytes) {
      await _drain(response);
      throw OpdsProtocolFailure(
        'GET ${uri.host}: the answer is larger than $maxBytes bytes',
        status: response.statusCode,
      );
    }
    final body = BytesBuilder(copy: false);
    try {
      await for (final chunk in response.timeout(timeout)) {
        body.add(chunk);
        if (body.length > maxBytes) {
          throw OpdsProtocolFailure(
            'GET ${uri.host}: the answer is larger than $maxBytes bytes',
            status: response.statusCode,
          );
        }
      }
    } on OpdsFailure {
      rethrow;
    } on Object catch (e) {
      throw _failure(uri, e);
    }
    return body.takeBytes();
  }

  /// [response]'s body with the chunk timeout and the size cap, its
  /// failures as [OpdsFailure]s.
  Stream<List<int>> _limited(Uri uri, HttpClientResponse response) async* {
    var received = 0;
    try {
      await for (final chunk in response.timeout(timeout)) {
        received += chunk.length;
        if (received > maxBytes) {
          throw OpdsProtocolFailure(
            'GET ${uri.host}: the answer is larger than $maxBytes bytes',
            status: response.statusCode,
          );
        }
        yield chunk;
      }
    } on OpdsFailure {
      rethrow;
    } on Object catch (e) {
      throw _failure(uri, e);
    }
  }

  static Future<void> _drain(HttpClientResponse response) =>
      response.drain<void>().catchError((Object _) {});

  OpdsFailure _statusFailure(Uri uri, int status, {required bool sendAuth}) {
    final what = 'GET ${uri.host}: status $status';
    return switch (status) {
      403 => OpdsAuthFailure(what, status: status, credentialsSent: sendAuth),
      404 || 410 => OpdsNotFound(what, status: status),
      >= 500 => OpdsNetworkFailure(what, status: status),
      _ => OpdsProtocolFailure(what, status: status),
    };
  }

  OpdsFailure _failure(Uri at, Object e) {
    if (e is OpdsFailure) return e;
    if (e is TimeoutException) {
      _log.warning('GET ${at.host}: no answer');
      return OpdsNetworkFailure(
        'GET ${at.host}: no answer in ${timeout.inSeconds} s',
      );
    }
    if (e is TlsException) return _tlsFailure(at, e);
    final detail = switch (e) {
      SocketException(:final osError, :final message) =>
        osError?.message ?? message,
      HttpException(:final message) => message,
      _ => e.runtimeType.toString(),
    };
    _log.warning('GET ${at.host}: $detail');
    return OpdsNetworkFailure('GET ${at.host}: $detail');
  }

  OpdsFailure _tlsFailure(Uri at, TlsException e) {
    final refused = _trust.refused;
    if (refused == null && !CertificateTrust.certificateRefused(e)) {
      _log.warning('GET ${at.host}: TLS: ${e.message}');
      return OpdsProtocolFailure('GET ${at.host}: TLS: ${e.message}');
    }
    final presenter = refused?.host ?? at.host;
    if (!_trust.isTrustedHost(presenter)) {
      // A redirect led to another host: its certificate is not the one the
      // user can be asked about, so no fingerprint is offered.
      final port = refused?.port ?? at.port;
      return OpdsCertificateFailure(
        'GET ${at.host}: the certificate for $presenter:$port, a redirect '
        'target, is not trusted',
        host: presenter,
      );
    }
    final fingerprint =
        refused?.fingerprint ?? CertificateTrust.fingerprintIn(e);
    final authority = catalog.hasPort
        ? '${catalog.host}:${catalog.port}'
        : catalog.host;
    final digest = fingerprint == null ? '' : ', fingerprint $fingerprint';
    return OpdsCertificateFailure(
      'GET ${catalog.host}: the certificate for $authority is not trusted'
      '$digest',
      host: catalog.host,
      fingerprint: fingerprint,
    );
  }

  /// Whether [a] and [b] are one origin for credentials: the same host and
  /// the same spelled port, and no step down from https to http (the
  /// credentials would travel in the clear) — the sync's rule.
  static bool _sameOrigin(Uri a, Uri b) =>
      a.host == b.host &&
      _spelledPort(a) == _spelledPort(b) &&
      !(b.scheme == 'https' && a.scheme == 'http');

  static int? _spelledPort(Uri uri) =>
      uri.port == (uri.scheme == 'https' ? 443 : 80) ? null : uri.port;
}
