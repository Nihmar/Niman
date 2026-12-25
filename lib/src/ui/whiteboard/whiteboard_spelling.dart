/// The spelling of a card being written (#1610): the words the library's
/// dictionaries do not know are underlined, as in a note, and the menu of the
/// field has what they could be.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/editor/highlighting.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';

/// The text of a card, with its misspelled words underlined.
final class WhiteboardTextController extends TextEditingController {
  /// The text [text], checked by [spell], or by nobody.
  new({required String text, this.spell}) : super(text: text) {
    spell?.addListener(notifyListeners);
  }

  /// The library's spelling.
  final EditorSpellCheck? spell;

  @override
  void dispose() {
    spell?.removeListener(notifyListeners);
    super.dispose();
  }

  String? _read;

  /// The lines of the text [_read]: where each starts, what it says, and what
  /// of it is no prose.
  List<(int, String, List<TextRange>)> _lines = const [];

  void _readLines() {
    if (_read == text) return;
    _read = text;
    final document = HighlightDocument.fromText(text);
    var at = 0;
    _lines = [
      for (final (i, line) in text.split('\n').indexed)
        (
          (at += line.length + 1) - line.length - 1,
          line,
          spellSkipRanges(document.lineAt(i).tokens),
        ),
    ];
  }

  /// The misspelled words, in the text's own offsets, but the one being typed:
  /// it is not judged yet.
  List<TextRange> get misspelled {
    final spell = this.spell;
    if (spell == null || !spell.available) return const [];
    _readLines();
    final caret = selection.isCollapsed ? selection.end : -1;
    return [
      for (final (i, (at, line, skip)) in _lines.indexed)
        for (final word in spell.rangesFor(i, line, skip: skip))
          if (at + word.end != caret)
            TextRange(start: at + word.start, end: at + word.end),
    ];
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    required bool withComposing,
    TextStyle? style,
  }) {
    final words = misspelled;
    if (words.isEmpty) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    final typing = withComposing && value.isComposingRangeValid
        ? value.composing
        : TextRange.empty;
    final cuts = {
      0,
      text.length,
      for (final word in words) ...[word.start, word.end],
      if (typing.isValid) ...[typing.start, typing.end],
    }.toList()..sort();
    final wrong = TextStyle(
      decoration: TextDecoration.underline,
      decorationStyle: TextDecorationStyle.wavy,
      decorationColor: Theme.of(context).colorScheme.error,
    );
    const composing = TextStyle(decoration: TextDecoration.underline);
    bool within(TextRange range, int at) => at >= range.start && at < range.end;
    return TextSpan(
      style: style,
      children: [
        for (var i = 0; i + 1 < cuts.length; i++)
          TextSpan(
            text: text.substring(cuts[i], cuts[i + 1]),
            style: typing.isValid && within(typing, cuts[i])
                ? composing
                : words.any((word) => within(word, cuts[i]))
                ? wrong
                : null,
          ),
      ],
    );
  }

  /// The menu's entries for the misspelled word the caret is in: what it could
  /// be, and the way into the library's own dictionary. [replace] writes one
  /// in place of the word, and [close] shuts the menu.
  List<ContextMenuButtonItem> menu({
    required void Function(TextRange word, String by) replace,
    required VoidCallback close,
  }) {
    final spell = this.spell;
    if (spell == null || !selection.isValid) return const [];
    final word = misspelled
        .where((it) => selection.start >= it.start && selection.end <= it.end)
        .firstOrNull;
    if (word == null) return const [];
    final written = word.textInside(text);
    return [
      for (final by in spell.suggestionsFor(written).take(4))
        ContextMenuButtonItem(
          label: by,
          onPressed: () {
            close();
            replace(word, by);
          },
        ),
      ?addToDictionaryItem(
        spell: spell,
        text: text,
        start: word.start,
        end: word.end,
        onDismiss: close,
      ),
    ];
  }
}
