/// RFC 6570 URI templates, as OPDS 2.0 writes its search links.
library;

import 'dart:convert';

/// The expansion of a URI template (RFC 6570, levels 1 to 3) over a few
/// values: `/search{?query,title}`, `/books{&x}`, `/by/{author}`.
///
/// A variable with no value is left out, with the punctuation that would
/// have introduced it: a `{?query,title}` given only `query` is
/// `?query=…`, and a `{&x}` with no `x` is nothing at all.
abstract final class OpdsUriTemplate {
  static final RegExp _expression = RegExp(r'\{([^{}]*)\}');
  static const String _unreserved =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';
  static const String _reserved = r":/?#[]@!$&'()*+,;=";

  /// The names of the variables [template] has, in order.
  static List<String> variables(String template) => [
    for (final match in _expression.allMatches(template))
      for (final spec in _specs(match.group(1)!)) spec,
  ];

  /// [template] with [values] filled in.
  static String expand(String template, Map<String, String> values) =>
      template.replaceAllMapped(
        _expression,
        (match) => _expand(match.group(1)!, values),
      );

  static String _expand(String expression, Map<String, String> values) {
    final operator = expression.isEmpty ? '' : expression[0];
    final marked = '+#./;?&'.contains(operator) && operator.isNotEmpty;
    final specs = _specs(marked ? expression.substring(1) : expression);
    final defined = [
      for (final name in specs)
        if ((values[name] ?? '').isNotEmpty) name,
    ];
    if (defined.isEmpty) return '';
    final allowReserved = operator == '+' || operator == '#';
    String value(String name) => _encode(values[name]!, allowReserved);
    return switch (operator) {
      '+' => defined.map(value).join(','),
      '#' => '#${defined.map(value).join(',')}',
      '.' => '.${defined.map(value).join('.')}',
      '/' => '/${defined.map(value).join('/')}',
      ';' => ';${defined.map((name) => '$name=${value(name)}').join(';')}',
      '?' => '?${defined.map((name) => '$name=${value(name)}').join('&')}',
      '&' => '&${defined.map((name) => '$name=${value(name)}').join('&')}',
      _ => defined.map(value).join(','),
    };
  }

  /// The variable names of the comma-separated list [text], without the
  /// explode `*` and the prefix `:n` modifiers.
  static List<String> _specs(String text) {
    final body = text.isNotEmpty && '+#./;?&'.contains(text[0])
        ? text.substring(1)
        : text;
    return [
      for (final spec in body.split(','))
        if (spec.trim().isNotEmpty)
          spec.trim().replaceAll('*', '').split(':').first,
    ];
  }

  static String _encode(String value, bool allowReserved) {
    final out = StringBuffer();
    for (final byte in utf8.encode(value)) {
      final char = String.fromCharCode(byte);
      if (byte < 0x80 &&
          (_unreserved.contains(char) ||
              (allowReserved && _reserved.contains(char)))) {
        out.write(char);
      } else {
        out.write('%${byte.toRadixString(16).toUpperCase().padLeft(2, '0')}');
      }
    }
    return out.toString();
  }
}
