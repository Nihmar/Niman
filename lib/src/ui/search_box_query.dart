import 'package:flutter/widgets.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/query/search_query.dart';

/// The search box's text read as a query (#1502): parsed once per text,
/// whoever asks, and edited by its filters — added by the Filters menu, taken
/// out by a chip.
final class SearchBoxQuery {
  /// The query of the [text] box, whose focus is [focus].
  new(this.text, this.focus);

  /// The box's text.
  final TextEditingController text;

  /// The box's focus.
  final FocusNode focus;

  String? _parsedFor;
  SearchQuery _parsed = SearchQuery.none;
  Set<String> _keys = const {};

  /// The frontmatter keys a `name:value` can be a filter of.
  Set<String> get fieldKeys => _keys;

  set fieldKeys(Set<String> keys) {
    _keys = keys;
    _parsedFor = null;
  }

  /// The text, parsed.
  SearchQuery get parsed {
    final typed = text.text;
    if (_parsedFor != typed) {
      _parsedFor = typed;
      _parsed = parseQuery(typed, fieldKeys: _keys);
    }
    return _parsed;
  }

  /// What a replace puts its replacement in place of: the words of the box
  /// (as Contains reads them, when [contains]); null when they are
  /// alternatives, or there are none.
  String? replaceTerm({required bool contains}) {
    final query = parsed;
    final term = contains ? query.containsText : query.replaceTerm;
    return term == null || term.trim().isEmpty ? null : term;
  }

  /// Writes [filter], as it is typed, after the text.
  void add(String filter) {
    final typed = text.text.trimRight();
    text.text = typed.isEmpty ? filter : '$typed $filter';
    focus.requestFocus();
  }

  /// Takes [filter] out of the text, and the space it leaves.
  void remove(QueryFilter filter) {
    text.text = parsed.without(filter.span);
  }
}
