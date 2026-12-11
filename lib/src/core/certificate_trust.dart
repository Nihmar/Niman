/// Which server certificate a client accepts when the device cannot verify
/// it: one fingerprint, for one host (#454), shared by the WebDAV sync and
/// the OPDS client.
library;

import 'dart:io';

import 'package:niman/src/core/certificate_fingerprint.dart';

/// The "trust this one certificate, for this one server, on this device"
/// rule: the device's own store decides first, and only a certificate it
/// refused reaches [onBadCertificate].
final class CertificateTrust {
  /// Trust for the server at [host]: only [trustedFingerprint], and only
  /// from that host; null trusts nothing beyond the device's own store.
  new({required this.host, String? trustedFingerprint})
    : _trustedFingerprint = fingerprintKey(trustedFingerprint);

  /// The only host trust is offered for.
  final String host;

  /// The only certificate fingerprint accepted when the device cannot
  /// verify it (hex digits only, uppercased), or null when it accepts none.
  final String? _trustedFingerprint;

  /// The last certificate [onBadCertificate] refused, with the host and
  /// port that presented it, so a failure can name what it refused — and
  /// where — even where the exception does not.
  ({String host, int port, String fingerprint})? refused;

  /// Forgets the last refused certificate, before a new attempt.
  void forgetRefused() => refused = null;

  /// Whether the device may proceed with a certificate it could not verify:
  /// true only for the one trusted fingerprint, presented by [host] itself,
  /// and false for everything else. Called by `dart:io` only when
  /// verification failed (`HttpClient.badCertificateCallback`).
  bool onBadCertificate(X509Certificate certificate, String host, int port) {
    final fingerprint = sha256Fingerprint(certificate.der);
    final trusted = _trustedFingerprint;
    if (trusted != null &&
        isTrustedHost(host) &&
        fingerprintKey(fingerprint) == trusted) {
      return true;
    }
    refused = (host: host, port: port, fingerprint: fingerprint);
    return false;
  }

  /// Whether [presenter] is the server's own host — the only one whose
  /// certificate the user can be asked to trust.
  bool isTrustedHost(String presenter) =>
      presenter.toLowerCase() == host.toLowerCase();

  /// Whether [e] is the device refusing the server's certificate, rather
  /// than any other TLS failure.
  ///
  /// The Dart VM raises [HandshakeException] from BoringSSL, whose text
  /// carries `CERTIFICATE_VERIFY_FAILED`; the named cases below cover a
  /// platform that words it differently.
  static bool certificateRefused(TlsException e) {
    final text = '${e.message} ${e.osError?.message ?? ''}'.toLowerCase();
    return text.contains('certificate_verify_failed') ||
        (text.contains('certificate') &&
            (text.contains('self signed') ||
                text.contains('self-signed') ||
                text.contains('selfsigned') ||
                text.contains('untrusted') ||
                text.contains('not trusted') ||
                text.contains('verify failed')));
  }

  /// The certificate's fingerprint, when [e]'s text carries a digest.
  ///
  /// [TlsException] has no certificate field: the Dart VM's does not
  /// expose one, so this is null unless the platform put a digest in the
  /// message. A fingerprint is a long chain of hex bytes, which is what
  /// the pattern looks for.
  static String? fingerprintIn(TlsException e) {
    final text = '${e.message} ${e.osError?.message ?? ''}';
    final match = RegExp(
      // A digest starts at a boundary: the `56` of a `SHA256:` label is
      // hex too, and must not be taken for the first byte.
      '(?<![0-9a-f])[0-9a-f]{2}(?::[0-9a-f]{2}){15,}'
      '|(?<![0-9a-f])[0-9a-f]{40,}',
      caseSensitive: false,
    ).firstMatch(text);
    return match?.group(0)?.toUpperCase();
  }

  /// The comparison form of a certificate fingerprint: the hex digits
  /// alone, uppercased, so a stored `AB:CD:…` matches one written without
  /// the separators. An empty or separator-only string is no fingerprint.
  static String? fingerprintKey(String? fingerprint) {
    if (fingerprint == null) return null;
    final digits = fingerprint.replaceAll(RegExp('[^0-9A-Fa-f]'), '');
    return digits.isEmpty ? null : digits.toUpperCase();
  }
}
