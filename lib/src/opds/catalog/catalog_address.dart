/// The address a user types for a catalog.
library;

import 'package:meta/meta.dart';

/// Why an address cannot be a catalog's.
enum CatalogAddressProblem {
  /// Nothing was typed.
  empty,

  /// A scheme other than `http` and `https` (`ftp://`, `file://`).
  unsupportedScheme,

  /// A user name or password in the address (`https://me:secret@host/`):
  /// they are asked for apart, and are never kept in an address.
  hasCredentials,

  /// Not a web address: no host, a space inside, a port out of range.
  invalid,
}

/// A catalog address as it is read: what [CatalogAddress.parse] makes of
/// what was typed.
@immutable
final class CatalogAddress {
  const new _(this.uri);

  /// Reads [typed] as the root feed's address.
  ///
  /// - Spaces around it are dropped.
  /// - No scheme means `https://`: `books.home/opds` is
  ///   `https://books.home/opds`. A host with a port (`nas:8080/opds`) is
  ///   not taken for a scheme. The address is **never** downgraded to
  ///   `http://` on the user's behalf: an `http://` address is the one the
  ///   user typed, and [isPlain] says so.
  /// - Scheme and host are lowercased; the path and the query are kept as
  ///   typed (a Kavita key sits in the path), the fragment is dropped.
  ///
  /// Throws a [CatalogAddressException] when there is no such address.
  factory parse(String typed) {
    final text = typed.trim();
    if (text.isEmpty) {
      throw const CatalogAddressException(CatalogAddressProblem.empty);
    }
    final scheme = RegExp(r'^([a-zA-Z][a-zA-Z0-9+.\-]*)://').firstMatch(text);
    if (scheme != null) {
      final name = scheme.group(1)!.toLowerCase();
      if (name != 'http' && name != 'https') {
        throw const CatalogAddressException(
          CatalogAddressProblem.unsupportedScheme,
        );
      }
    }
    final Uri uri;
    try {
      uri = Uri.parse(scheme == null ? 'https://$text' : text);
    } on FormatException {
      throw const CatalogAddressException(CatalogAddressProblem.invalid);
    }
    if (uri.userInfo.isNotEmpty) {
      throw const CatalogAddressException(CatalogAddressProblem.hasCredentials);
    }
    if (uri.host.isEmpty || uri.port > 65535 || RegExp(r'\s').hasMatch(text)) {
      throw const CatalogAddressException(CatalogAddressProblem.invalid);
    }
    return CatalogAddress._(uri.removeFragment());
  }

  /// The address to fetch: `http` or `https`, with a host.
  final Uri uri;

  /// Whether it is `http://`: the password and the books would travel
  /// unencrypted, which the dialog says and never forbids.
  bool get isPlain => uri.scheme == 'http';

  @override
  bool operator ==(Object other) => other is CatalogAddress && other.uri == uri;

  @override
  int get hashCode => uri.hashCode;

  /// Safe to log: the address can carry a key.
  @override
  String toString() => 'CatalogAddress(${uri.scheme}://${uri.host})';
}

/// What was wrong with a typed address.
final class CatalogAddressException implements FormatException {
  /// An address that failed for [problem].
  const new(this.problem);

  /// Why.
  final CatalogAddressProblem problem;

  @override
  String get message => 'not a catalog address: ${problem.name}';

  @override
  int? get offset => null;

  @override
  dynamic get source => null;

  @override
  String toString() => 'CatalogAddressException(${problem.name})';
}
