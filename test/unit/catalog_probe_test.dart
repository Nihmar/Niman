// The XML bodies are written as adjacent literals, one element a line.
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/certificate_fingerprint.dart';
import 'package:niman/src/opds/catalog/catalog_address.dart';
import 'package:niman/src/opds/catalog/catalog_probe.dart';
import 'package:niman/src/opds/catalog/catalog_probe_result.dart';

import '../fakes/fake_opds_server.dart';

const _atom = 'application/atom+xml;profile=opds-catalog';

const _feed =
    '<feed xmlns="http://www.w3.org/2005/Atom">'
    '<title>calibre-web</title></feed>';

const _searchable =
    '<feed xmlns="http://www.w3.org/2005/Atom"><title>Komga</title>'
    '<link rel="search" type="application/atom+xml" '
    'href="/opds/search/{searchTerms}"/></feed>';

void _send(HttpRequest request, String body, {String type = _atom}) {
  request.response.headers.contentType = ContentType.parse(type);
  request.response.write(body);
}

bool _hasAccount(HttpRequest request, String user, String password) =>
    request.headers.value(HttpHeaders.authorizationHeader) ==
    'Basic ${base64.encode(utf8.encode('$user:$password'))}';

void _challenge(HttpRequest request) {
  request.response.statusCode = HttpStatus.unauthorized;
  request.response.headers.set(
    HttpHeaders.wwwAuthenticateHeader,
    'Basic realm="catalog"',
  );
}

