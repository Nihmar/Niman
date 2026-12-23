/// How words that go and words that come show, in the review of a book's
/// changes and in what a replace is about to do.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/theme_tokens.dart';

/// Words that come: underlined, on the tint of what is added.
TextStyle addedWordsStyle(BuildContext context) {
  final green = SyntaxColors.of(context).task;
  return TextStyle(
    backgroundColor: green.withValues(alpha: 0.18),
    decoration: TextDecoration.underline,
    decorationColor: green,
  );
}

/// Words that go: struck through, in the error colour.
TextStyle removedWordsStyle(BuildContext context) {
  final error = Theme.of(context).colorScheme.error;
  return TextStyle(
    color: error,
    decoration: TextDecoration.lineThrough,
    decorationColor: error,
  );
}
