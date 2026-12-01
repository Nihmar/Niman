/// A URL on the clipboard turned into a Markdown link over selected text
/// (#1397): what a paste over a selection and Ctrl/⌘+K write.
///
/// The link is always `[text](url)`, whatever link format the library
/// writes: a wikilink has no place for an address.
library;

/// The schemes whose address is `scheme://…`.
const Set<String> _hierarchical = {
  'http',
  'https',
  'ftp',
  'ftps',
  'sftp',
  'ssh',
  'file',
  'irc',
};

/// The schemes whose address follows the colon.
const Set<String> _opaque = {'mailto', 'tel', 'sms', 'geo', 'magnet'};

final RegExp _scheme = RegExp(r'^([A-Za-z][A-Za-z0-9+.-]*):(.*)$');

/// [clipboard] as the one URL it is, trimmed, or null.
///
/// One line, no white space in it (a `file:` address may have spaces: a path
/// copied from a file manager is written so), one of the known schemes: a
/// sentence that happens to start with `https://` is a sentence.
String? clipboardUrl(String? clipboard) {
  if (clipboard == null) return null;
  final text = clipboard.trim();
  if (text.isEmpty) return null;
  final match = _scheme.firstMatch(text);
  if (match == null) return null;
  final scheme = match[1]!.toLowerCase();
  final rest = match[2]!;
  if (rest.contains('\n') || rest.contains('\r')) return null;
  if (_hierarchical.contains(scheme)) {
    if (!rest.startsWith('//') || rest.length < 3) return null;
    if (scheme != 'file' && rest.contains(_white)) return null;
    return text;
  }
  if (_opaque.contains(scheme) && rest.isNotEmpty && !rest.contains(_white)) {
    return text;
  }
  return null;
}

final RegExp _white = RegExp(r'\s');

/// Whether [selected] is an address already, a URL or a `www.` one: text
/// that is a link by itself is not made the text of another.
bool isAddress(String selected) {
  final text = selected.trim();
  return clipboardUrl(text) != null ||
      RegExp(r'^www\.\S+$', caseSensitive: false).hasMatch(text);
}

/// What replaces [selected] when [url] is pasted over it: the text made a
/// link to it, the white space at its ends left outside; or null when the
/// paste stays text.
///
/// Null for a selection that is empty or blank, that spans lines, that is an
/// address itself, or that holds a link already — nesting one in another is
/// no link.
String? linkOverSelection(String selected, String url) {
  if (selected.contains('\n') || selected.contains('\r')) return null;
  final label = selected.trim();
  if (label.isEmpty || isAddress(label)) return null;
  if (label.contains('](') || label.contains('[[') || label.contains(']]')) {
    return null;
  }
  final start = selected.indexOf(label);
  return '${selected.substring(0, start)}'
      '${markdownLink(label, url)}'
      '${selected.substring(start + label.length)}';
}

/// `[label](url)`, written so that it reads back as that link: the label's
/// brackets that nothing balances are escaped, the address put between `<…>`
/// when it has what would end it.
String markdownLink(String label, String url) =>
    '[${linkLabel(label)}](${linkDestination(url)})';

/// [label] as the text of a link: a `[` or `]` with no partner is escaped,
/// so it cannot close or open the link early. Brackets in a code span, and
/// ones already escaped, are left as they are.
String linkLabel(String label) {
  final open = <int>[];
  final escape = <int>{};
  var i = 0;
  while (i < label.length) {
    final c = label[i];
    if (c == r'\') {
      i += 2;
      continue;
    }
    if (c == '`') {
      i = _afterCodeSpan(label, i);
      continue;
    }
    if (c == '[') {
      open.add(i);
    } else if (c == ']') {
      if (open.isEmpty) {
        escape.add(i);
      } else {
        open.removeLast();
      }
    }
    i++;
  }
  escape.addAll(open);
  final out = StringBuffer();
  for (var at = 0; at < label.length; at++) {
    if (escape.contains(at)) out.write(r'\');
    out.write(label[at]);
  }
  // A last backslash would escape the `]` that closes the label.
  var trailing = 0;
  while (trailing < label.length &&
      label[label.length - 1 - trailing] == r'\') {
    trailing++;
  }
  if (trailing.isOdd) out.write(r'\');
  return out.toString();
}

/// Where the scan goes on after a backtick run at [from]: past the span it
/// opens, or past the run when nothing closes it.
int _afterCodeSpan(String text, int from) {
  var end = from;
  while (end < text.length && text[end] == '`') {
    end++;
  }
  final run = end - from;
  var i = end;
  while (i < text.length) {
    if (text[i] != '`') {
      i++;
      continue;
    }
    var close = i;
    while (close < text.length && text[close] == '`') {
      close++;
    }
    if (close - i == run) return close;
    i = close;
  }
  return end;
}

/// [url] as a link destination: as it is when it can stand bare, between
/// angle brackets when it has white space, an angle bracket or a parenthesis
/// nothing balances. A backslash is percent-encoded, which no escape reads.
String linkDestination(String url) {
  final text = url.replaceAll(r'\', '%5C');
  if (!_needsAngles(text)) return text;
  return '<${text.replaceAll('<', '%3C').replaceAll('>', '%3E')}>';
}

bool _needsAngles(String url) {
  if (url.isEmpty) return true;
  var depth = 0;
  for (final unit in url.codeUnits) {
    if (unit <= 0x20 || unit == 0x7f || unit == 0x3c || unit == 0x3e) {
      return true;
    }
    if (unit == 0x28) depth++;
    if (unit == 0x29 && --depth < 0) return true;
  }
  return depth != 0;
}
