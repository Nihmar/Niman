/// JSON read with the place of each value in the text (#1608).
///
/// `jsonDecode` gives the values and not where they sit, and a whiteboard
/// rewrites only what an edit touches, keeping every other byte of the file.
/// This small parser keeps the span of every value, member and item, and
/// decodes the same JSON a strict decoder does: no comments, no trailing
/// commas, no lone control characters in strings.
library;

/// A JSON value as it was read, with the [start] and [end] offsets in the
/// text of its token.
sealed class JsonSpanned {
  const new(this.start, this.end);

  /// Offset of the first character of the value.
  final int start;

  /// Offset just past the last character of the value.
  final int end;
}

/// An object `{…}` and its members, in the order they were written.
final class JsonSpannedObject extends JsonSpanned {
  /// The object from [start] to [end] with its [members].
  const new(super.start, super.end, this.members);

  /// The members, in file order.
  final List<JsonMember> members;

  /// The last member named [key], or null; JSON's own rule for a repeated
  /// key is the last one.
  JsonMember? member(String key) {
    for (var i = members.length - 1; i >= 0; i--) {
      if (members[i].key == key) return members[i];
    }
    return null;
  }
}

/// One `"key": value` of an object.
final class JsonMember {
  /// The member [key] from its quotes to its [value].
  const new({
    required this.key,
    required this.keyStart,
    required this.keyEnd,
    required this.value,
  });

  /// The decoded key.
  final String key;

  /// Offset of the opening quote of the key.
  final int keyStart;

  /// Offset just past the closing quote of the key.
  final int keyEnd;

  /// The value after the colon.
  final JsonSpanned value;
}

/// An array `[…]` and its items, in order.
final class JsonSpannedArray extends JsonSpanned {
  /// The array from [start] to [end] with its [items].
  const new(super.start, super.end, this.items);

  /// The items, in file order.
  final List<JsonSpanned> items;
}

/// A string token.
final class JsonSpannedString extends JsonSpanned {
  /// The string from [start] to [end], decoded as [value].
  const new(super.start, super.end, this.value);

  /// The decoded string.
  final String value;
}

/// A number token.
final class JsonSpannedNumber extends JsonSpanned {
  /// The number from [start] to [end], as [value].
  const new(super.start, super.end, this.value);

  /// The number as an `int` when it fits one, a `double` otherwise.
  final num value;
}

/// `true` or `false`.
final class JsonSpannedBool extends JsonSpanned {
  /// The boolean from [start] to [end], as [value].
  const new(super.start, super.end, {required this.value});

  /// The boolean.
  final bool value;
}

/// `null`.
final class JsonSpannedNull extends JsonSpanned {
  /// The `null` from [start] to [end].
  const new(super.start, super.end);
}

/// Text that is not JSON, with where the parser stopped.
final class JsonSpanException implements Exception {
  /// The failure [message] at [offset].
  const new(this.message, this.offset);

  /// What is wrong.
  final String message;

  /// Offset of the offending character, or the end of the text.
  final int offset;

  @override
  String toString() => '$message at offset $offset';
}

/// Reads [text] as one JSON document, keeping the span of every part.
///
/// Throws [JsonSpanException] for text that is not one JSON value with
/// nothing but whitespace around it.
JsonSpanned parseJsonSpans(String text) => _JsonSpanParser(text).parse();

final class _JsonSpanParser {
  new(this.text) : _length = text.length;

  final String text;
  final int _length;
  int _at = 0;

  /// Deep enough for any real file, shallow enough that a hostile one
  /// cannot overflow the stack.
  static const int _maxDepth = 256;

  JsonSpanned parse() {
    // A byte order mark is the file's, not the document's.
    if (text.startsWith('\u{FEFF}')) _at = 1;
    _skipWhitespace();
    if (_at >= _length) _fail('empty JSON document');
    final value = _value(0);
    _skipWhitespace();
    if (_at != _length) _fail('unexpected text after the JSON value');
    return value;
  }