void main() {
  late FakeOpdsServer server;
  const probe = CatalogProbe(timeout: Duration(seconds: 3));

  tearDown(() => server.close());

  group('an open catalog', () {
    test('is found, with its title, not asking for an account', () async {
      server = await FakeOpdsServer.start((r) => _send(r, _feed));
      final result = await probe.probe('${server.url('/opds')}');
      final found = result as CatalogFound;
      expect(found.title, 'calibre-web');
      expect(found.credentialsNeeded, isFalse);
      expect(found.searchable, isFalse);
      expect(found.isPlain, isTrue);
      expect(found.address.uri, server.url('/opds'));
      expect(server.requests.single.authorization, isNull);
    });

    test('says whether it can be searched', () async {
      server = await FakeOpdsServer.start((r) => _send(r, _searchable));
      final found = await probe.probe('${server.url('/opds')}') as CatalogFound;
      expect(found.searchable, isTrue);
    });

    test('an account given for it is never sent', () async {
      server = await FakeOpdsServer.start((r) => _send(r, _feed));
      final found = await probe.probe(
        '${server.url('/opds')}',
        user: 'reader',
        password: 'pw',
      ) as CatalogFound;
      expect(found.credentialsNeeded, isFalse);
      expect(found.user, 'reader');
      expect(server.requests.every((r) => r.authorization == null), isTrue);
    });
  });

  group('a catalog with an account', () {
    setUp(() async {
      server = await FakeOpdsServer.start((r) {
        if (!_hasAccount(r, 'reader', 'p4ss')) return _challenge(r);
        _send(r, _feed);
      });
    });

    test('needs credentials when none are given', () async {
      final result = await probe.probe('${server.url('/opds')}');
      expect(result, isA<CatalogNeedsCredentials>());
      expect(server.requests.single.authorization, isNull);
    });

    test('a user without a password is still no account', () async {
      final result = await probe.probe(
        '${server.url('/opds')}',
        user: 'reader',
      );
      expect(result, isA<CatalogNeedsCredentials>());
      expect((result as CatalogNeedsCredentials).user, 'reader');
    });

    test('is found with the right account, and says it was needed', () async {
      final result = await probe.probe(
        '${server.url('/opds')}',
        user: 'reader',
        password: 'p4ss',
      );
      final found = result as CatalogFound;
      expect(found.credentialsNeeded, isTrue);
      expect(found.title, 'calibre-web');
      expect(found.user, 'reader');
    });

    test(
      'an empty password is an account, sent once it is asked for',
      () async {
        await server.close();
        server = await FakeOpdsServer.start((r) {
          if (_hasAccount(r, 'me@example.org', '')) return _send(r, _feed);
          _challenge(r);
        });
        final result = await probe.probe(
          '${server.url('/opds')}',
          user: 'me@example.org',
          password: '',
        );
        final found = result as CatalogFound;
        expect(found.credentialsNeeded, isTrue);
        expect(server.requests.first.authorization, isNull);
        expect(server.requests.last.authorization, isNotNull);
      },
    );

    test('an empty password the catalog refuses is said refused', () async {
      final result = await probe.probe(
        '${server.url('/opds')}',
        user: 'reader',
        password: '',
      );
      expect(result, isA<CatalogCredentialsRefused>());
    });

    test('refuses the wrong account', () async {
      final result = await probe.probe(
        '${server.url('/opds')}',
        user: 'reader',
        password: 'wrong',
      );
      expect(result, isA<CatalogCredentialsRefused>());
      expect('$result', isNot(contains('wrong')));
    });

    test('a 403 is also a catalog that wants an account', () async {
      await server.close();
      server = await FakeOpdsServer.start(
        (r) => r.response.statusCode = HttpStatus.forbidden,
      );
      expect(
        await probe.probe('${server.url('/opds')}'),
        isA<CatalogNeedsCredentials>(),
      );
    });
  });

  test('a sign-in that is not Basic is not one this app speaks', () async {
    server = await FakeOpdsServer.start((r) {
      r.response.statusCode = HttpStatus.unauthorized;
      r.response.headers.set(
        HttpHeaders.wwwAuthenticateHeader,
        'Digest realm="x", nonce="1"',
      );
    });
    final result = await probe.probe(
      '${server.url('/opds')}',
      user: 'u',
      password: 'p',
    );
    expect(result, isA<CatalogNotOpds>());
  });

  group('not a catalog', () {
    test('a web page', () async {
      server = await FakeOpdsServer.start(
        (r) => _send(r, '<html><body>Hello</body></html>', type: 'text/html'),
      );
      final result = await probe.probe('${server.url('/')}');
      expect(result, isA<CatalogNotOpds>());
      expect((result as CatalogNotOpds).detail, contains('web page'));
    });

    test('XML that is no feed, and text', () async {
      server = await FakeOpdsServer.start(
        (r) => _send(r, '<rss><channel/></rss>', type: 'application/xml'),
      );
      expect(await probe.probe('${server.url('/')}'), isA<CatalogNotOpds>());
      await server.close();
      server = await FakeOpdsServer.start(
        (r) => _send(r, 'plain words', type: 'text/plain'),
      );
      expect(await probe.probe('${server.url('/')}'), isA<CatalogNotOpds>());
    });

    test('a status this client cannot take', () async {
      server = await FakeOpdsServer.start(
        (r) => r.response.statusCode = HttpStatus.badRequest,
      );
      expect(await probe.probe('${server.url('/')}'), isA<CatalogNotOpds>());
    });
  });

  test('a missing address is not found', () async {
    server = await FakeOpdsServer.start(
      (r) => r.response.statusCode = HttpStatus.notFound,
    );
    expect(await probe.probe('${server.url('/nope')}'), isA<CatalogNotFound>());
  });

  group('unreachable', () {
    test('nothing listens', () async {
      server = await FakeOpdsServer.start((r) => _send(r, _feed));
      final gone = server.url('/opds');
      await server.close();
      final result = await probe.probe('$gone');
      expect(result, isA<CatalogUnreachable>());
      expect(result, isNot(isA<CatalogFound>()));
    });

    test('no answer in time', () async {
      final never = Completer<void>();
      server = await FakeOpdsServer.start((r) => never.future);
      final result = await const CatalogProbe(
        timeout: Duration(milliseconds: 300),
      ).probe('${server.url('/opds')}');
      expect(result, isA<CatalogUnreachable>());
      never.complete();
    });

    test('a server error', () async {
      server = await FakeOpdsServer.start(
        (r) => r.response.statusCode = HttpStatus.internalServerError,
      );
      expect(
        await probe.probe('${server.url('/')}'),
        isA<CatalogUnreachable>(),
      );
    });

    test('https spoken to a plain-http port is not there', () async {
      server = await FakeOpdsServer.start((r) => _send(r, _feed));
      // No scheme: https is tried, and http is never tried in its place.
      final result = await probe.probe('127.0.0.1:${server.origin.port}/opds');
      expect(result, isNot(isA<CatalogFound>()));
      expect(
        server.requests.every((r) => r.path != '/opds'),
        isTrue,
        reason: 'the plain server never saw a feed request',
      );
    });
  });

  group('a certificate the device cannot verify', () {
    late String fingerprint;

    setUp(() {
      final body = File('test/fakes/self_signed_cert.pem')
          .readAsStringSync()
          .replaceAll(RegExp(r'-----[A-Z ]+-----|\s'), '');
      fingerprint = sha256Fingerprint(base64.decode(body));
    });

    Future<void> serve() async {
      final context = SecurityContext()
        ..useCertificateChainBytes(
          File('test/fakes/self_signed_cert.pem').readAsBytesSync(),
        )
        ..usePrivateKeyBytes(
          File('test/fakes/self_signed_key.pem').readAsBytesSync(),
        );
      server = await FakeOpdsServer.startSecure(
        context,
        (r) => _send(r, _feed),
      );
    }

    test('is offered for trust, with its fingerprint', () async {
      await serve();
      final result = await probe.probe('${server.url('/opds')}');
      final untrusted = result as CatalogUntrustedCertificate;
      expect(untrusted.host, '127.0.0.1');
      expect(untrusted.fingerprint, fingerprint);
      expect(untrusted.isPlain, isFalse);
    });

    test('is found once its fingerprint is the trusted one', () async {
      await serve();
      final found = await probe.probe(
        '${server.url('/opds')}',
        trustedFingerprint: fingerprint,
      ) as CatalogFound;
      expect(found.trustedFingerprint, fingerprint);
      expect(found.title, 'calibre-web');
    });

    test(
      'is still refused for another fingerprint, naming the real one',
      () async {
        await serve();
        final result = await probe.probe(
          '${server.url('/opds')}',
          trustedFingerprint: fingerprint.replaceFirst(RegExp('^..'), '00'),
        );
        expect(
          (result as CatalogUntrustedCertificate).fingerprint,
          fingerprint,
        );
      },
    );
  });

  group('the address', () {
    test(
      'one that cannot be an address is a result, not an exception',
      () async {
        server = await FakeOpdsServer.start((r) => _send(r, _feed));
        for (final (typed, why) in [
          ('', CatalogAddressProblem.empty),
          ('ftp://x/y', CatalogAddressProblem.unsupportedScheme),
          ('https://u:p@x/y', CatalogAddressProblem.hasCredentials),
          ('two words', CatalogAddressProblem.invalid),
        ]) {
          final result = await probe.probe(typed);
          expect((result as CatalogInvalidAddress).problem, why, reason: typed);
        }
        expect(server.requests, isEmpty);
      },
    );

    test('an http address is found, and flagged', () async {
      server = await FakeOpdsServer.start((r) => _send(r, _feed));
      final result = await probe.probe('${server.url('/opds')}');
      expect((result as CatalogFound).isPlain, isTrue);
    });
  });
}
