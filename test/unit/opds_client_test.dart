// The XML bodies are written as adjacent literals, one element a line.
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/certificate_fingerprint.dart';
import 'package:niman/src/opds/opds_client.dart';
import 'package:niman/src/opds/opds_credentials.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/opds_format.dart';
import 'package:niman/src/opds/opds_search_template.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_opds_server.dart';

const _atom = 'application/atom+xml;profile=opds-catalog';

String _fixture(String name) =>
    File(p.join('test', 'fixtures', 'opds', name)).readAsStringSync();

String _feed(String title) =>
    '<feed xmlns="http://www.w3.org/2005/Atom"><title>$title</title></feed>';

void _send(HttpRequest request, String body, {String? type}) {
  request.response.headers.contentType = ContentType.parse(type ?? _atom);
  request.response.write(body);
}

void _redirect(HttpRequest request, String to, {int status = 302}) {
  request.response.statusCode = status;
  request.response.headers.set(HttpHeaders.locationHeader, to);
}

bool _hasAccount(HttpRequest request, String user, String password) =>
    request.headers.value(HttpHeaders.authorizationHeader) ==
    'Basic ${base64.encode(utf8.encode('$user:$password'))}';

void _challenge(HttpRequest request, [String scheme = 'Basic']) {
  request.response.statusCode = HttpStatus.unauthorized;
  request.response.headers.set(
    HttpHeaders.wwwAuthenticateHeader,
    '$scheme realm="catalog"',
  );
}

