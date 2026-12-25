/// Typed text → a [SearchQuery] (#1502, design: `docs/design/search`).
///
/// A parser that never throws and never leaves the text unaccounted for: what
/// it recognises is a word, a phrase, an exclusion, an `OR` or a filter, and
/// what it does not is a word, literally. The text is only ever read here,
/// never handed on: the full-text expression is built from the words found
/// (`query_compiler.dart`), each one quoted, so nothing typed can be syntax
/// of the index.
library;

import 'package:niman/src/frontmatter/field_worth.dart';
import 'package:niman/src/frontmatter/parser.dart' show normalizeTag;
import 'package:niman/src/search/query/query_dates.dart';
import 'package:niman/src/search/query/search_query.dart';

/// Parses [text], as typed into the search box.
///
/// [fieldKeys] are the frontmatter keys the library has, lowercased: only a
/// `name:value` whose name is one of them is a field filter (`status:draft`);
/// `error:404` and `c:\temp` are text. `key = value` names any key.
SearchQuery parseQuery(String text, {Set<String> fieldKeys = const {}}) =>
    _QueryParser(text, fieldKeys).parse();

/// What one token of the text turned out to be.
enum _Class { word, excluded, filter, noise }

/// A token found, with where it sits and whether an `OR` joins it to the
/// token before.
final class _Item {
  new word(this.word, {required this.start, required this.end})
    : kind = _Class.word,
      filter = null;

  new excluded(this.word, {required this.start, required this.end})
    : kind = _Class.excluded,
      filter = null;

  /// A token the index has no word in (`&`, `--`): kept for the plain text
  /// of a Contains search, and for nothing else.
  new noise(this.word, {required this.start, required this.end})
    : kind = _Class.noise,
      filter = null;

  new filter(QueryFilter this.filter)
    : kind = _Class.filter,
      word = null,
      start = filter.span.start,
      end = filter.span.end;

  final _Class kind;
  final QueryWord? word;
  final QueryFilter? filter;
  final int start;
  final int end;
  bool orBefore = false;
}

final RegExp _identifier = RegExp('[A-Za-z][A-Za-z0-9_.-]*');
final RegExp _tag = RegExp(
  r'^[\p{L}\p{N}_/-]*\p{L}[\p{L}\p{N}_/-]*$',
  unicode: true,
);
final RegExp _hasTerm = RegExp(r'[\p{L}\p{N}\p{M}]', unicode: true);

final class _QueryParser {
  new(this.text, this.fieldKeys);

  final String text;
  final Set<String> fieldKeys;

  final List<_Item> _items = [];
  QuerySort? _sort;
  bool _pendingOr = false;
  int _orStart = 0;
  _Class? _previous;

  SearchQuery parse() {
    var i = 0;
    final n = text.length;
    var lastKind = _TokenEnd.none;
    while (i < n) {
      if (_isSpace(text.codeUnitAt(i))) {
        i++;
        continue;
      }
      final start = i;
      final negated =
          text[i] == '-' && i + 1 < n && !_isSpace(text.codeUnitAt(i + 1));
      if (negated) i++;
      if (text[i] == '"') {
        final close = text.indexOf('"', i + 1);
        if (close > i) {
          i = close + 1;
          final inner = text.substring(start + (negated ? 2 : 1), close);
          lastKind = _addWord(inner, start, i, negated: negated, phrase: true);
          continue;
        }
        // An unclosed quote is a quote being typed: it is not text.
        i++;
        if (i >= n) {
          lastKind = _TokenEnd.dropped;
          break;
        }
        continue;
      }
      final field = _fieldAt(i, start, negated);
      if (field != null) {
        i = field.span.end;
        _addFilter(field);
        lastKind = _TokenEnd.other;
        continue;
      }
      final end = _bareEnd(i);
      final token = text.substring(i, end);
      i = end;
      if (token == 'OR' && !negated) {
        _addOr(start);
        lastKind = _TokenEnd.or;
        continue;
      }
      if (!negated) {
        if (_sortOf(token, start, end) case final sort?) {
          _sort = sort;
          lastKind = _TokenEnd.other;
          continue;
        }
      }
      final filter = _colonFilter(token, start, end, negated);
      if (filter != null) {
        _addFilter(filter);
        lastKind = _TokenEnd.other;
        continue;
      }
      lastKind = _addWord(token, start, end, negated: negated, phrase: false);
    }
    return _assemble(lastKind == _TokenEnd.word);
  }

  _TokenEnd _addWord(
    String word,
    int start,
    int end, {
    required bool negated,
    required bool phrase,
  }) {
    if (!_hasTerm.hasMatch(word)) {
      if (!negated) {
        _items.add(_Item.noise(QueryWord(word), start: start, end: end));
      }
      return _TokenEnd.dropped;
    }
    final queryWord = QueryWord(
      word,
      phrase: phrase,
      span: (start: start, end: end),
    );
    final item = negated
        ? _Item.excluded(queryWord, start: start, end: end)
        : _Item.word(queryWord, start: start, end: end);
    _push(item);
    return negated || phrase ? _TokenEnd.other : _TokenEnd.word;
  }

