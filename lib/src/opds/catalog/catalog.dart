/// A catalog a library keeps.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/core/settings/json_equality.dart';

/// One OPDS catalog of a library, as `<library>/.niman/settings.json` keeps
/// it and the sync carries it to the other devices (#1520).
///
/// Neither the password nor a trusted certificate is here: those stay on
/// the device (`CatalogSecretStore`).
@immutable
final class Catalog {
  /// A catalog [name], read at [url] — the root feed's address, as
  /// `CatalogAddress` writes it — with the account [user] (empty when the
  /// catalog asks for none). [extra] holds the fields this build does not
  /// understand, preserved verbatim.
  const new({
    required this.id,
    required this.name,
    required this.url,
    this.user = '',
    this.extra = const {},
  });

  /// Reads the entry [id] of the file: null when it is not a catalog this
  /// build can use — not an object, or with no web address.
  static Catalog? fromJson(String id, Object? json) {
    if (id.isEmpty || json is! Map) return null;
    final url = json['url'];
    if (url is! String) return null;
    final uri = Uri.tryParse(url.trim());
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      return null;
    }
    final name = json['name'];
    final user = json['user'];
    return Catalog(
      id: id,
      name: name is String && name.trim().isNotEmpty ? name.trim() : uri.host,
      url: uri.toString(),
      user: user is String ? user.trim() : '',
      extra: {
        for (final entry in json.entries)
          if (!_knownKeys.contains(entry.key))
            entry.key.toString(): entry.value,
      },
    );
  }

  static const Set<String> _knownKeys = {'name', 'url', 'user'};

  /// The catalog's identity, generated once when it is added and never
  /// changed: the key of its secret, whatever its name or address becomes.
  final String id;

  /// What the user calls it.
  final String name;

  /// The root feed's address.
  final String url;

  /// The account's user name; empty when the catalog is open.
  final String user;

  /// Fields this build does not understand, kept as they were.
  final Map<String, Object?> extra;

  /// [url] as an address.
  Uri get uri => Uri.parse(url);

  /// Where the account is good: the scheme, host and port of [url], the
  /// one origin a password is ever sent to.
  String get origin => originOf(uri);

  /// The origin of [uri]: `scheme://host`, with the port when it is not the
  /// scheme's own.
  static String originOf(Uri uri) {
    final standard = uri.scheme == 'https' ? 443 : 80;
    final port = uri.hasPort && uri.port != standard ? ':${uri.port}' : '';
    return '${uri.scheme}://${uri.host.toLowerCase()}$port';
  }

  /// A copy with the given fields replaced; the [id] never is.
  Catalog copyWith({String? name, String? url, String? user}) => Catalog(
    id: id,
    name: name ?? this.name,
    url: url ?? this.url,
    user: user ?? this.user,
    extra: extra,
  );

  /// What the file holds under [id]: the three fields (the user only when
  /// there is one), then the fields kept as they were.
  Map<String, Object?> toJson() => {
    'name': name,
    'url': url,
    if (user.isNotEmpty) 'user': user,
    for (final entry in extra.entries)
      if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
  };

  @override
  bool operator ==(Object other) =>
      other is Catalog &&
      other.id == id &&
      other.name == name &&
      other.url == url &&
      other.user == user &&
      jsonDeepEquals(other.extra, extra);

  @override
  int get hashCode => Object.hash(id, name, url, user, jsonStableHash(extra));

  /// Safe to log: no account, no address (a catalog's key may sit in it).
  @override
  String toString() => 'Catalog($id)';
}
