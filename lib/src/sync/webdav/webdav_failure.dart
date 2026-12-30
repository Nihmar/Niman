import 'dart:io' show TlsException;

/// Why a WebDAV request failed (docs/records/sync.md, "The client").
///
/// Messages carry a verb, a library-relative path and a status — never
/// a URL with credentials, a header or file content — so they are safe
/// to log and to show.
sealed class WebDavFailure implements Exception {
  /// A failure described by [message], with the HTTP [status] when the
  /// server answered.
  const new(this.message, {this.status});

  /// What went wrong, safe to log.
  final String message;

  /// The HTTP status, or null when no response arrived.
  final int? status;

  @override
  String toString() =>
      'WebDavFailure(${status == null ? '' : '$status, '}$message)';
}

/// 401 or 403: the credentials are wrong or lack access. Retrying without
/// new credentials cannot help.
final class WebDavAuthFailure extends WebDavFailure {
  /// See [WebDavFailure.new].
  const new(super.message, {super.status});
}

/// 404, or 409 on a write whose parent folder does not exist.
final class WebDavNotFound extends WebDavFailure {
  /// See [WebDavFailure.new].
  const new(super.message, {super.status});
}

/// 412: an `If-Match` / `If-None-Match` condition, or `Overwrite: F`,
/// did not hold — someone else changed the item.
final class WebDavPrecondition extends WebDavFailure {
  /// See [WebDavFailure.new].
  const new(super.message, {super.status});
}

/// A failure worth retrying later: the network, a timeout, a busy or
/// locked server (408, 423, 425, 429, 500, 502, 503, 504).
final class WebDavRetryable extends WebDavFailure {
  /// See [WebDavFailure.new]; [retryAfter] is the server's `Retry-After`.
  const new(super.message, {super.status, this.retryAfter});

  /// How long the server asked to wait, when it said.
  final Duration? retryAfter;
}

/// The folder answers HTTP but is not a usable WebDAV collection (no
/// `DAV:` header, or a verb the sync needs is refused).
final class WebDavUnsupported extends WebDavFailure {
  /// See [WebDavFailure.new].
  const new(super.message, {super.status});
}

/// The server's TLS certificate is not trusted — a self-signed one, an
/// expired one, or a chain the device does not know — so the handshake
/// never completed. This is the failure a self-signed NAS ships; it is
/// its own outcome because the user can act on it (trust this one
/// destination, or use `http://` on a trusted network), unlike a plain
/// protocol failure.
///
/// The issue behind it is open about the fix (#366): accepting the
/// certificate is a per-destination trust decision, so this failure only
/// reports what happened and carries what the user needs to see it.
final class WebDavCertificateFailure extends WebDavFailure {
  /// See [WebDavFailure.new]; [host] is the destination the certificate
  /// belongs to and [fingerprint] the certificate's digest when the
  /// exception exposed one.
  const new(super.message, {required this.host, this.fingerprint});

  /// The host the certificate was presented for.
  final String host;

  /// The certificate's fingerprint, or null when the TLS exception did
  /// not carry one (as the Dart VM's [TlsException] does not).
  final String? fingerprint;
}

/// Any other answer the client does not expect: a bad redirect, an
/// unparsable multistatus, a status with no meaning here, any other TLS
/// failure (one that is not a certificate the user could act on).
final class WebDavProtocolFailure extends WebDavFailure {
  /// See [WebDavFailure.new].
  const new(super.message, {super.status});
}

/// Whether [failure], of a request that only saves others, says nothing of
/// whether the server can do it: no answer, a refused login, or a server that
/// asks to come back later. Any other answer is a no, and the request is done
/// without — a server that gives 403 or 500 to a folder's `MOVE` still moves
/// files.
bool saysNothingOfSupport(WebDavFailure failure) => switch (failure) {
  WebDavAuthFailure(:final status) => status != 403,
  WebDavRetryable(:final status) =>
    status == null || const {408, 429, 503, 504}.contains(status),
  _ => false,
};