void main() {
  late FakeOpdsServer server;

  tearDown(() => server.close());

  OpdsClient client({
    OpdsCredentials? credentials,
    String? trustedFingerprint,
    int maxBytes = 32 * 1024 * 1024,
    String path = '/opds',
    OpdsSearchTemplate? fallbackSearch,
  }) {
    final made = OpdsClient(
      fallbackSearch: fallbackSearch,
      catalog: server.url(path),
      credentials: credentials,
      trustedFingerprint: trustedFingerprint,
      maxBytes: maxBytes,
      timeout: const Duration(seconds: 5),
    );
    addTearDown(made.close);
    return made;
  }

  const account = OpdsCredentials(username: 'reader', password: 'p4ss/word');

  group('fetching', () {
    test('a feed is fetched, asked for as Atom, and parsed', () async {
      server = await FakeOpdsServer.start(
        (r) => _send(r, _fixture('komga-series.xml')),
      );
      final feed = await client().root();
      expect(feed.entries, hasLength(5));
      expect(feed.entries.first.openable.single.format, OpdsFormat.cbz);
      expect(feed.url, server.url('/opds'));
      expect(
        server.requests.single.accept,
        startsWith('application/opds+json, application/atom+xml'),
      );
      expect(server.requests.single.authorization, isNull);
    });

    test('relative links resolve against the address that answered', () async {
      server = await FakeOpdsServer.start((r) {
        if (r.uri.path == '/opds') return _redirect(r, '/moved/feed');
        _send(
          r,
          '<feed xmlns="http://www.w3.org/2005/Atom"><title>t</title>'
          '<link rel="next" href="page2"/></feed>',
        );
      });
      final feed = await client().root();
      expect(feed.url, server.url('/moved/feed'));
      expect(feed.next, server.url('/moved/page2'));
    });

    test('a catalog served as text/xml is still read', () async {
      server = await FakeOpdsServer.start(
        (r) => _send(r, _feed('x'), type: 'text/xml'),
      );
      expect((await client().root()).title, 'x');
    });

    test('a gzip-encoded feed is read', () async {
      server = await FakeOpdsServer.start((r) {
        r.response.headers
          ..contentType = ContentType.parse(_atom)
          ..set(HttpHeaders.contentEncodingHeader, 'gzip');
        r.response.add(gzip.encode(utf8.encode(_feed('zipped'))));
      });
      expect((await client().root()).title, 'zipped');
    });
  });

  group('refusals', () {
    test('a web page is not a feed', () async {
      server = await FakeOpdsServer.start(
        (r) => _send(r, '<html><body>Hi</body></html>', type: 'text/html'),
      );
      await expectLater(client().root(), throwsA(isA<OpdsParseFailure>()));
    });

    test('an answer that is not XML is a parse failure', () async {
      server = await FakeOpdsServer.start((r) => _send(r, '{"json": true}'));
      await expectLater(client().root(), throwsA(isA<OpdsParseFailure>()));
    });

    test('404 and 410 are not found, 5xx may be retried, 418 is odd', () async {
      server = await FakeOpdsServer.start((r) {
        r.response.statusCode = int.parse(r.uri.path.substring(1));
      });
      final c = client();
      await expectLater(
        c.feed(server.url('/404')),
        throwsA(isA<OpdsNotFound>().having((f) => f.status, 'status', 404)),
      );
      await expectLater(
        c.feed(server.url('/410')),
        throwsA(isA<OpdsNotFound>()),
      );
      await expectLater(
        c.feed(server.url('/503')),
        throwsA(
          isA<OpdsNetworkFailure>().having((f) => f.status, 'status', 503),
        ),
      );
      await expectLater(
        c.feed(server.url('/418')),
        throwsA(isA<OpdsProtocolFailure>()),
      );
    });

    test('403 is an auth failure', () async {
      server = await FakeOpdsServer.start(
        (r) => r.response.statusCode = HttpStatus.forbidden,
      );
      await expectLater(client().root(), throwsA(isA<OpdsAuthFailure>()));
    });

    test('a server nobody listens on is a network failure', () async {
      server = await FakeOpdsServer.start((r) => _send(r, _feed('x')));
      final dead = OpdsClient(
        catalog: Uri.parse('http://127.0.0.1:1/opds'),
        timeout: const Duration(seconds: 2),
      );
      addTearDown(dead.close);
      await expectLater(dead.root(), throwsA(isA<OpdsNetworkFailure>()));
    });

    test('a body past the limit is refused', () async {
      server = await FakeOpdsServer.start((r) => _send(r, _feed('x' * 5000)));
      await expectLater(
        client(maxBytes: 1000).root(),
        throwsA(isA<OpdsProtocolFailure>()),
      );
    });

    test('a catalog address that is not http(s) is refused up front', () {
      expect(
        () => OpdsClient(catalog: Uri.parse('ftp://x/opds')),
        throwsArgumentError,
      );
      expect(
        () => OpdsClient(catalog: Uri.parse('https://u:p@x/opds')),
        throwsArgumentError,
      );
    });
  });

  group('Basic authentication', () {
    Future<FakeOpdsServer> protectedServer() => FakeOpdsServer.start((r) {
      if (!_hasAccount(r, 'reader', 'p4ss/word')) return _challenge(r);
      _send(r, _feed(r.uri.path));
    });

    test('the credentials go only after the 401 challenge', () async {
      server = await protectedServer();
      final feed = await client(credentials: account).root();
      expect(feed.title, '/opds');
      expect(server.requests, hasLength(2));
      expect(server.requests[0].authorization, isNull);
      expect(server.requests[1].authorization, startsWith('Basic '));
    });

    test('once accepted, later requests carry them at once', () async {
      server = await protectedServer();
      final c = client(credentials: account);
      await c.root();
      server.requests.clear();
      await c.feed(server.url('/opds/other'));
      expect(server.requests, hasLength(1));
      expect(server.requests.single.authorization, startsWith('Basic '));
    });

    test('no credentials: the catalog needs an account', () async {
      server = await protectedServer();
      await expectLater(
        client().root(),
        throwsA(
          isA<OpdsAuthFailure>()
              .having((f) => f.credentialsSent, 'credentialsSent', isFalse)
              .having((f) => f.status, 'status', 401),
        ),
      );
      expect(server.requests, hasLength(1));
    });

    test('wrong credentials are tried once, then refused', () async {
      server = await protectedServer();
      await expectLater(
        client(
          credentials: const OpdsCredentials(
            username: 'reader',
            password: 'no',
          ),
        ).root(),
        throwsA(
          isA<OpdsAuthFailure>().having(
            (f) => f.credentialsSent,
            'credentialsSent',
            isTrue,
          ),
        ),
      );
      expect(server.requests, hasLength(2));
    });

    test('a challenge that is not Basic is not answered', () async {
      server = await FakeOpdsServer.start((r) => _challenge(r, 'Bearer'));
      await expectLater(
        client(credentials: account).root(),
        throwsA(isA<OpdsAuthFailure>()),
      );
      expect(server.requests, hasLength(1));
    });

    test('the password is in no message and no string form', () async {
      server = await protectedServer();
      Object? caught;
      try {
        await client(
          credentials: const OpdsCredentials(
            username: 'reader',
            password: 'secret-word',
          ),
        ).root();
      } on OpdsFailure catch (e) {
        caught = e;
      }
      expect(caught, isA<OpdsAuthFailure>());
      expect('$caught', isNot(contains('secret-word')));
      expect('$caught', isNot(contains('c2VjcmV0')));
      expect(
        const OpdsCredentials(
          username: 'u',
          password: 'secret-word',
        ).toString(),
        isNot(contains('secret-word')),
      );
    });
  });

  group('redirects', () {
    test('a redirect on the same origin keeps the credentials', () async {
      server = await FakeOpdsServer.start((r) {
        if (!_hasAccount(r, 'reader', 'p4ss/word')) return _challenge(r);
        if (r.uri.path == '/opds') return _redirect(r, '/opds/home');
        _send(r, _feed('home'));
      });
      final feed = await client(credentials: account).root();
      expect(feed.title, 'home');
      expect(server.requests.last.path, '/opds/home');
      expect(server.requests.last.authorization, startsWith('Basic '));
    });

    test('a redirect to another origin drops them for good', () async {
      final elsewhere = await FakeOpdsServer.start(
        (r) => _send(r, _feed('far')),
      );
      addTearDown(elsewhere.close);
      server = await FakeOpdsServer.start((r) {
        if (!_hasAccount(r, 'reader', 'p4ss/word')) return _challenge(r);
        _redirect(r, elsewhere.url('/feed').toString(), status: 307);
      });
      final feed = await client(credentials: account).root();
      expect(feed.title, 'far');
      expect(elsewhere.requests.single.authorization, isNull);
    });

    test('a challenge from another origin is not answered with them', () async {
      final elsewhere = await FakeOpdsServer.start(_challenge);
      addTearDown(elsewhere.close);
      server = await FakeOpdsServer.start(
        (r) => _redirect(r, elsewhere.url('/feed').toString()),
      );
      await expectLater(
        client(credentials: account).root(),
        throwsA(isA<OpdsAuthFailure>()),
      );
      expect(elsewhere.requests.single.authorization, isNull);
    });

    test('a loop of redirects stops', () async {
      server = await FakeOpdsServer.start((r) => _redirect(r, '/opds'));
      await expectLater(client().root(), throwsA(isA<OpdsProtocolFailure>()));
      expect(server.requests.length, lessThanOrEqualTo(7));
    });

    test(
      'a redirect without a Location, or to another scheme, is refused',
      () async {
        server = await FakeOpdsServer.start((r) {
          if (r.uri.path == '/nolocation') {
            r.response.statusCode = HttpStatus.found;
          } else {
            _redirect(r, 'ftp://example.org/feed');
          }
        });
        final c = client();
        await expectLater(
          c.feed(server.url('/nolocation')),
          throwsA(isA<OpdsProtocolFailure>()),
        );
        await expectLater(
          c.feed(server.url('/ftp')),
          throwsA(isA<OpdsProtocolFailure>()),
        );
      },
    );
  });

  group('search', () {
    const root =
        '<feed xmlns="http://www.w3.org/2005/Atom"><title>root</title>'
        '<link rel="search" type="application/opensearchdescription+xml" '
        'href="/osd"/></feed>';

    test('the description is fetched, and the results come back', () async {
      server = await FakeOpdsServer.start((r) {
        switch (r.uri.path) {
          case '/osd':
            _send(
              r,
              _fixture('jellyfin-search-description.xml').replaceAll(
                'https://jelly.example.org',
                server.origin.toString(),
              ),
              type: 'application/opensearchdescription+xml',
            );
          case '/opds/search':
            _send(r, _feed('found ${r.uri.queryParameters['query']}'));
          default:
            _send(r, root);
        }
      });
      final c = client();
      final feed = await c.root();
      expect(feed.isSearchable, isTrue);
      final results = await c.search(feed, 'hail mary');
      expect(results.title, 'found hail mary');
    });

    test('a feed that carries its own template needs no description', () async {
      server = await FakeOpdsServer.start((r) {
        if (r.uri.path.startsWith('/opds/search/')) {
          _send(r, _feed(Uri.decodeComponent(r.uri.pathSegments.last)));
        } else {
          _send(
            r,
            '<feed xmlns="http://www.w3.org/2005/Atom"><title>root</title>'
            '<link rel="search" type="application/atom+xml" '
            'href="/opds/search/{searchTerms}"/></feed>',
          );
        }
      });
      final c = client();
      final results = await c.search(await c.root(), 'a b');
      expect(results.title, 'a b');
      expect(server.requests, hasLength(2));
    });

    group('when the description does not answer (#1527)', () {
      const fallback = OpdsSearchTemplate('/fallback?query={searchTerms}');

      /// A catalog whose description is [describe]; results come from
      /// `/fallback` and `/opds/search`.
      Future<void> serve(void Function(HttpRequest r) describe) async {
        server = await FakeOpdsServer.start((r) {
          switch (r.uri.path) {
            case '/osd':
              describe(r);
            case '/fallback':
              _send(r, _feed('fallback ${r.uri.queryParameters['query']}'));
            case '/opds/search':
              _send(r, _feed('own ${r.uri.queryParameters['query']}'));
            default:
              _send(r, root);
          }
        });
      }

      Future<String> searched(OpdsClient c) async =>
          (await c.search(await c.root(), 'dante')).title;

      void working(HttpRequest r) => _send(
        r,
        _fixture('jellyfin-search-description.xml')
            .replaceAll('https://jelly.example.org', server.origin.toString()),
        type: 'application/opensearchdescription+xml',
      );

      test('a 404 searches with the fallback', () async {
        await serve((r) => r.response.statusCode = HttpStatus.notFound);
        expect(
          await searched(client(fallbackSearch: fallback)),
          'fallback dante',
        );
      });

      test('a web page is no description either', () async {
        await serve((r) => _send(r, '<html/>', type: 'text/html'));
        expect(
          await searched(client(fallbackSearch: fallback)),
          'fallback dante',
        );
      });

      test('nor is another XML document', () async {
        await serve(
          (r) => _send(r, '<feed xmlns="http://www.w3.org/2005/Atom"/>'),
        );
        expect(
          await searched(client(fallbackSearch: fallback)),
          'fallback dante',
        );
      });

      test('a description with no template to use does too', () async {
        await serve(
          (r) => _send(
            r,
            '<OpenSearchDescription xmlns="http://a9.com/-/spec/opensearch/1.1/">'
            '<Url type="text/html" template="/x?q={searchTerms}"/>'
            '</OpenSearchDescription>',
            type: 'application/opensearchdescription+xml',
          ),
        );
        expect(
          await searched(client(fallbackSearch: fallback)),
          'fallback dante',
        );
      });

      test('a description that works wins', () async {
        await serve(working);
        expect(await searched(client(fallbackSearch: fallback)), 'own dante');
      });

      test('without a fallback the 404 is told as it is', () async {
        await serve((r) => r.response.statusCode = HttpStatus.notFound);
        final c = client();
        await expectLater(
          c.search(await c.root(), 'dante'),
          throwsA(isA<OpdsNotFound>()),
        );
      });

      test(
        'a connection that drops is a network failure, not the fallback',
        () async {
          await serve((r) async => (await r.response.detachSocket()).destroy());
          final c = client(fallbackSearch: fallback);
          await expectLater(
            c.search(await c.root(), 'dante'),
            throwsA(isA<OpdsNetworkFailure>()),
          );
          expect(server.requests.where((q) => q.path == '/fallback'), isEmpty);
        },
      );

      test(
        'an account asked for is an auth failure, not the fallback',
        () async {
          await serve((r) => r.response.statusCode = HttpStatus.unauthorized);
          final c = client(fallbackSearch: fallback);
          await expectLater(
            c.search(await c.root(), 'dante'),
            throwsA(isA<OpdsAuthFailure>()),
          );
          expect(server.requests.where((q) => q.path == '/fallback'), isEmpty);
        },
      );
    });

    test('a catalog with no search says so', () async {
      server = await FakeOpdsServer.start((r) => _send(r, _feed('x')));
      final c = client();
      expect(await c.searchTemplate(await c.root()), isNull);
      await expectLater(
        c.search(await c.root(), 'x'),
        throwsA(isA<OpdsProtocolFailure>()),
      );
    });
  });

  group('a self-signed certificate (#454 rule)', () {
    late String fingerprint;

    SecurityContext context() => SecurityContext()
      ..useCertificateChainBytes(
        File('test/fakes/self_signed_cert.pem').readAsBytesSync(),
      )
      ..usePrivateKeyBytes(
        File('test/fakes/self_signed_key.pem').readAsBytesSync(),
      );

    setUp(() async {
      final body = File('test/fakes/self_signed_cert.pem')
          .readAsStringSync()
          .replaceAll(RegExp('-----[^-]+-----'), '')
          .replaceAll(RegExp(r'\s'), '');
      fingerprint = sha256Fingerprint(base64.decode(body));
      server = await FakeOpdsServer.startSecure(
        context(),
        (r) => _send(r, _feed('secure')),
      );
    });

    test(
      'is refused, and the failure carries the fingerprint to confirm',
      () async {
        await expectLater(
          client().root(),
          throwsA(
            isA<OpdsCertificateFailure>()
                .having((f) => f.fingerprint, 'fingerprint', fingerprint)
                .having((f) => f.host, 'host', '127.0.0.1')
                .having((f) => f.message, 'message', contains(fingerprint)),
          ),
        );
      },
    );

    test('is accepted once its fingerprint is the trusted one', () async {
      final feed = await client(trustedFingerprint: fingerprint).root();
      expect(feed.title, 'secure');
    });

    test(
      'is accepted when the fingerprint is written without colons',
      () async {
        final bare = fingerprint.replaceAll(':', '').toLowerCase();
        expect((await client(trustedFingerprint: bare).root()).title, 'secure');
      },
    );

    test('is still refused for another fingerprint', () async {
      final other = fingerprint.replaceFirst(RegExp('^..'), '00');
      await expectLater(
        client(trustedFingerprint: other).root(),
        throwsA(
          isA<OpdsCertificateFailure>().having(
            (f) => f.fingerprint,
            'fingerprint',
            fingerprint,
          ),
        ),
      );
    });

    test(
      'a redirect from a trusted host to another host is not trusted',
      () async {
        // The trusted server answers over TLS and sends the client to
        // "localhost" on the same TLS port: another host name, so the
        // fingerprint confirmed for 127.0.0.1 is not accepted there.
        await server.close();
        late final FakeOpdsServer redirecting;
        redirecting = await FakeOpdsServer.startSecure(context(), (r) async {
          if (r.uri.path == '/opds') {
            _redirect(r, 'https://localhost:${redirecting.origin.port}/next');
          } else {
            _send(r, _feed('x'));
          }
        });
        server = redirecting;
        await expectLater(
          client(trustedFingerprint: fingerprint).root(),
          throwsA(
            isA<OpdsCertificateFailure>()
                .having((f) => f.host, 'host', 'localhost')
                .having((f) => f.fingerprint, 'fingerprint', isNull),
          ),
        );
      },
    );
  });
}
