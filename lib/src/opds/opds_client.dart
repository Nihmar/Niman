/// Reading an OPDS catalog.
library;

import 'dart:convert';
import 'dart:io';

import 'package:niman/src/opds/opds_credentials.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/opds_feed.dart';
import 'package:niman/src/opds/opds_feed_parser.dart';
import 'package:niman/src/opds/opds_search_description.dart';
import 'package:niman/src/opds/opds_search_template.dart';
import 'package:niman/src/opds/opds_transport.dart';

/// A client for one catalog: it fetches feeds and parses them on a
/// background isolate, so a large feed does not hold up the UI.
final class OpdsClient {
  /// A client for the catalog whose root is [catalog] (`http` or `https`).
  ///
  /// [credentials] answer the catalog's Basic challenge; they are sent to
  /// the catalog's own origin only. [trustedFingerprint] is the one
  /// certificate (SHA-256) accepted for its host when the device cannot
  /// verify it: without it, a self-signed catalog fails with an
  /// [OpdsCertificateFailure] that carries the fingerprint to confirm.
  /// A feed larger than [maxBytes] is refused.
  ///
  /// [fallbackSearch] is the template to search with when the catalog's own
  /// OpenSearch description is not there (404) or is no description: a
  /// catalog whose server is known to have lost it (#1527). A description
  /// that works wins, and any other failure is told as it is.
  new({
    required Uri catalog,
    OpdsCredentials? credentials,
    String? trustedFingerprint,
    HttpClient? httpClient,
    Duration timeout = const Duration(seconds: 30),
    int maxBytes = 32 * 1024 * 1024,
    this.fallbackSearch,
  }) : catalog = _checked(catalog),
       _transport = OpdsTransport(
         catalog: catalog,
         credentials: credentials,
         trustedFingerprint: trustedFingerprint,
         httpClient: httpClient,
         timeout: timeout,
         maxBytes: maxBytes,
       );

  /// The catalog's root address.
  final Uri catalog;

  /// What to search with when the catalog's own description does not answer.
  final OpdsSearchTemplate? fallbackSearch;

  final OpdsTransport _transport;

  static Uri _checked(Uri url) {
    if (url.scheme != 'http' && url.scheme != 'https') {
      throw ArgumentError.value(url.scheme, 'catalog', 'needs http or https');
    }
    if (url.host.isEmpty) throw ArgumentError('The catalog URL has no host');
    if (url.userInfo.isNotEmpty) {
      throw ArgumentError('Credentials belong in credentials, not the URL');
    }
    return url;
  }

  /// Closes the connections.
  void close() => _transport.close();

  /// The catalog's root feed.
  Future<OpdsFeed> root() => feed(catalog);

  /// The feed at [url], parsed on a background isolate.
  ///
  /// Throws an [OpdsFailure]: [OpdsAuthFailure] when the catalog wants an
  /// account (or refused the one given), [OpdsCertificateFailure] for an
  /// untrusted certificate, [OpdsParseFailure] when the answer is not a
  /// feed.
  Future<OpdsFeed> feed(Uri url) async {
    final response = await _transport.get(url);
    final type = (response.contentType ?? '').toLowerCase();
    if (type == 'text/html' || type == 'application/xhtml+xml') {
      throw const OpdsParseFailure(
        'the address answered with a web page, not an OPDS feed',
      );
    }
    return await OpdsFeedParser.parseInBackground(
      response.bytes,
      response.url,
      contentType: response.contentType,
    );
  }

  /// The template to search [from]'s catalog with, or null when it cannot
  /// be searched: the one the feed carries, else the best of its OpenSearch
  /// description (fetched here), else [fallbackSearch] when that description
  /// is not found, is no description, or has no template to use.
  Future<OpdsSearchTemplate?> searchTemplate(OpdsFeed from) async {
    final own = from.searchTemplate;
    if (own != null) return own;
    final description = from.searchDescription;
    if (description == null) return null;
    try {
      final response = await _transport.get(description);
      final best = OpdsSearchDescription.parse(
        utf8.decode(response.bytes, allowMalformed: true),
      ).best;
      return best ?? fallbackSearch;
    } on OpdsNotFound {
      if (fallbackSearch == null) rethrow;
      return fallbackSearch;
    } on OpdsParseFailure {
      if (fallbackSearch == null) rethrow;
      return fallbackSearch;
    }
  }

  /// The feed of results for [terms], searching the catalog [from] belongs
  /// to. Throws [OpdsProtocolFailure] when the catalog has no search.
  Future<OpdsFeed> search(OpdsFeed from, String terms) async {
    final template = await searchTemplate(from);
    if (template == null) {
      throw const OpdsProtocolFailure('the catalog has no search');
    }
    return await feed(template.expand(terms, from.url));
  }
}
