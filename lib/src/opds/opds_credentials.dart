/// The account a catalog asks for.
library;

import 'dart:convert';

import 'package:meta/meta.dart';

/// A user name and password for HTTP Basic authentication.
///
/// The password never shows: [toString] leaves it out, so an object that
/// ends up in a log line or a failure message does not leak it.
@immutable
final class OpdsCredentials {
  /// The account [username] with [password].
  const new({required this.username, required this.password});

  /// The user name.
  final String username;

  /// The password.
  final String password;

  /// The `Authorization` header value for these credentials.
  String get basicHeader =>
      'Basic ${base64.encode(utf8.encode('$username:$password'))}';

  @override
  String toString() => 'OpdsCredentials($username)';
}
