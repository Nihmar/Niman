/// What a download's isolate is told, and what it answers (#1521).
library;

import 'package:niman/src/opds/opds_failure.dart';

/// Everything the isolate that downloads a book needs, as plain values: a
/// catalog's `HttpClient` and a closure cannot cross to another isolate.
final class BookDownloadJob {
  /// A job to fetch [url] from the catalog at [catalogUrl] into [folder] of
  /// the library at [libraryRoot], as [fileName].
  const new({
    required this.catalogUrl,
    required this.url,
    required this.accept,
    required this.libraryRoot,
    required this.folder,
    required this.fileName,
    required this.tempPath,
    required this.maxBytes,
    required this.timeoutMs,
    this.username,
    this.password,
    this.trustedFingerprint,
  });

  /// The catalog's root address: the only origin the account is sent to.
  final String catalogUrl;

  /// The acquisition address.
  final String url;

  /// The `Accept` header to send.
  final String accept;

  /// The account's user name, when the catalog has one.
  final String? username;

  /// The account's password.
  final String? password;

  /// The one certificate trusted for the catalog's host, or null.
  final String? trustedFingerprint;

  /// The library's absolute path.
  final String libraryRoot;

  /// The folder the book goes in, library-relative, slash-separated.
  final String folder;

  /// The name the book is given.
  final String fileName;

  /// The hidden file the bytes are written to, in the book's folder.
  final String tempPath;

  /// The largest file accepted.
  final int maxBytes;

  /// The network's patience, in milliseconds.
  final int timeoutMs;
}

/// The messages a download's isolate sends to the one that started it.
abstract final class DownloadMessage {
  /// `[progress, received, total or -1]`: sent at most a few times a second.
  static const String progress = 'progress';

  /// `[done, path, reused]`: the book is in the library.
  static const String done = 'done';

  /// `[failed, …]`, a failure as [encodeFailure] wrote it.
  static const String failed = 'failed';

  /// `[cancelled]`: the download stopped, and the partial file is gone.
  static const String cancelled = 'cancelled';

  /// The command that stops a download.
  static const String cancel = 'cancel';
}

/// [failure] as a list of plain values.
List<Object?> encodeFailure(OpdsFailure failure) {
  final (kind, flag, fingerprint) = switch (failure) {
    OpdsAuthFailure(:final credentialsSent, :final unsupportedSignIn) => (
      'auth',
      credentialsSent,
      unsupportedSignIn,
    ),
    OpdsNotFound() => ('notFound', null, null),
    OpdsCertificateFailure(:final host, :final fingerprint) => (
      'certificate',
      host,
      fingerprint,
    ),
    OpdsNetworkFailure() => ('network', null, null),
    OpdsProtocolFailure() => ('protocol', null, null),
    OpdsParseFailure() => ('parse', null, null),
    OpdsStorageFailure(:final diskFull) => ('storage', diskFull, null),
  };
  return [
    DownloadMessage.failed,
    kind,
    failure.message,
    failure.status,
    flag,
    fingerprint,
  ];
}

/// The failure [encodeFailure] wrote.
OpdsFailure decodeFailure(List<Object?> message) {
  final text = message[2]! as String;
  final status = message[3] as int?;
  return switch (message[1]) {
    'auth' => OpdsAuthFailure(
      text,
      status: status,
      credentialsSent: message[4] == true,
      unsupportedSignIn: message[5] == true,
    ),
    'notFound' => OpdsNotFound(text, status: status),
    'certificate' => OpdsCertificateFailure(
      text,
      host: message[4]! as String,
      fingerprint: message[5] as String?,
    ),
    'network' => OpdsNetworkFailure(text, status: status),
    'parse' => OpdsParseFailure(text),
    'storage' => OpdsStorageFailure(text, diskFull: message[4] == true),
    _ => OpdsProtocolFailure(text, status: status),
  };
}
