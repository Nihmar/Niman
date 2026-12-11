import 'dart:io';

import 'package:niman/src/core/certificate_trust.dart';
import 'package:niman/src/sync/webdav/webdav_failure.dart';
import 'package:niman/src/sync/webdav/webdav_paths.dart';

/// Which server certificate a WebDAV client accepts when the device cannot
/// verify it, and the failure it names when it refuses one (#366, #454).
/// The decision itself is [CertificateTrust], shared with the OPDS client.
final class WebDavCertificateTrust {
  /// Trust for the destination at [baseUrl]: only
  /// [trustedCertificateFingerprint], and only from that destination's own
  /// host; null trusts nothing beyond the device's own certificate store.
  new({required this.baseUrl, String? trustedCertificateFingerprint})
    : _trust = CertificateTrust(
        host: baseUrl.host,
        trustedFingerprint: trustedCertificateFingerprint,
      );

  /// The destination folder whose host is the only one trust is offered for.
  final Uri baseUrl;

  final CertificateTrust _trust;

  /// Forgets the last refused certificate, before a new attempt.
  void forgetRefused() => _trust.forgetRefused();

  /// Whether the device may proceed with a certificate it could not verify:
  /// true only for the one fingerprint the user confirmed for this
  /// destination, presented by the destination's own host, and false for
  /// everything else (#454), which leaves the failure [WebDavFailure] #366
  /// already described. Called by `dart:io` only when verification failed.
  bool onBadCertificate(X509Certificate certificate, String host, int port) =>
      _trust.onBadCertificate(certificate, host, port);

  /// The failure for a refused certificate, or null when [e] is TLS
  /// trouble of another kind (a version mismatch, a dropped handshake).
  ///
  /// A fingerprint the callback caught is the certificate itself and is
  /// preferred over one guessed out of the exception's text; when the
  /// callback never ran (an injected client in tests), the text is all
  /// there is.
  ///
  /// [at] is the URL the refused request went to (the destination when
  /// null): a redirect can lead to another host, whose certificate is not
  /// the destination's. That one is named as its own host's and carries
  /// no fingerprint — trust is offered for the destination's host only,
  /// and a fingerprint confirmed under the destination's name for another
  /// host's certificate would never be accepted there.
  WebDavCertificateFailure? certificateFailure(
    String method,
    String path,
    TlsException e, {
    Uri? at,
  }) {
    final refused = _trust.refused;
    if (refused == null && !CertificateTrust.certificateRefused(e)) {
      return null;
    }
    final where = at ?? baseUrl;
    final presenter = refused?.host ?? where.host;
    if (!_trust.isTrustedHost(presenter)) {
      final port = refused?.port ?? where.port;
      return WebDavCertificateFailure(
        '$method ${webDavShowPath(path)}: the certificate for '
        '$presenter:$port, a redirect target, is not trusted',
        host: presenter,
      );
    }
    final fingerprint =
        refused?.fingerprint ?? CertificateTrust.fingerprintIn(e);
    final host = baseUrl.host;
    final authority = baseUrl.hasPort ? '$host:${baseUrl.port}' : host;
    final digest = fingerprint == null ? '' : ', fingerprint $fingerprint';
    return WebDavCertificateFailure(
      '$method ${webDavShowPath(path)}: the certificate for $authority is '
      'not trusted$digest',
      host: host,
      fingerprint: fingerprint,
    );
  }
}
