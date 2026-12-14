/// A search URL with its placeholders.
library;

import 'package:meta/meta.dart';

/// An OpenSearch URL template, such as `/search?q={searchTerms}&page=
/// {startPage?}`, ready to be filled with a query.
@immutable
final class OpdsSearchTemplate {
  /// A template as written (relative ones resolve against the feed's
  /// address when expanded).
  const new(this.template, {this.type});

  /// The template as the feed or the description wrote it.
  final String template;

  /// The media type the search results come back as.
  final String? type;

  static final RegExp _placeholder = RegExp(r'\{([^{}]*)\}');
  static final RegExp _wholeValue = RegExp(r'^([^=]*)=\{([^{}]*)\}$');

  /// Whether the template has a `{searchTerms}` to fill.
  bool get hasSearchTerms => template.contains('{searchTerms');

  /// The address that searches for [terms], resolved against [base].
  ///
  /// Parameters the template requires and the caller did not give take
  /// plain defaults (the first page, [count] results, any language);
  /// optional ones, and ones the client does not know, are left out of the
  /// address, so the server uses its own.
  Uri expand(
    String terms,
    Uri base, {
    int startPage = 1,
    int startIndex = 1,
    int count = 25,
  }) {
    final values = <String, String>{
      'searchTerms': terms,
      'startPage': '$startPage',
      'startIndex': '$startIndex',
      'count': '$count',
      'language': '*',
      'inputEncoding': 'UTF-8',
      'outputEncoding': 'UTF-8',
    };
    final cut = template.indexOf('?');
    final path = cut < 0 ? template : template.substring(0, cut);
    final query = cut < 0 ? null : template.substring(cut + 1);
    final out = StringBuffer(_fill(path, values));
    if (query != null) {
      final pairs = <String>[];
      for (final pair in query.split('&')) {
        final filled = _fillPair(pair, values);
        if (filled != null) pairs.add(filled);
      }
      if (pairs.isNotEmpty) out.write('?${pairs.join('&')}');
    }
    return base.resolve(out.toString());
  }

  /// [pair] filled, or null when it is a parameter that has no value.
  static String? _fillPair(String pair, Map<String, String> values) {
    final whole = _wholeValue.firstMatch(pair);
    if (whole == null) return _fill(pair, values);
    final name = whole.group(2)!;
    final optional = name.endsWith('?');
    final key = optional ? name.substring(0, name.length - 1) : name;
    final value = key == 'searchTerms' || !optional ? values[key] : null;
    if (value == null || value.isEmpty) return null;
    return '${whole.group(1)}=${Uri.encodeComponent(value)}';
  }

  static String _fill(String text, Map<String, String> values) =>
      text.replaceAllMapped(_placeholder, (match) {
        var name = match.group(1)!;
        if (name.endsWith('?')) name = name.substring(0, name.length - 1);
        return Uri.encodeComponent(values[name] ?? '');
      });
}
