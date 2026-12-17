/// Why reading a catalog failed.
library;

/// A failure of an OPDS request or of a feed's contents.
///
/// Messages name the verb and the host, never a credential, a header
/// value or the page's content, so they are safe to log and to show.
sealed class OpdsFailure implements Exception {
  /// A failure described by [message], with the HTTP [status] when the
  /// server answered.
  const new(this.message, {this.status});

  /// What went wrong, safe to log.
  final String message;

  /// The HTTP status, or null when no response arrived.
  final int? status;

  @override
  String toString() =>
      'OpdsFailure(${status == null ? '' : '$status, '}$message)';
}

/// 401 or 403: the catalog wants an account, or refused the one given.
final class OpdsAuthFailure extends OpdsFailure {
  /// [credentialsSent] says whether the request that was refused carried
  /// credentials: false means the catalog needs some. [unsupportedSignIn]
  /// says the catalog told how to sign in and it is not by user and password
  /// (an OAuth flow); [catalogTitle] is the name its authentication document
  /// gives it.
  const new(
    super.message, {
    super.status,
    this.credentialsSent = false,
    this.unsupportedSignIn = false,
    this.catalogTitle,
  });

  /// Whether the refused request carried credentials.
  final bool credentialsSent;

  /// Whether the catalog's authentication document offers no way in that
  /// this client speaks: an account is of no use.
  final bool unsupportedSignIn;

  /// The catalog's name from its authentication document, when it sent one.
  final String? catalogTitle;
}

/// 404 or 410: the address is not there.
final class OpdsNotFound extends OpdsFailure {
  /// See [OpdsFailure.new].
  const new(super.message, {super.status});
}

/// The device refuses the server's TLS certificate: it is self-signed, or
/// its chain is unknown. The user may trust this one certificate for this
/// one server; [fingerprint] is what they are asked to confirm.
final class OpdsCertificateFailure extends OpdsFailure {
  /// A refused certificate presented by [host].
  const new(super.message, {required this.host, this.fingerprint});

  /// The host that presented the certificate.
  final String host;

  /// The certificate's SHA-256 fingerprint, when the client caught it.
  final String? fingerprint;
}

/// The network failed: no connection, a timeout, a dropped transfer. Trying
/// again may work.
final class OpdsNetworkFailure extends OpdsFailure {
  /// See [OpdsFailure.new].
  const new(super.message, {super.status});
}

/// The server answered with something this client cannot take: another
/// status, a bad redirect, an authentication scheme it does not speak, a
/// body too large.
final class OpdsProtocolFailure extends OpdsFailure {
  /// See [OpdsFailure.new].
  const new(super.message, {super.status});
}

/// The answer is not an OPDS feed: a login page, broken XML, another
/// document.
final class OpdsParseFailure extends OpdsFailure {
  /// See [OpdsFailure.new].
  const new(super.message);
}

/// The device could not keep the file: the disk is full, or the library's
/// folder cannot be written (#1521). Not the catalog's fault, and not the
/// network's: trying again helps only once the cause is gone.
final class OpdsStorageFailure extends OpdsFailure {
  /// [diskFull] says the cause is a full disk (or a quota), not another
  /// I/O error.
  const new(super.message, {this.diskFull = false});

  /// Whether the device ran out of space.
  final bool diskFull;
}
