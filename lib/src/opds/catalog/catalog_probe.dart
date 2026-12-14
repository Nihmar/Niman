import 'package:niman/src/opds/catalog/catalog_address.dart';
import 'package:niman/src/opds/catalog/catalog_probe_result.dart';
import 'package:niman/src/opds/opds_client.dart';
import 'package:niman/src/opds/opds_credentials.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/opds_feed.dart';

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
  /// Never throws: every failure is a [CatalogProbeResult].
  Future<CatalogProbeResult> probe(
    String typed, {
    String user = '',
    String? password,
    String? trustedFingerprint,
  }) async {
    final CatalogAddress address;
    try {
      address = CatalogAddress.parse(typed);
    } on CatalogAddressException catch (e) {
      return CatalogInvalidAddress(e.problem);
    }
    final account = user.isNotEmpty && password != null
        ? OpdsCredentials(username: user, password: password)
        : null;
    OpdsFeed? feed;
    var credentialsNeeded = false;
    try {
      feed = await _root(address, null, trustedFingerprint);
    } on OpdsAuthFailure catch (e) {
      if (account == null) return _failed(address, e, trustedFingerprint, user);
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
    return CatalogFound(
      address: address,
      title: feed!.title,
      credentialsNeeded: credentialsNeeded,
      searchable: feed.isSearchable,
      trustedFingerprint: trustedFingerprint,
      user: user,
    );
  }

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
      // The second try carried the account and the catalog still did not
      // take it: it asks for a sign-in other than Basic.
      OpdsAuthFailure() when withAccount => CatalogNotOpds(
        address: address,
        detail: 'the catalog asks for a sign-in this app does not speak',
        trustedFingerprint: trustedFingerprint,
        user: user,
      ),
      OpdsAuthFailure() => CatalogNeedsCredentials(
        address: address,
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
