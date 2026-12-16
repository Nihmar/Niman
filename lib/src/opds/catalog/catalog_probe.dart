import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_address.dart';
import 'package:niman/src/opds/catalog/catalog_probe_result.dart';
import 'package:niman/src/opds/opds_client.dart';
import 'package:niman/src/opds/opds_credentials.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/opds_feed.dart';
import 'package:niman/src/opds/opds_link.dart';

/// Tries a catalog's address before it is kept: the root feed is fetched
/// with the OPDS client and the answer says what is there (#1520).
final class CatalogProbe {
  /// A probe that waits [timeout] for each answer.
  const new({this.timeout = const Duration(seconds: 15)});

  /// How long to wait for a connection and for each answer.
  final Duration timeout;

  /// What the catalog at [typed] is.
  ///
  /// The feed is first asked for without an account, so that "the catalog
  /// asks for one" is known rather than guessed. Only if it does, and a
  /// [user] and a [password] are given, are they sent (to that origin only,
  /// as the client does). [trustedFingerprint] is the one certificate
  /// accepted when the device cannot verify the server's.
  ///
  /// When the root is OPDS 1.2 and links to the same catalog in OPDS 2.0 on
  /// its own origin, and that answers as a feed, the catalog found is the
  /// 2.0 one: its address is the result's, whatever was typed.
  ///
  /// Never throws: every failure is a [CatalogProbeResult].
  Future<CatalogProbeResult> probe(
    String typed, {
    String user = '',
    String? password,
    String? trustedFingerprint,
  }) async {
    final CatalogAddress typedAddress;
    try {
      typedAddress = CatalogAddress.parse(typed);
    } on CatalogAddressException catch (e) {
      return CatalogInvalidAddress(e.problem);
    }
    final account = user.isNotEmpty && password != null
        ? OpdsCredentials(username: user, password: password)
        : null;
    var address = typedAddress;
    OpdsFeed? feed;
    var credentialsNeeded = false;
    try {
      feed = await _root(address, null, trustedFingerprint);
    } on OpdsAuthFailure catch (e) {
      // An account is of no use when the catalog signs in another way.
      if (account == null || e.unsupportedSignIn) {
        return _failed(address, e, trustedFingerprint, user);
      }
      credentialsNeeded = true;
    } on OpdsFailure catch (e) {
      return _failed(address, e, trustedFingerprint, user);
    }
    if (credentialsNeeded) {
      try {
        feed = await _root(address, account, trustedFingerprint);
      } on OpdsFailure catch (e) {
        return _failed(address, e, trustedFingerprint, user, withAccount: true);
      }
    }
    final preferred = await _preferred(
      address,
      feed!,
      credentialsNeeded ? account : null,
      trustedFingerprint,
    );
    if (preferred != null) {
      address = preferred.address;
      feed = preferred.feed;
    }
    return CatalogFound(
      address: address,
      title: feed.title,
      credentialsNeeded: credentialsNeeded,
      searchable: feed.isSearchable,
      trustedFingerprint: trustedFingerprint,
      user: user,
    );
  }

  /// The same catalog in OPDS 2.0, when the feed [feed] read at [address] is
  /// not that and links to it: a link of type `application/opds+json` that is
  /// an alternate (or the feed's own) on the catalog's origin. Null when
  /// there is none, or when it does not answer as a feed. The address is
  /// never guessed.
  Future<({CatalogAddress address, OpdsFeed feed})?> _preferred(
    CatalogAddress address,
    OpdsFeed feed,
    OpdsCredentials? account,
    String? trustedFingerprint,
  ) async {
    for (final link in feed.links) {
      if (!_isJsonAlternate(link, address, feed)) continue;
      final CatalogAddress candidate;
      try {
        candidate = CatalogAddress.parse(link.url.toString());
      } on CatalogAddressException {
        continue;
      }
      try {
        final better = await _root(candidate, account, trustedFingerprint);
        return (address: candidate, feed: better);
      } on OpdsFailure {
        continue;
      }
    }
    return null;
  }

  static bool _isJsonAlternate(
    OpdsLink link,
    CatalogAddress address,
    OpdsFeed feed,
  ) =>
      (link.type ?? '').toLowerCase().startsWith('application/opds+json') &&
      (link.hasRel('alternate') || link.hasRel('self')) &&
      !link.isTemplate &&
      Catalog.originOf(link.url) == Catalog.originOf(address.uri) &&
      link.url != address.uri &&
      link.url != feed.url;

  Future<OpdsFeed> _root(
    CatalogAddress address,
    OpdsCredentials? account,
    String? trustedFingerprint,
  ) async {
    final client = OpdsClient(
      catalog: address.uri,
      credentials: account,
      trustedFingerprint: trustedFingerprint,
      timeout: timeout,
    );
    try {
      return await client.root();
    } finally {
      client.close();
    }
  }

  CatalogProbeResult _failed(
    CatalogAddress address,
    OpdsFailure failure,
    String? trustedFingerprint,
    String user, {
    bool withAccount = false,
  }) {
    return switch (failure) {
      OpdsAuthFailure(credentialsSent: true) => CatalogCredentialsRefused(
        address: address,
        trustedFingerprint: trustedFingerprint,
        user: user,
      ),
      // The catalog said how to sign in, and it is not by user and password:
      // an account would be of no use, so none is asked for.
      OpdsAuthFailure(unsupportedSignIn: true) => CatalogNotOpds(
        address: address,
        detail: CatalogNotOpds.unsupportedSignIn,
        trustedFingerprint: trustedFingerprint,
        user: user,
      ),
      // The second try carried the account and the catalog still did not
      // take it: it asks for a sign-in other than Basic.
      OpdsAuthFailure() when withAccount => CatalogNotOpds(
        address: address,
        detail: CatalogNotOpds.unsupportedSignIn,
        trustedFingerprint: trustedFingerprint,
        user: user,
      ),
      OpdsAuthFailure(:final catalogTitle) => CatalogNeedsCredentials(
        address: address,
        title: catalogTitle,
        trustedFingerprint: trustedFingerprint,
        user: user,
      ),
      OpdsCertificateFailure(:final host, :final fingerprint) =>
        CatalogUntrustedCertificate(
          address: address,
          host: host,
          fingerprint: fingerprint,
          trustedFingerprint: trustedFingerprint,
          user: user,
        ),
      OpdsNotFound() => CatalogNotFound(
        address: address,
        trustedFingerprint: trustedFingerprint,
        user: user,
      ),
      // A probe writes nothing; the case only keeps the switch whole.
      OpdsNetworkFailure() || OpdsStorageFailure() => CatalogUnreachable(
        address: address,
        detail: failure.message,
        trustedFingerprint: trustedFingerprint,
        user: user,
      ),
      // A server that answered something else than a feed is not a catalog;
      // one that never answered (a TLS handshake that failed) is not there.
      OpdsProtocolFailure(status: null) => CatalogUnreachable(
        address: address,
        detail: failure.message,
        trustedFingerprint: trustedFingerprint,
        user: user,
      ),
      OpdsProtocolFailure() || OpdsParseFailure() => CatalogNotOpds(
        address: address,
        detail: failure.message,
        trustedFingerprint: trustedFingerprint,
        user: user,
      ),
    };
  }
}
