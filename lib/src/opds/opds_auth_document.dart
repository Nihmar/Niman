/// An OPDS Authentication Document.
library;

import 'dart:convert';

import 'package:meta/meta.dart';
import 'package:niman/src/opds/opds_json.dart';
import 'package:niman/src/opds/opds_json_link_parser.dart';

/// What a catalog says about how to sign in: the flows it offers, from the
/// document a 401 carries (or links to).
@immutable
final class OpdsAuthDocument {
  /// A document titled [title] offering the flows [flows], each named by the
  /// type that identifies it.
  const new({required this.flows, this.title});

  /// HTTP Basic: the one flow this client speaks.
  static const String basic = 'http://opds-spec.org/auth/basic';

  /// The relation of a link to an authentication document.
  static const String relation = 'http://opds-spec.org/auth/document';

  /// The media type, and the older one, of an authentication document.
  static const List<String> mediaTypes = [
    'application/opds-authentication+json',
    'application/vnd.opds.authentication.v1.0+json',
  ];

  /// The catalog's name as the document gives it.
  final String? title;

  /// The type of each flow the document offers.
  final List<String> flows;

  /// Whether the document offers HTTP Basic.
  bool get offersBasic => flows.contains(basic);

  /// Whether [contentType] is that of an authentication document.
  static bool isMediaType(String? contentType) => mediaTypes.contains(
    (contentType ?? '').split(';').first.trim().toLowerCase(),
  );

  /// The document in [bytes], or null when it is not one: no JSON object
  /// with a list of `authentication` flows.
  static OpdsAuthDocument? tryParse(List<int> bytes) {
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(bytes, allowMalformed: true));
    } on FormatException {
      return null;
    }
    final root = OpdsJson.map(decoded);
    if (root == null || root['authentication'] is! List) return null;
    return OpdsAuthDocument(
      title: OpdsJson.text(root['title']),
      flows: [
        for (final flow in OpdsJson.list(root['authentication']))
          ?OpdsJson.text(OpdsJson.map(flow)?['type']),
      ],
    );
  }

  /// The address of an authentication document that a 401 links to, resolved
  /// against [base], or null: from its `Link` headers [linkHeaders], else
  /// from the `links` of a JSON body [body].
  static Uri? linkIn(List<String> linkHeaders, List<int>? body, Uri base) {
    for (final header in linkHeaders) {
      for (final match in RegExp('<([^>]*)>([^<]*)').allMatches(header)) {
        final rel = RegExp(
          r'rel\s*=\s*"?([^";]*)"?',
          caseSensitive: false,
        ).firstMatch(match.group(2)!)?.group(1);
        if ((rel ?? '').split(' ').contains(relation)) {
          return _resolve(base, match.group(1)!);
        }
      }
    }
    if (body == null) return null;
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(body, allowMalformed: true));
    } on FormatException {
      return null;
    }
    for (final link in OpdsJsonLinkParser.all(
      OpdsJson.map(decoded)?['links'],
      base,
    )) {
      if (link.hasRel(relation)) return link.url;
    }
    return null;
  }

  static Uri? _resolve(Uri base, String href) {
    try {
      return base.resolve(href.trim());
    } on FormatException {
      return null;
    }
  }
}
