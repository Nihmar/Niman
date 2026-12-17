// The XML bodies are written as adjacent literals, one element a line.
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/opds/catalog/catalog_probe.dart';
import 'package:niman/src/opds/catalog/catalog_probe_result.dart';

import '../fakes/fake_opds_server.dart';

const _atom = 'application/atom+xml;profile=opds-catalog';
const _json = 'application/opds+json';

String _atomRoot(String title, {String links = ''}) =>
    '<feed xmlns="http://www.w3.org/2005/Atom"><title>$title</title>$links</feed>';

String _jsonLink(String rel, String href) =>
    '<link rel="$rel" type="$_json" href="$href"/>';

const _v2 =
    '{"metadata":{"title":"Catalog v2"},'
    '"links":[{"rel":"search","href":"/v2/search{?query}","templated":true}],'
    '"publications":[]}';

void _send(HttpRequest r, String body, String type) {
  r.response.headers.contentType = ContentType.parse(type);
  r.response.write(body);
}

bool _hasAccount(HttpRequest r) =>
    r.headers.value(HttpHeaders.authorizationHeader) ==
    'Basic ${base64.encode(utf8.encode('reader:secret'))}';

void main() {
  late FakeOpdsServer server;
  late FakeOpdsServer other;
  var otherStarted = false;
  const probe = CatalogProbe(timeout: Duration(seconds: 3));

  tearDown(() async {
    await server.close();
    if (otherStarted) await other.close();
    otherStarted = false;
  });

  group('a catalog that offers both versions', () {
    test('is added at the OPDS 2.0 address its 1.2 root links to', () async {
      server = await FakeOpdsServer.start((r) {
        if (r.uri.path == '/v2/catalog') return _send(r, _v2, _json);
        _send(
          r,
          _atomRoot('Catalog v1', links: _jsonLink('alternate', '/v2/catalog')),
          _atom,
        );
      });
      final found =
          await probe.probe('${server.url('/v1/catalog')}') as CatalogFound;
      expect(found.address.uri, server.url('/v2/catalog'));
      expect(found.title, 'Catalog v2');
      expect(found.searchable, isTrue);
    });

    test('a self link of that type is as good as an alternate', () async {
      server = await FakeOpdsServer.start((r) {
        if (r.uri.path == '/v2/catalog') return _send(r, _v2, _json);
        _send(
          r,
          _atomRoot('Catalog v1', links: _jsonLink('self', '/v2/catalog')),
          _atom,
        );
      });
      final found =
          await probe.probe('${server.url('/v1/catalog')}') as CatalogFound;
      expect(found.address.uri.path, '/v2/catalog');
    });

    test(
      'is kept as typed when the 2.0 address does not answer a feed',
      () async {
        server = await FakeOpdsServer.start((r) {
          if (r.uri.path == '/v2/catalog') {
            return _send(r, '<html></html>', 'text/html');
          }
          _send(
            r,
            _atomRoot(
              'Catalog v1',
              links: _jsonLink('alternate', '/v2/catalog'),
            ),
            _atom,
          );
        });
        final found =
            await probe.probe('${server.url('/v1/catalog')}') as CatalogFound;
        expect(found.address.uri, server.url('/v1/catalog'));
        expect(found.title, 'Catalog v1');
      },
    );

    test('is kept as typed when the 2.0 address is not found', () async {
      server = await FakeOpdsServer.start((r) {
        if (r.uri.path == '/v2/catalog') {
          r.response.statusCode = HttpStatus.notFound;
          return;
        }
        _send(
          r,
          _atomRoot('Catalog v1', links: _jsonLink('alternate', '/v2/catalog')),
          _atom,
        );
      });
      final found =
          await probe.probe('${server.url('/v1/catalog')}') as CatalogFound;
      expect(found.address.uri.path, '/v1/catalog');
    });

    test('never follows a link to another origin', () async {
      other = await FakeOpdsServer.start((r) => _send(r, _v2, _json));
      otherStarted = true;
      server = await FakeOpdsServer.start(
        (r) => _send(
          r,
          _atomRoot(
            'Catalog v1',
            links: _jsonLink('alternate', '${other.url('/v2/catalog')}'),
          ),
          _atom,
        ),
      );
      final found =
          await probe.probe('${server.url('/v1/catalog')}') as CatalogFound;
      expect(found.address.uri.path, '/v1/catalog');
      expect(other.requests, isEmpty);
    });

    test('is not guessed: no link, no second request', () async {
      server = await FakeOpdsServer.start(
        (r) => _send(r, _atomRoot('Catalog v1'), _atom),
      );
      final found = await probe.probe(
        '${server.url('/opds/v1.2/catalog')}',
      ) as CatalogFound;
      expect(found.address.uri.path, '/opds/v1.2/catalog');
      expect(server.requests, hasLength(1));
    });

    test('asked for at the 2.0 address, it is read once', () async {
      server = await FakeOpdsServer.start((r) {
        _send(
          r,
          jsonEncode({
            'metadata': {'title': 'Catalog v2'},
            'links': [
              {'rel': 'self', 'href': r.uri.toString(), 'type': _json},
              {'rel': 'alternate', 'href': r.uri.toString(), 'type': _json},
            ],
          }),
          _json,
        );
      });
      final found =
          await probe.probe('${server.url('/v2/catalog')}') as CatalogFound;
      expect(found.title, 'Catalog v2');
      expect(server.requests, hasLength(1));
    });

    test('the account that opened the 1.2 root opens the 2.0 one', () async {
      server = await FakeOpdsServer.start((r) {
        if (!_hasAccount(r)) {
          r.response.statusCode = HttpStatus.unauthorized;
          r.response.headers.set(
            HttpHeaders.wwwAuthenticateHeader,
            'Basic realm="x"',
          );
          return;
        }
        if (r.uri.path == '/v2/catalog') return _send(r, _v2, _json);
        _send(
          r,
          _atomRoot('Catalog v1', links: _jsonLink('alternate', '/v2/catalog')),
          _atom,
        );
      });
      final found = await probe.probe(
        '${server.url('/v1/catalog')}',
        user: 'reader',
        password: 'secret',
      ) as CatalogFound;
      expect(found.address.uri.path, '/v2/catalog');
      expect(found.credentialsNeeded, isTrue);
      expect(found.user, 'reader');
    });

    test(
      'an account given to an open catalog is not sent to the 2.0 one',
      () async {
        server = await FakeOpdsServer.start((r) {
          if (r.uri.path == '/v2/catalog') return _send(r, _v2, _json);
          _send(
            r,
            _atomRoot(
              'Catalog v1',
              links: _jsonLink('alternate', '/v2/catalog'),
            ),
            _atom,
          );
        });
        await probe.probe(
          '${server.url('/v1/catalog')}',
          user: 'reader',
          password: 'secret',
        );
        expect(server.requests.every((q) => q.authorization == null), isTrue);
      },
    );
  });
}
