import 'package:flutter/services.dart';

/// [delta], a keyboard's edit, short enough for a log line.
String deltaForLog(TextEditingDelta delta) => switch (delta) {
  TextEditingDeltaInsertion() =>
    'ins@${delta.insertionOffset}'
        '+${delta.textInserted.length} '
        '"${delta.textInserted.replaceAll('\n', '⏎')}"',
  TextEditingDeltaDeletion() =>
    'del ${delta.deletedRange.start}..${delta.deletedRange.end}',
  TextEditingDeltaReplacement() =>
    'repl ${delta.replacedRange.start}..${delta.replacedRange.end}'
        '+${delta.replacementText.length}',
  TextEditingDeltaNonTextUpdate() => 'sel ${delta.selection.start}',
  _ => 'delta',
};
