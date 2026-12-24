import 'package:flutter/foundation.dart';
import 'package:niman/src/attachments/unused/text_names.dart';

/// A text of the library as it was last read: what it names, and the file it
/// was then (#1581).
@immutable
final class ReadText {
  /// What was read of a file of [size] bytes, last changed at [modified].
  const new({
    required this.size,
    required this.modified,
    required this.settled,
    required this.names,
    this.linked = const {},
    this.written = const {},
  });

  /// Its length in bytes, on disk.
  final int size;

  /// When it was last changed on disk, in microseconds.
  final int modified;

  /// Whether another change would show in [modified]: not when the file was
  /// read within the second it was written in, all that Windows tells.
  final bool settled;

  /// What its text names, for the question of a mention.
  final TextNames names;

  /// What its links name, the extension left out or not, as the index looks a
  /// name up; empty unless its links are uses.
  final Set<String> linked;

  /// The names with an extension its text has anywhere; empty unless each is
  /// a use.
  final Set<String> written;
}
