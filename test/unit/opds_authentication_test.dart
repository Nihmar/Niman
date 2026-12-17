// The JSON bodies are written as adjacent literals.
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/opds/catalog/catalog_probe.dart';
import 'package:niman/src/opds/catalog/catalog_probe_result.dart';
import 'package:niman/src/opds/opds_auth_document.dart';
import 'package:niman/src/opds/opds_client.dart';
import 'package:niman/src/opds/opds_credentials.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_opds_server.dart';

const _authType = 'application/opds-authentication+json';
const _oldAuthType = 'application/vnd.opds.authentication.v1.0+json';
const _feedType = 'application/opds+json';

String _fixture(String name) =>
    File(p.join('test', 'fixtures', 'opds', name)).readAsStringSync();

const _basicDocument =
    '{"id":"https://cat.example/auth","title":"Example catalog",'
    '"authentication":[{"type":"http://opds-spec.org/auth/basic"}]}';

const _oauthDocument =
    '{"id":"https://cat.example/auth","title":"Example catalog",'
    '"authentication":[{"type":"http://opds-spec.org/auth/oauth/password",'
    '"links":[{"rel":"authenticate","href":"https://cat.example/token"}]}]}';

const _feed = '{"metadata":{"title":"Example"},"publications":[]}';

const _account = OpdsCredentials(username: 'reader', password: 'p4ss/word');

bool _hasAccount(HttpRequest r) =>
    r.headers.value(HttpHeaders.authorizationHeader) ==
    'Basic ${base64.encode(utf8.encode('reader:p4ss/word'))}';

void _send(HttpRequest r, String body, {String type = _feedType}) {
  r.response.headers.contentType = ContentType.parse(type);
  r.response.write(body);
}

/// A 401 whose body is [document], with no `WWW-Authenticate`.
void _refuse(
  HttpRequest r,
  String document, {
  String type = _authType,
  Map<String, String> headers = const {},
}) {
  r.response.statusCode = HttpStatus.unauthorized;
  r.response.headers.contentType = ContentType.parse(type);
  headers.forEach(r.response.headers.set);
  r.response.write(document);
}

