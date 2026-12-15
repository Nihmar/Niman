import 'dart:convert';

import 'package:meta/meta.dart';

/// What the device holds for one catalog and the library never does: the
/// account's password and, if the user trusted one, the self-signed
/// certificate's SHA-256 fingerprint (#1520).
///
/// It is for one [origin] only: the address may be edited on another
/// device and travel here with the sync, and a password typed for one
/// server must not be sent to another.
///
/// The password never shows: [toString] leaves it out.
@immutable
final class CatalogSecret {
  /// A secret good at [origin].
  const new({required this.origin, this.password, this.trustedFingerprint});

  /// Reads what [CatalogSecret.toJsonText] wrote; null when [text] is not
  /// that.
  static CatalogSecret? fromJsonText(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      return null;
    }
    if (json is! Map) return null;
    final origin = json['origin'];
    if (origin is! String || origin.isEmpty) return null;
    final password = json['password'];
    final fingerprint = json['fingerprint'];
    return CatalogSecret(
      origin: origin,
      // An empty password is one that was given: a catalog may ask for the
      // account with the password left blank.
      password: password is String ? password : null,
      trustedFingerprint: fingerprint is String && fingerprint.isNotEmpty
          ? fingerprint
          : null,
    );
  }

  /// The origin (`scheme://host[:port]`) the secret was given for.
  final String origin;

  /// The account's password, or null when the device holds none. An empty
  /// string is a password: one that was really given, empty.
  final String? password;

  /// The certificate (SHA-256) the user trusted for the host, or null.
  final String? trustedFingerprint;

  /// Whether there is nothing in it: no password and no certificate.
  bool get isEmpty => password == null && trustedFingerprint == null;

  /// The text kept in the secure storage: a JSON object with the origin and
  /// whichever of `password` and `fingerprint` there is.
  String toJsonText() => jsonEncode({
    'origin': origin,
    if (password != null) 'password': password,
    if (trustedFingerprint != null) 'fingerprint': trustedFingerprint,
  });

  @override
  bool operator ==(Object other) =>
      other is CatalogSecret &&
      other.origin == origin &&
      other.password == password &&
      other.trustedFingerprint == trustedFingerprint;

  @override
  int get hashCode => Object.hash(origin, password, trustedFingerprint);

  @override
  String toString() => 'CatalogSecret($origin)';
}
