/// What trying a catalog's address found.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/opds/catalog/catalog_address.dart';

/// The answer of `CatalogProbe`: one of the final classes below.
@immutable
sealed class CatalogProbeResult {
  const new();
}

/// The address is not one a catalog can have.
final class CatalogInvalidAddress extends CatalogProbeResult {
  /// An address that failed for [problem].
  const new(this.problem);

  /// Why.
  final CatalogAddressProblem problem;
}

/// A result about an address that was tried.
sealed class CatalogTried extends CatalogProbeResult {
  /// The address tried, [trustedFingerprint] and [user] being what it was
  /// tried with.
  const new({required this.address, this.trustedFingerprint, this.user = ''});

  /// The address tried.
  final CatalogAddress address;

  /// The certificate (SHA-256) it was tried trusting, if any.
  final String? trustedFingerprint;

  /// The user name it was tried with, empty for none.
  final String user;

  /// Whether the address is `http://`: the dialog warns, never refuses.
  bool get isPlain => address.isPlain;
}

/// An OPDS catalog.
final class CatalogFound extends CatalogTried {
  /// A catalog titled [title].
  const new({
    required super.address,
    required this.title,
    required this.credentialsNeeded,
    required this.searchable,
    super.trustedFingerprint,
    super.user,
  });

  /// This result with the catalog kept at [address] instead: the one the
  /// caller chose over the one the probe moved to.
  CatalogFound at(CatalogAddress address) => CatalogFound(
    address: address,
    title: title,
    credentialsNeeded: credentialsNeeded,
    searchable: searchable,
    trustedFingerprint: trustedFingerprint,
    user: user,
  );

  /// The root feed's title: what the catalog is called by default.
  final String title;

  /// Whether the catalog asked for the account (and took the one given).
  final bool credentialsNeeded;

  /// Whether the catalog can be searched.
  final bool searchable;
}

/// The catalog asks for a user name and password, and none was given.
final class CatalogNeedsCredentials extends CatalogTried {
  /// A catalog that wants an account; [title] is the name its authentication
  /// document gave it, when it sent one.
  const new({
    required super.address,
    this.title,
    super.trustedFingerprint,
    super.user,
  });

  /// What the catalog is called, when it said so without being read.
  final String? title;
}

/// The catalog refused the account given.
final class CatalogCredentialsRefused extends CatalogTried {
  /// See [CatalogTried.new].
  const new({required super.address, super.trustedFingerprint, super.user});
}

/// The server's certificate is not one the device can verify (a
/// self-signed one, say): the user may trust this one for this server.
final class CatalogUntrustedCertificate extends CatalogTried {
  /// A refused certificate presented by [host].
  const new({
    required super.address,
    required this.host,
    this.fingerprint,
    super.trustedFingerprint,
    super.user,
  });

  /// The host that presented it.
  final String host;

  /// Its SHA-256 fingerprint, to confirm; null when it could not be read.
  final String? fingerprint;
}

/// The address answered, but not with an OPDS feed: a web page, other XML,
/// an error.
final class CatalogNotOpds extends CatalogTried {
  /// [detail] says what came instead, safe to show.
  const new({
    required super.address,
    required this.detail,
    super.trustedFingerprint,
    super.user,
  });

  /// What was wrong, without an address or a credential in it.
  final String detail;

  /// The [detail] of a catalog that signs in some way this app does not
  /// speak.
  static const String unsupportedSignIn =
      'the catalog asks for a sign-in this app does not speak';
}

/// The server answered 404 or 410.
final class CatalogNotFound extends CatalogTried {
  /// See [CatalogTried.new].
  const new({required super.address, super.trustedFingerprint, super.user});
}

/// No answer: no connection, an unknown host, a timeout, a server error.
final class CatalogUnreachable extends CatalogTried {
  /// [detail] says what failed, safe to show.
  const new({
    required super.address,
    required this.detail,
    super.trustedFingerprint,
    super.user,
  });

  /// What failed, without an address or a credential in it.
  final String detail;
}
