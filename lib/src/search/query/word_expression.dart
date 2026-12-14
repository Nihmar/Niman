/// A typed word as a piece of a full-text expression.
library;

/// [text] as a quoted full-text phrase, the quotes in it doubled, so that no
/// character of it is syntax; with [prefix] the words it starts too.
String wordExpression(String text, {bool prefix = false}) =>
    '"${text.replaceAll('"', '""')}"${prefix ? '*' : ''}';
