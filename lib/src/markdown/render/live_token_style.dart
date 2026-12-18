/// The style a token has in the source view: the one place that says it, so
/// what a line is measured in and what it is drawn in cannot part (#1497).
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/core/theme_tokens.dart';
import 'package:niman/src/editor/highlight_style.dart';
import 'package:niman/src/editor/highlighting.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';

/// The style of [token] in [syntax]: its kind's, nested in the constructs
/// around it ([nestedTokenStyle]), and — in `live` ([live]) — inline code in
/// the theme's monospace face, as the read view draws it. The source pane is
/// monospace whole, so it has no run of its own.
///
/// A table's cells are measured and wrapped with this style as the lines
/// are drawn with it: a cell measured in another face is a column too
/// narrow for what is drawn in it.
TextStyle? liveTokenStyle(
  Token token,
  SyntaxColors syntax, {
  required bool dark,
  required bool live,
  required MarkdownTheme theme,
}) {
  final style = nestedTokenStyle(token, syntax, dark: dark);
  if (!live || token.kind != TokenKind.codeInline) return style;
  return (style ?? const TextStyle()).copyWith(
    fontFamily: theme.code.fontFamily,
    fontFamilyFallback: theme.code.fontFamilyFallback,
  );
}