void main() {
  late FakeOpdsServer server;
  late FakeOpdsServer other;
  var otherStarted = false;

  tearDown(() async {
    await server.close();
    if (otherStarted) await other.close();
    otherStarted = false;
  });

  OpdsClient client({OpdsCredentials? credentials}) {
    final made = OpdsClient(
      catalog: server.url('/opds/v2/catalog'),
      credentials: credentials,
      timeout: const Duration(seconds: 5),
    );
    addTearDown(made.close);
    return made;
  }

  Future<OpdsAuthFailure> failure(Future<Object?> read) async {
    try {
      await read;
    } on OpdsAuthFailure catch (e) {
      return e;
    }
    fail('the read did not fail with an OpdsAuthFailure');
  }

  group('an authentication document with no WWW-Authenticate', () {
    for (final type in [_authType, _oldAuthType]) {
      test('offering Basic is answered with the account ($type)', () async {
        server = await FakeOpdsServer.start((r) {
          if (_hasAccount(r)) return _send(r, _feed);
          _refuse(r, _basicDocument, type: type);
        });
        final feed = await client(credentials: _account).root();
        expect(feed.title, 'Example');
        expect(server.requests, hasLength(2));
        expect(server.requests.first.authorization, isNull);
      });
    }

    test('Komga: the real document and the real header', () async {
      server = await FakeOpdsServer.start((r) {
        if (_hasAccount(r)) return _send(r, _feed);
        _refuse(
          r,
          _fixture('komga2-authentication.json'),
          headers: {HttpHeaders.wwwAuthenticateHeader: 'Basic realm="Realm"'},
        );
      });
      expect((await client(credentials: _account).root()).title, 'Example');
    });

    test('without an account the failure names the catalog', () async {
      server = await FakeOpdsServer.start(
        (r) => _refuse(r, _fixture('komga2-authentication.json')),
      );
      final refused = await failure(client().root());
      expect(refused.credentialsSent, isFalse);
      expect(refused.unsupportedSignIn, isFalse);
      expect(refused.catalogTitle, 'Komga');
      expect(server.requests, hasLength(1));
    });

    test('a refused account is refused, not asked for again', () async {
      server = await FakeOpdsServer.start((r) => _refuse(r, _basicDocument));
      final refused = await failure(client(credentials: _account).root());
      expect(refused.credentialsSent, isTrue);
      expect(server.requests, hasLength(2));
    });

    test('offering only OAuth is a sign-in this app does not speak', () async {
      server = await FakeOpdsServer.start((r) => _refuse(r, _oauthDocument));
      final refused = await failure(client(credentials: _account).root());
      expect(refused.unsupportedSignIn, isTrue);
      expect(refused.credentialsSent, isFalse);
      expect(server.requests, hasLength(1));
      expect(server.requests.single.authorization, isNull);
    });

    test(
      'a Basic header wins over a document that offers only OAuth',
      () async {
        server = await FakeOpdsServer.start((r) {
          if (_hasAccount(r)) return _send(r, _feed);
          _refuse(
            r,
            _oauthDocument,
            headers: {HttpHeaders.wwwAuthenticateHeader: 'Basic realm="x"'},
          );
        });
        expect((await client(credentials: _account).root()).title, 'Example');
      },
    );

    test('a 401 that is not a document is as before', () async {
      server = await FakeOpdsServer.start((r) {
        r.response.statusCode = HttpStatus.unauthorized;
        _send(r, '{"error":"no"}');
      });
      final refused = await failure(client(credentials: _account).root());
      expect(refused.unsupportedSignIn, isFalse);
      expect(refused.catalogTitle, isNull);
      expect(server.requests, hasLength(1));
    });

    test('the failure carries no credential and no path', () async {
      server = await FakeOpdsServer.start((r) => _refuse(r, _basicDocument));
      final refused = await failure(client(credentials: _account).root());
      expect(refused.message, isNot(contains('p4ss')));
      expect(refused.message, isNot(contains('/opds')));
      expect('$refused', isNot(contains('reader')));
    });
  });

  group('a link to the document', () {
    test('in a Link header is fetched, without the account', () async {
      server = await FakeOpdsServer.start((r) {
        if (r.uri.path == '/auth') {
          return _send(r, _basicDocument, type: _authType);
        }
        if (_hasAccount(r)) return _send(r, _feed);
        r.response.statusCode = HttpStatus.unauthorized;
        r.response.headers.set(
          'link',
          '<${server.url('/auth')}>; rel="http://opds-spec.org/auth/document"; '
              'type="$_authType"',
        );
      });
      expect((await client(credentials: _account).root()).title, 'Example');
      final auth = server.requests.firstWhere((q) => q.path == '/auth');
      expect(auth.authorization, isNull);
    });

    test('a relative one resolves against the address', () async {
      server = await FakeOpdsServer.start((r) {
        if (r.uri.path == '/opds/v2/auth') {
          return _send(r, _oauthDocument, type: _authType);
        }
        r.response.statusCode = HttpStatus.unauthorized;
        r.response.headers.set(
          'link',
          '<auth>; rel="http://opds-spec.org/auth/document"',
        );
      });
      final refused = await failure(client(credentials: _account).root());
      expect(refused.unsupportedSignIn, isTrue);
    });

    test('in the links of a feed that is the body of the 401', () async {
      server = await FakeOpdsServer.start((r) {
        if (r.uri.path == '/auth') {
          return _send(r, _basicDocument, type: _authType);
        }
        if (_hasAccount(r)) return _send(r, _feed);
        r.response.statusCode = HttpStatus.unauthorized;
        _send(
          r,
          jsonEncode({
            'metadata': {'title': 'Sign in'},
            'links': [
              {
                'rel': 'http://opds-spec.org/auth/document',
                'href': '/auth',
                'type': _authType,
              },
            ],
          }),
        );
      });
      expect((await client(credentials: _account).root()).title, 'Example');
    });

    test('on another origin is not followed', () async {
      other = await FakeOpdsServer.start(
        (r) => _send(r, _basicDocument, type: _authType),
      );
      otherStarted = true;
      server = await FakeOpdsServer.start((r) {
        r.response.statusCode = HttpStatus.unauthorized;
        r.response.headers.set(
          'link',
          '<${other.url('/auth')}>; rel="http://opds-spec.org/auth/document"',
        );
      });
      final refused = await failure(client(credentials: _account).root());
      expect(refused.catalogTitle, isNull);
      expect(other.requests, isEmpty);
      expect(server.requests, hasLength(1));
    });
  });

  group('the account stays with the catalog', () {
    test(
      'a document that offers Basic does not send it to another host',
      () async {
        other = await FakeOpdsServer.start((r) {
          if (r.uri.path == '/feed') return _refuse(r, _basicDocument);
          _send(r, _feed);
        });
        otherStarted = true;
        server = await FakeOpdsServer.start(
          (r) => r.response
            ..statusCode = HttpStatus.found
            ..headers.set(HttpHeaders.locationHeader, '${other.url('/feed')}'),
        );
        final refused = await failure(client(credentials: _account).root());
        expect(refused.credentialsSent, isFalse);
        expect(other.requests.single.authorization, isNull);
      },
    );
  });

  group('parsing the document', () {
    test('Komga real one', () {
      final document = OpdsAuthDocument.tryParse(
        utf8.encode(_fixture('komga2-authentication.json')),
      )!;
      expect(document.title, 'Komga');
      expect(document.flows, [OpdsAuthDocument.basic]);
      expect(document.offersBasic, isTrue);
    });

    test('a feed is no document', () {
      expect(OpdsAuthDocument.tryParse(utf8.encode(_feed)), isNull);
      expect(OpdsAuthDocument.tryParse(utf8.encode('nope')), isNull);
    });

    test('both media types are the document type', () {
      expect(OpdsAuthDocument.isMediaType('$_authType; charset=utf-8'), isTrue);
      expect(OpdsAuthDocument.isMediaType(_oldAuthType), isTrue);
      expect(OpdsAuthDocument.isMediaType('application/json'), isFalse);
    });
  });

  group('the probe', () {
    const probe = CatalogProbe(timeout: Duration(seconds: 3));

    test('answers a document that offers Basic with the account', () async {
      server = await FakeOpdsServer.start((r) {
        if (_hasAccount(r)) return _send(r, _feed);
        _refuse(r, _basicDocument);
      });
      final found = await probe.probe(
        '${server.url('/opds')}',
        user: 'reader',
        password: 'p4ss/word',
      ) as CatalogFound;
      expect(found.credentialsNeeded, isTrue);
      expect(found.title, 'Example');
    });

    test(
      'names the catalog by its document when it needs an account',
      () async {
        server = await FakeOpdsServer.start((r) => _refuse(r, _basicDocument));
        final result = await probe.probe(
          '${server.url('/opds')}',
        ) as CatalogNeedsCredentials;
        expect(result.title, 'Example catalog');
      },
    );

    for (final withAccount in [false, true]) {
      test('says an OAuth-only catalog is not one it speaks '
          '(account: $withAccount)', () async {
        server = await FakeOpdsServer.start((r) => _refuse(r, _oauthDocument));
        final result = await probe.probe(
          '${server.url('/opds')}',
          user: withAccount ? 'reader' : '',
          password: withAccount ? 'p4ss/word' : null,
        );
        expect(
          (result as CatalogNotOpds).detail,
          CatalogNotOpds.unsupportedSignIn,
        );
        expect(server.requests, hasLength(1));
      });
    }
  });
}