  Never _fail(String message) => throw JsonSpanException(message, _at);

  void _skipWhitespace() {
    while (_at < _length) {
      final code = text.codeUnitAt(_at);
      if (code == 0x20 || code == 0x09 || code == 0x0A || code == 0x0D) {
        _at++;
      } else {
        return;
      }
    }
  }

  JsonSpanned _value(int depth) {
    if (depth > _maxDepth) _fail('JSON nested too deeply');
    _skipWhitespace();
    if (_at >= _length) _fail('a JSON value was expected');
    final code = text.codeUnitAt(_at);
    switch (code) {
      case 0x7B: // {
        return _object(depth);
      case 0x5B: // [
        return _array(depth);
      case 0x22: // "
        return _string();
      case 0x74: // t
        return _literal('true', value: true);
      case 0x66: // f
        return _literal('false', value: false);
      case 0x6E: // n
        return _null();
      default:
        if (code == 0x2D || (code >= 0x30 && code <= 0x39)) {
          return _number();
        }
        _fail('a JSON value was expected');
    }
  }

  JsonSpanned _literal(String word, {required bool value}) {
    final start = _at;
    if (!text.startsWith(word, _at)) _fail('"$word" was expected');
    _at += word.length;
    return JsonSpannedBool(start, _at, value: value);
  }

  JsonSpanned _null() {
    final start = _at;
    if (!text.startsWith('null', _at)) _fail('"null" was expected');
    _at += 4;
    return JsonSpannedNull(start, _at);
  }

  JsonSpannedObject _object(int depth) {
    final start = _at;
    _at++; // {
    _skipWhitespace();
    final members = <JsonMember>[];
    if (_at < _length && text.codeUnitAt(_at) == 0x7D) {
      _at++;
      return JsonSpannedObject(start, _at, members);
    }
    while (true) {
      _skipWhitespace();
      if (_at >= _length || text.codeUnitAt(_at) != 0x22) {
        _fail('an object key was expected');
      }
      final key = _string();
      _skipWhitespace();
      if (_at >= _length || text.codeUnitAt(_at) != 0x3A) {
        _fail('":" was expected after the object key');
      }
      _at++;
      final value = _value(depth + 1);
      members.add(
        JsonMember(
          key: key.value,
          keyStart: key.start,
          keyEnd: key.end,
          value: value,
        ),
      );
      _skipWhitespace();
      if (_at >= _length) _fail('an object was not closed');
      final code = text.codeUnitAt(_at);
      if (code == 0x2C) {
        _at++;
        _skipWhitespace();
        if (_at < _length && text.codeUnitAt(_at) == 0x7D) {
          _fail('a trailing comma is not JSON');
        }
        continue;
      }
      if (code == 0x7D) {
        _at++;
        return JsonSpannedObject(start, _at, members);
      }
      _fail('"," or "}" was expected');
    }
  }

  JsonSpannedArray _array(int depth) {
    final start = _at;
    _at++; // [
    _skipWhitespace();
    final items = <JsonSpanned>[];
    if (_at < _length && text.codeUnitAt(_at) == 0x5D) {
      _at++;
      return JsonSpannedArray(start, _at, items);
    }
    while (true) {
      items.add(_value(depth + 1));
      _skipWhitespace();
      if (_at >= _length) _fail('an array was not closed');
      final code = text.codeUnitAt(_at);
      if (code == 0x2C) {
        _at++;
        _skipWhitespace();
        if (_at < _length && text.codeUnitAt(_at) == 0x5D) {
          _fail('a trailing comma is not JSON');
        }
        continue;
      }
      if (code == 0x5D) {
        _at++;
        return JsonSpannedArray(start, _at, items);
      }
      _fail('"," or "]" was expected');
    }
  }

