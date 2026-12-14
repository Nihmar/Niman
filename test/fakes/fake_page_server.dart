import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/opds/opds_entry_kind.dart';
import 'package:niman/src/opds/opds_page_stream.dart';

import 'comic_builder.dart';
import 'fake_opds_server.dart';

/// One page asked of a [FakePageServer]: which, how wide it was asked, and
/// with what account.
typedef FakePageRequest = ({int page, int? width, String? authorization});

/// A catalog that serves the pages of a comic, one picture at a time
/// (#1526): `/pages/<n>?w=<width>`, a PNG as wide as asked and no wider than
/// [width], [height] to [width] in shape.
final class FakePageServer {
  new _(this.server, this.pages, this.width, this.height, this.account);

  /// Serves [pages] pages of [width] by [height] pixels. With [account] the
  /// pages are served only to the Basic header it is.
  static Future<FakePageServer> start({
    int pages = 6,
    int width = 400,
    int height = 600,
    String? account,
  }) async {
    late FakePageServer self;
    final server = await FakeOpdsServer.start(
      (request) => self._answer(request),
    );
    return self = FakePageServer._(server, pages, width, height, account);
  }

  final FakeOpdsServer server;

  /// The Basic header the pages are served to, or null for any; a test changes
  /// it to change the password.
  String? account;

  /// How many pages there are.
  final int pages;

  /// The width a page is stored at.
  final int width;

  /// The height a page is stored at.
  final int height;

  /// Every page asked for, in the order the requests came.
  final List<FakePageRequest> asked = [];

  /// The pages whose answer waits for the gate to be completed.
  final Map<int, Completer<void>> gates = {};

  /// What a page is answered with instead of its picture, by page.
  final Map<int, int> statuses = {};

  /// What a page is answered with as 200 instead of its picture, by page: a
  /// sign-in page, say.
  final Map<int, String> bodies = {};

  /// How many requests are being served right now, and the most at once.
  int inFlight = 0;
  int mostInFlight = 0;

  /// The catalog's root address.
  Uri get catalog => server.url('/opds');

  /// The template the pages' links write.
  String get template => '/pages/{pageNumber}?w={maxWidth}';

  /// The pages asked for, by number.
  List<int> get askedPages => [for (final r in asked) r.page];

  /// An OPDS 2.0 feed with one comic, as Komga writes it: no acquisition, and
  /// a link to the manifest of pictures, which this serves at
  /// `/books/1/manifest` (its pages' addresses relative to it).
  String get jsonFeed => jsonEncode({
    'metadata': {'title': 'Comics'},
    'links': [
      {
        'rel': 'self',
        'href': server.url('/opds2').toString(),
        'type': 'application/opds+json',
      },
    ],
    'publications': [
      {
        'metadata': {
          'identifier': 'urn:comic:json',
          'title': 'Moon Tales',
          'author': ['Ada Rossi'],
        },
        'links': [
          {
            'rel': 'self',
            'href': server.url('/books/1/manifest').toString(),
            'type': 'application/divina+json',
          },
        ],
        'images': [
          {'href': server.url('/pages/0').toString(), 'type': 'image/png'},
        ],
      },
    ],
  });

  Future<void> _answer(HttpRequest request) async {
    if (request.uri.path == '/books/1/manifest') {
      request.response.headers.contentType = ContentType.parse(
        'application/divina+json',
      );
      request.response.write(
        jsonEncode({
          'metadata': {'title': 'Moon Tales'},
          'readingOrder': [
            for (var i = 0; i < pages; i++)
              {
                'href': '../../pages/$i',
                'type': 'image/png',
                'width': width,
                'height': height,
              },
          ],
        }),
      );
      return;
    }
    final match = RegExp(r'^/pages/(\d+)$').firstMatch(request.uri.path);
    if (match == null) {
      request.response.statusCode = HttpStatus.notFound;
      return;
    }
    final page = int.parse(match.group(1)!);
    final authorization = request.headers.value(
      HttpHeaders.authorizationHeader,
    );
    final asked = int.tryParse(request.uri.queryParameters['w'] ?? '');
    this.asked.add((page: page, width: asked, authorization: authorization));
    inFlight++;
    if (inFlight > mostInFlight) mostInFlight = inFlight;
    try {
      final gate = gates[page];
      if (gate != null) await gate.future;
      if (account != null && authorization != account) {
        request.response
          ..statusCode = HttpStatus.unauthorized
          ..headers.set(HttpHeaders.wwwAuthenticateHeader, 'Basic realm="x"');
        return;
      }
      final status = statuses[page];
      if (status != null) {
        request.response.statusCode = status;
        return;
      }
      final text = bodies[page];
      if (text != null) {
        request.response.headers.contentType = ContentType.html;
        request.response.write(text);
        return;
      }
      if (page >= pages) {
        request.response.statusCode = HttpStatus.notFound;
        return;
      }
      final wide = asked == null || asked > width ? width : asked;
      request.response.headers.contentType = ContentType('image', 'png');
      request.response.add(testPng(wide, (wide * height / width).round()));
    } finally {
      inFlight--;
    }
  }

  /// The entry of a comic of [count] pages (the server's own by default),
  /// whose pages this serves; [lastRead] is what its link says was read last.
  OpdsEntry entry({
    String id = 'urn:comic:1',
    int? count,
    String? template,
    int? lastRead,
  }) => OpdsEntry(
    id: id,
    title: 'Saga',
    kind: OpdsEntryKind.acquisition,
    pageStream: OpdsPageTemplate(
      template: template ?? this.template,
      base: catalog,
      count: count ?? pages,
      lastRead: lastRead,
    ),
  );

  Future<void> close() => server.close();
}
