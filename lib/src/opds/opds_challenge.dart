/// What a 401 says about signing in.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/opds/opds_auth_document.dart';

/// The way in a 401 answer offers: a `WWW-Authenticate` header, an
/// authentication document, or both.
///
/// A server may do either: Komga sends the document with a Basic challenge,
/// and the OPDS authentication specification lets a server send the document
/// alone.
@immutable
final class OpdsChallenge {
  /// A challenge that [basic] says asks for HTTP Basic, with the
  /// [document] the server sent, if it did.
  const new({required this.basic, this.document});

  /// The challenge of a 401 whose `WWW-Authenticate` headers are [headers]
  /// and which carried [document].
  factory of(List<String> headers, {OpdsAuthDocument? document}) =>
      OpdsChallenge(
        basic:
            headers.any(
              (h) => h.trimLeft().toLowerCase().startsWith('basic'),
            ) ||
            (document?.offersBasic ?? false),
        document: document,
      );

  /// Whether the server asks for HTTP Basic, by its header or its document.
  final bool basic;

  /// The authentication document, when there was one.
  final OpdsAuthDocument? document;

  /// Whether the server said how to sign in and it is not Basic: an OAuth
  /// flow, say, which this client does not speak.
  bool get unsupported => !basic && document != null;
}