  void _addFilter(QueryFilter filter) => _push(_Item.filter(filter));

  void _push(_Item item) {
    // An OR joins an item to the one before it when both are words or both
    // are filters. Between a word and a filter it cannot, and is the word
    // `OR`, as typed; at an end of the text, or beside an exclusion, it means
    // nothing and is dropped.
    var joined = false;
    if (_pendingOr) {
      joined = _previous == item.kind;
      if (!joined && (item.kind == _Class.word || item.kind == _Class.filter)) {
        _items.add(
          _Item.word(const QueryWord('OR'), start: _orStart, end: _orStart + 2),
        );
      }
    }
    item.orBefore = joined;
    _pendingOr = false;
    _previous = item.kind;
    _items.add(item);
  }

  void _addOr(int start) {
    _pendingOr = _previous == _Class.word || _previous == _Class.filter;
    _orStart = start;
  }

  SearchQuery _assemble(bool endsInWord) {
    final branches = <List<QueryWord>>[];
    final excluded = <QueryWord>[];
    final groups = <List<QueryFilter>>[];
    final plain = StringBuffer();
    _Item? lastWord;
    for (final item in _items) {
      switch (item.kind) {
        case _Class.word:
          final word = item.word!;
          if (branches.isEmpty || item.orBefore) branches.add([]);
          branches.last.add(word);
          if (plain.isNotEmpty) plain.write(item.orBefore ? ' OR ' : ' ');
          plain.write(word.text);
          lastWord = item;
        case _Class.noise:
          if (plain.isNotEmpty) plain.write(' ');
          plain.write(item.word!.text);
        case _Class.excluded:
          excluded.add(item.word!);
        case _Class.filter:
          if (groups.isEmpty || !item.orBefore) groups.add([]);
          groups.last.add(item.filter!);
      }
    }
    // The word being typed is the last token of the text, and only when it
    // is a plain word: one with something after it is finished.
    if (endsInWord && lastWord != null) {
      final branch = branches.last;
      branch[branch.length - 1] = QueryWord(
        branch.last.text,
        prefix: true,
        span: branch.last.span,
      );
    }
    return SearchQuery(
      text: text,
      branches: branches,
      excluded: excluded,
      filterGroups: groups,
      containsText: plain.toString(),
      sort: _sort,
    );
  }

  /// The order [token] asks for, `sort:when`, or null: by a key the notes have,
  /// or by what a note has without one (`sortColumns`).
  QuerySort? _sortOf(String token, int start, int end) {
    if (!token.toLowerCase().startsWith('sort:')) return null;
    final down = token.startsWith('-', 5);
    final key = token.substring(down ? 6 : 5).toLowerCase();
    return sortColumns.containsKey(key) || fieldKeys.contains(key)
        ? QuerySort(key, down: down, span: (start: start, end: end))
        : null;
  }

  /// The end of the bare token at [from]: up to a space, but a quoted value
  /// after a `:` or an `=` and a `[[link]]` keep their spaces.
  int _bareEnd(int from) {
    var j = from;
    final n = text.length;
    while (j < n) {
      final unit = text.codeUnitAt(j);
      if (_isSpace(unit)) break;
      if (unit == 0x22 && j > from) {
        final before = text[j - 1];
        final close = before == ':' ? _quoteEnd(j) : -1;
        if (close > 0) {
          j = close + 1;
          continue;
        }
      }
      if (text.startsWith('[[', j)) {
        final close = text.indexOf(']]', j + 2);
        if (close > 0) {
          j = close + 2;
          continue;
        }
      }
      j++;
    }
    return j;
  }

  /// The closing quote of the quoted value opened at [open], or -1: a
  /// doubled quote inside the value is a quote of the value, not its end.
  int _quoteEnd(int open) {
    var at = text.indexOf('"', open + 1);
    while (at > 0 && at + 1 < text.length && text[at + 1] == '"') {
      at = text.indexOf('"', at + 2);
    }
    return at;
  }

  /// A `key = value` field at [from] (the `-` of an exclusion at [start]):
  /// `status = draft`, `status=draft`, `status =` for any value.
  QueryFilter? _fieldAt(int from, int start, bool negated) {
    final key = _identifier.matchAsPrefix(text, from);
    if (key == null) return null;
    final n = text.length;
    var j = key.end;
    while (j < n && _isBlank(text.codeUnitAt(j))) {
      j++;
    }
    if (j >= n || text[j] != '=') return null;
    j++;
    if (j < n && text[j] == '=') return null;
    while (j < n && _isBlank(text.codeUnitAt(j))) {
      j++;
    }
    var value = '';
    var end = j;
    if (j < n) {
      final quote = text[j];
      final close = switch (quote) {
        '"' => _quoteEnd(j),
        "'" => text.indexOf(quote, j + 1),
        _ => -1,
      };
      if (close > 0) {
        value = text.substring(j + 1, close);
        if (quote == '"') value = value.replaceAll('""', '"');
        end = close + 1;
      } else {
        end = _bareEnd(j);
        value = text.substring(j, end);
      }
    }
    return QueryFilter(
      kind: FilterKind.field,
      span: (start: start, end: end),
      negated: negated,
      key: key.group(0)!.toLowerCase(),
      value: value.trim(),
    );
  }

