/// The book whose look sheet is open: what the sheet needs to know of it.
library;

import 'package:flutter/painting.dart';

/// Opens the sheet that sets how the books look, from the book [target]; a
/// pointer's menu grows from [anchor], the control that opened it.
typedef EpubLookRequest = void Function(Rect? anchor, EpubLookTarget target);

/// A book open in a pane, as its look sheet sees it.
final class EpubLookTarget {
  /// The book in [language].
  const new({required this.language});

  /// The language it says it is in, a BCP 47 tag, which its words are divided
  /// by; null when it says none.
  final String? language;
}
