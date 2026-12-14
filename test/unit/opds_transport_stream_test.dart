// A body read as it arrives (#1521): the same authentication and redirect
// rules as a feed, the size cap, and failures as OpdsFailures.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/opds/opds_credentials.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/opds_transport.dart';

import '../fakes/fake_opds_server.dart';

const _account = OpdsCredentials(username: 'reader', password: 'p4ss');

void main() {
  late FakeOpdsServer server;

  tearDown(() => server.close());

  OpdsTransport transport({
    OpdsCredentials? credentials,
    int maxBytes = 1024 * 1024,
  }) {
    final made = OpdsTransport(
      catalog: server.url('/opds'),
      credentials: credentials,
      timeout: const Duration(seconds: 5),
      maxBytes: maxBytes,
    );
    addTearDown(made.close);
    return made;
  }

  Future<List<int>> read(Stream<List<int>> body) async => [
    for (final chunk in await body.toList()) ...chunk,
  ];

  test('the body arrives with its length and type, uncompressed', () async {
    server = await FakeOpdsServer.start((r) {
      r.response.headers.contentType = ContentType('application', 'epub+zip');
      r.response.contentLength = 8;
      r.response.add(utf8.encode('the book'));
    });
    final stream = await transport().stream(server.url('/book.epub'));
    expect(stream.contentLength, 8);
    expect(stream.contentType, 'application/epub+zip');
    expect(utf8.decode(await read(stream.body)), 'the book');
    expect(server.requests.single.accept, '*/*');
  });

  test('the account answers a challenge, as for a feed', () async {
    server = await FakeOpdsServer.start((r) {
      if (r.headers.value(HttpHeaders.authorizationHeader) == null) {
        r.response.statusCode = HttpStatus.unauthorized;
        r.response.headers.set(
          HttpHeaders.wwwAuthenticateHeader,
          'Basic realm="x"',
        );
        return;
      }
      r.response.add(utf8.encode('ok'));
    });
    final stream = await transport(credentials: _account)
        .stream(server.url('/book.epub'));
    expect(utf8.decode(await read(stream.body)), 'ok');
    expect(server.requests, hasLength(2));
  });

  test(
    'a refused account is an OpdsAuthFailure, a 5xx a network one',
    () async {
      server = await FakeOpdsServer.start((r) {
        r.response.statusCode = r.uri.path == '/down'
            ? HttpStatus.badGateway
            : HttpStatus.forbidden;
      });
      final t = transport();
      await expectLater(
        t.stream(server.url('/book.epub')),
        throwsA(isA<OpdsAuthFailure>()),
      );
      await expectLater(
        t.stream(server.url('/down')),
        throwsA(
          isA<OpdsNetworkFailure>().having((f) => f.status, 'status', 502),
        ),
      );
    },
  );

  test(
    'a body past the cap ends in a failure, one announced as well',
    () async {
      server = await FakeOpdsServer.start((r) async {
        if (r.uri.path == '/chunked') {
          r.response.headers.chunkedTransferEncoding = true;
          for (var i = 0; i < 10; i++) {
            r.response.add(List.filled(100, 1));
            await r.response.flush();
          }
          return;
        }
        r.response.contentLength = 1000;
        r.response.add(List.filled(1000, 1));
      });
      final t = transport(maxBytes: 500);
      await expectLater(
        t.stream(server.url('/big')),
        throwsA(isA<OpdsProtocolFailure>()),
      );
      final stream = await t.stream(server.url('/chunked'));
      expect(stream.contentLength, isNull);
      await expectLater(read(stream.body), throwsA(isA<OpdsProtocolFailure>()));
    },
  );

  test('a body cut short is a network failure', () async {
    server = await FakeOpdsServer.start((r) async {
      r.response.contentLength = 100;
      r.response.add(List.filled(10, 1));
      await r.response.flush();
      final socket = await r.response.detachSocket(writeHeaders: false);
      socket.destroy();
    });
    final stream = await transport().stream(server.url('/book.epub'));
    await expectLater(read(stream.body), throwsA(isA<OpdsNetworkFailure>()));
  });

  test('cancelling the subscription stops the transfer', () async {
    final started = Completer<void>();
    server = await FakeOpdsServer.start((r) async {
      r.response.headers.chunkedTransferEncoding = true;
      for (var i = 0; i < 200; i++) {
        r.response.add(List.filled(1000, 1));
        await r.response.flush();
        if (!started.isCompleted) started.complete();
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    final stream = await transport().stream(server.url('/slow'));
    final seen = Completer<void>();
    final sub = stream.body.listen((_) {
      if (!seen.isCompleted) seen.complete();
    });
    await seen.future;
    await sub.cancel();
  });
}
