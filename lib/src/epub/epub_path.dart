/// How a file of a book names another (#1138).
library;

import 'package:niman/src/core/percent.dart';
import 'package:path/path.dart' as p;

/// [href], as written in a file of folder [dir], as a path in the zip; its
/// fragment is left out.
String epubPathOf(String dir, String href) {
  final hash = href.indexOf('#');
  final bare = hash < 0 ? href : href.substring(0, hash);
  // A book spells a name either way — `cit%C3%A9.xhtml`, or the raw UTF-8
  // `cité.xhtml` that most books with accents or CJK names write — and a
  // stray `%` is a character of it: [percentDecoded] reads all three.
  final decoded = percentDecoded(bare);
  final joined = dir.isEmpty || dir == '.'
      ? decoded
      : p.posix.join(dir, decoded);
  return p.posix.normalize(joined);
}