  JsonSpannedString _string() {
    final start = _at;
    _at++; // opening quote
    var chunk = _at;
    // Most strings have no escape: they are the text itself.
    while (_at < _length) {
      final code = text.codeUnitAt(_at);
      if (code == 0x22) {
        final plain = text.substring(chunk, _at++);
        return JsonSpannedString(start, _at, plain);
      }
      if (code == 0x5C || code < 0x20) break;
      _at++;
    }
    final out = StringBuffer();
    while (_at < _length) {
      final code = text.codeUnitAt(_at);
      if (code == 0x22) {
        out.write(text.substring(chunk, _at));
        _at++;
        return JsonSpannedString(start, _at, out.toString());
      }
      if (code < 0x20) _fail('a control character is not allowed in JSON');
      if (code != 0x5C) {
        _at++;
        continue;
      }
      out.write(text.substring(chunk, _at));
      _at++;
      if (_at >= _length) _fail('a string was not closed');
      final escape = text.codeUnitAt(_at);
      _at++;
      switch (escape) {
        case 0x22:
        case 0x5C:
        case 0x2F:
          out.writeCharCode(escape);
        case 0x62:
          out.writeCharCode(0x08);
        case 0x66:
          out.writeCharCode(0x0C);
        case 0x6E:
          out.writeCharCode(0x0A);
        case 0x72:
          out.writeCharCode(0x0D);
        case 0x74:
          out.writeCharCode(0x09);
        case 0x75:
          if (_at + 4 > _length) _fail(r'a short \u escape');
          var value = 0;
          for (var i = _at; i < _at + 4; i++) {
            final digit = _hexDigit(text.codeUnitAt(i));
            if (digit < 0) _fail(r'a bad \u escape');
            value = value << 4 | digit;
          }
          out.writeCharCode(value);
          _at += 4;
        default:
          _fail('a bad escape in a string');
      }
      chunk = _at;
    }
    _fail('a string was not closed');
  }

  JsonSpannedNumber _number() {
    final start = _at;
    if (text.codeUnitAt(_at) == 0x2D) _at++;
    if (_at >= _length) _fail('a number was cut short');
    final first = text.codeUnitAt(_at);
    if (first == 0x30) {
      _at++;
    } else if (first >= 0x31 && first <= 0x39) {
      _at++;
      while (_at < _length && _isDigit(text.codeUnitAt(_at))) {
        _at++;
      }
    } else {
      _fail('a digit was expected in the number');
    }
    var fraction = false;
    if (_at < _length && text.codeUnitAt(_at) == 0x2E) {
      fraction = true;
      _at++;
      if (_at >= _length || !_isDigit(text.codeUnitAt(_at))) {
        _fail('a digit was expected after the point');
      }
      while (_at < _length && _isDigit(text.codeUnitAt(_at))) {
        _at++;
      }
    }
    var exponent = false;
    if (_at < _length &&
        (text.codeUnitAt(_at) == 0x65 || text.codeUnitAt(_at) == 0x45)) {
      exponent = true;
      _at++;
      if (_at < _length &&
          (text.codeUnitAt(_at) == 0x2B || text.codeUnitAt(_at) == 0x2D)) {
        _at++;
      }
      if (_at >= _length || !_isDigit(text.codeUnitAt(_at))) {
        _fail('a digit was expected in the exponent');
      }
      while (_at < _length && _isDigit(text.codeUnitAt(_at))) {
        _at++;
      }
    }
    final token = text.substring(start, _at);
    final value = !fraction && !exponent
        ? int.tryParse(token) ?? double.tryParse(token)
        : double.tryParse(token);
    if (value == null || (value is double && !value.isFinite)) {
      _fail('a number is out of range');
    }
    return JsonSpannedNumber(start, _at, value);
  }

  static int _hexDigit(int code) => switch (code) {
    >= 0x30 && <= 0x39 => code - 0x30,
    >= 0x41 && <= 0x46 => code - 0x37,
    >= 0x61 && <= 0x66 => code - 0x57,
    _ => -1,
  };

  static bool _isDigit(int code) => code >= 0x30 && code <= 0x39;
}
