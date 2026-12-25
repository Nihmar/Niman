/// What an exported page prints for a fence that is a question (#1152, #1599):
/// its answer at the moment of the export.
library;

/// The answer to a fence, as plain data: it is made where the library is, on
/// the UI isolate, and read where the page is built, on another.
abstract interface class PrintedFence {
  /// It in the page.
  String toHtml();
}

/// The printed fences of a note, by [fenceKey].
typedef PrintedFences = Map<String, PrintedFence>;

/// A fence called [language] with [code] in it, as an export sends it to be
/// asked: its name on a line of its own over its body.
String fenceSource(String language, String code) =>
    '${language.toLowerCase()}\n$code';

/// The name and the body of a [fenceSource].
(String language, String body) readFenceSource(String source) {
  final end = source.indexOf('\n');
  return (source.substring(0, end), source.substring(end + 1));
}

/// How the fence [source] ([fenceSource]) is found among a note's printed
/// ones: its lines trimmed and the blank ones dropped, so the fence's indent
/// (a block in a list item) and the blank lines round a line change nothing.
String fenceKey(String source) => <String>[
  for (final line in source.split('\n'))
    if (line.trim().isNotEmpty) line.trim(),
].join('\n');

/// The names of the fences an export asks for.
const Set<String> askedFences = {'todo', 'view'};
