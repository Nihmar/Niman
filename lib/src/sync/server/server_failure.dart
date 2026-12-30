/// Why a request to a sync server did not succeed.
library;

/// What the app does about it depends on [status] and [code], which the
/// server's `failure`s define (`server/http.go`).
final class ServerFailure implements Exception {
  /// The server answered [status] with [code].
  const new(this.status, this.code, [this.body = const {}]);

  /// The server could not be reached, or stopped answering.
  const new offline(String why) : this(0, why);

  /// The device refused the server's certificate, whose SHA-256 is
  /// [fingerprint] when it could be read.
  new certificate(String host, String? fingerprint)
    : this(0, 'certificate', {'host': host, 'fingerprint': ?fingerprint});

  /// The HTTP status, or 0 when there was no answer.
  final int status;

  /// The server's word for it.
  final String code;

  /// The rest of the answer.
  final Map<String, Object?> body;

  /// Whether trying again later may work with nothing changed.
  bool get offline =>
      code != 'certificate' && (status == 0 || status == 429 || status >= 500);

  /// Whether the certificate is what stopped it.
  bool get isCertificate => code == 'certificate';

  @override
  String toString() =>
      status == 0 ? 'no answer: $code' : 'the server answered $status $code';
}
