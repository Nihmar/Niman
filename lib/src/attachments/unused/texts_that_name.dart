/// Which files of a library are texts that may name another (#1581).
library;

import 'package:niman/src/attachments/attachment_kind.dart';
import 'package:path/path.dart' as p;

/// The files Niman keeps at the root of a library for itself: the tasks and
/// the events.
const List<String> keptAtTheRoot = ['todo.txt', 'done.txt', 'calendar.txt'];

/// Whether [name] is a note's.
bool isNoteName(String name) => name.toLowerCase().endsWith('.md');

/// Whether the file [name], which is no note, may be a text: every one but
/// those known to be something else, so a kind never heard of is looked at.
bool mayNameFiles(String name) =>
    isKnownText(name) || !notTexts.contains(p.extension(name).toLowerCase());

/// Whether [name] is a text's by its extension.
bool isKnownText(String name) =>
    _texts.contains(p.extension(name).toLowerCase());

const Set<String> _texts = {
  '.svg', '.txt', '.text', '.markdown', '.html', '.htm', '.xhtml', '.css', //
  '.csv', '.tsv', '.json', '.jsonl', '.canvas', '.xml', '.yaml', '.yml',
  '.toml', '.ini', '.rtf', '.tex', '.bib', '.opml', '.js', '.ts', '.org',
  '.rst', '.adoc', '.excalidraw', '.drawio', '.m3u', '.m3u8',
};

/// The extensions of what is no text, or a text packed so that no name can be
/// read in it.
final Set<String> notTexts = {
  ...AttachmentKind.image.extensions,
  ...AttachmentKind.audio.extensions,
  ...AttachmentKind.bookExtensions,
  '.xls', '.xlsx', '.ods', '.doc', '.docx', '.odt', '.ppt', '.pptx', //
  '.odp', '.pages', '.numbers', '.key',
  '.mp4', '.m4v', '.mov', '.mkv', '.webm', '.avi', '.wmv', '.mpg', '.mpeg',
  '.wma', '.aiff', '.aif', '.amr', '.mid', '.midi', '.caf',
  '.ico', '.heif', '.psd', '.raw', '.cr2', '.nef', '.dng', '.jxl', '.xcf',
  '.zip', '.7z', '.rar', '.gz', '.bz2', '.xz', '.zst', '.tar', '.tgz',
  '.exe', '.dll', '.so', '.dylib', '.bin', '.iso', '.dmg', '.apk', '.msi',
  '.jar', '.class', '.wasm', '.ttf', '.otf', '.woff', '.woff2',
  '.sqlite', '.db', '.mobi', '.azw', '.azw3', '.djvu',
}..remove('.svg');
