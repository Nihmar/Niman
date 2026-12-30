/// How many notes folders hold (#1548), counted off the UI isolate.
library;

import 'package:niman/src/convert/convert_count_blocking.dart';
import 'package:niman/src/core/run_apart.dart';

/// How many Markdown notes the library-relative [folders] hold under the
/// library at [root] — '' being the whole library — at any depth.
///
/// Counted as the conversion walks: nothing whose name starts with a dot,
/// no link followed. It reads the disk on an isolate, so a library of a
/// million notes does not hold the UI; a folder that is gone holds none.
Future<int> countNotesOnDisk(String root, List<String> folders) =>
    runApart(() => countNotesSync(root, folders));