  /// The filter a bare [token] is, or null: `#tag`, `key:value` and the
  /// words of the grammar (`in:`, `path:`, `modified:`, `created:`, `has:`,
  /// `type:`, `linksto:`).
  QueryFilter? _colonFilter(String token, int start, int end, bool negated) {
    final span = (start: start, end: end);
    if (token.startsWith('#')) {
      final tag = normalizeTag(token);
      if (!_tag.hasMatch(tag)) return null;
      return QueryFilter(
        kind: FilterKind.tag,
        span: span,
        negated: negated,
        value: tag,
      );
    }
    final colon = token.indexOf(':');
    if (colon <= 0) return null;
    final name = token.substring(0, colon);
    var value = token.substring(colon + 1);
    // In quotes it is the text, whatever it looks like.
    final range = parseFieldRange(value);
    if (_identifier.matchAsPrefix(name)?.end != name.length) return null;
    // `https://…`, a time, a lone colon: text, not a filter.
    if (value.isEmpty || value.startsWith('//')) return null;
    if (value.length >= 2 && value.startsWith('"') && value.endsWith('"')) {
      value = value.substring(1, value.length - 1).replaceAll('""', '"');
    }
    value = value.trim();
    if (value.isEmpty) return null;
    final key = name.toLowerCase();
    switch (key) {
      case 'type':
        // The note's kind: its frontmatter `type:`, whatever the library has.
        return QueryFilter(
          kind: FilterKind.field,
          span: span,
          negated: negated,
          key: 'type',
          value: value,
        );
      case 'in' || 'path':
        final folder = value
            .replaceAll(r'\', '/')
            .replaceAll(RegExp(r'^/+|/+$'), '');
        if (folder.isEmpty) return null;
        return QueryFilter(
          kind: FilterKind.folder,
          span: span,
          negated: negated,
          value: folder,
        );
      case 'modified' || 'created':
        final dates = parseDateValue(value);
        if (dates == null) return null;
        return QueryFilter(
          kind: key == 'modified' ? FilterKind.modified : FilterKind.created,
          span: span,
          negated: negated,
          value: value,
          from: dates.from,
          until: dates.until,
        );
      case 'has':
        final kind = switch (value.toLowerCase()) {
          'link' || 'links' => FilterKind.hasLinks,
          'task' || 'tasks' => FilterKind.hasTasks,
          _ => null,
        };
        if (kind == null) return null;
        return QueryFilter(kind: kind, span: span, negated: negated);
      case 'linksto':
        final target = _linkTarget(value);
        if (target.isEmpty) return null;
        return QueryFilter(
          kind: FilterKind.linksTo,
          span: span,
          negated: negated,
          value: target,
        );
    }
    // The words of a note are counted, whatever its properties say.
    if (key == 'words' && range?.number != null) {
      return QueryFilter(
        kind: FilterKind.field,
        span: span,
        negated: negated,
        key: key,
        value: value,
        range: range,
      );
    }
    // A word and a colon is a filter only for a key the notes have: `error:404`
    // and `re:budget` are text.
    if (!fieldKeys.contains(key)) return null;
    return QueryFilter(
      kind: FilterKind.field,
      span: span,
      negated: negated,
      key: key,
      value: value,
      range: range,
    );
  }

  /// The note a `linksto:` value names: `[[Note|label]]`, `[[Note#Heading]]`
  /// or `Note.md` is `Note`.
  static String _linkTarget(String value) {
    var target = value;
    if (target.startsWith('[[')) {
      target = target.substring(2);
      if (target.endsWith(']]')) {
        target = target.substring(0, target.length - 2);
      }
    }
    for (final cut in const ['|', '#']) {
      final at = target.indexOf(cut);
      if (at >= 0) target = target.substring(0, at);
    }
    target = target.trim();
    if (target.toLowerCase().endsWith('.md')) {
      target = target.substring(0, target.length - 3);
    }
    return target;
  }

  static bool _isSpace(int unit) =>
      unit == 0x20 || (unit >= 0x09 && unit <= 0x0D) || unit == 0xA0;

  static bool _isBlank(int unit) => unit == 0x20 || unit == 0x09;
}

/// What the last token of the text was, for the word that is still being
/// typed.
enum _TokenEnd { none, word, or, other, dropped }
