// The formats on at the caret, for the toolbar's pressed state (#246): the
// answer is a property of the caret, so it is tested as one — a note, a caret,
// and the buttons that should be lit.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/markdown/active_formats.dart';
import 'package:niman/src/markdown/edit/caret_motion.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/source_styler.dart';

/// The formats on at [column] of [line] in [note], read through the real
/// styler: the tokens under test are the ones the colours are drawn from, not
/// a fixture's idea of them.
Set<ToolbarItem> _rawActiveAt(String note, int line, int column) {
  final buffer = SourceBuffer.fromText(note);
  final text = buffer.lineAt(line);
  return activeFormatsOf(
    text: text,
    tokens: SourceStyler(buffer).tokensOf(line),
    run: runAround(text, column),
  );
}

/// What the line is, as the heading strip lights it, and nothing else.
const Set<ToolbarItem> _levels = {
  ToolbarItem.body,
  ToolbarItem.heading1,
  ToolbarItem.heading2,
  ToolbarItem.heading3,
  ToolbarItem.heading4,
  ToolbarItem.heading5,
  ToolbarItem.heading6,
};

/// [_rawActiveAt] without the heading strip's: every line is body text or a
/// heading of some level, which the tests of the formats do not ask about.
Set<ToolbarItem> _activeAt(String note, int line, int column) =>
    _rawActiveAt(note, line, column).difference(_levels);

void main() {
  test('an inline format is on while the caret is in its own text', () {
    expect(_activeAt('**bold**\n', 0, 3), {ToolbarItem.bold});
    expect(_activeAt('*italic*\n', 0, 2), {ToolbarItem.italic});
    expect(_activeAt('~~strike~~\n', 0, 3), {ToolbarItem.strikethrough});
    expect(_activeAt('`code`\n', 0, 2), {ToolbarItem.inlineCode});
    expect(_activeAt('[text](u)\n', 0, 2), {ToolbarItem.link});
    expect(_activeAt('[[wiki]]\n', 0, 3), {ToolbarItem.link});
    // The two the toolbar writes as HTML.
    expect(_activeAt('<u>under</u>\n', 0, 5), {ToolbarItem.underline});
    expect(_activeAt('x<sup>2</sup>\n', 0, 6), {ToolbarItem.superscript});
    expect(_activeAt('x<sub>2</sub>\n', 0, 6), {ToolbarItem.subscript});
    expect(
      _activeAt(
        r'a $x^2$ b'
        '\n',
        0,
        4,
      ),
      {ToolbarItem.inlineMath},
    );
  });

  test('formats inside one another are all on', () {
    // `<u>**x**</u>` is one bold stretch with the underline around it.
    expect(_activeAt('<u>**xyz**</u>\n', 0, 7), {
      ToolbarItem.bold,
      ToolbarItem.underline,
    });
    expect(_activeAt('**a ~~bcd~~ e**\n', 0, 7), {
      ToolbarItem.bold,
      ToolbarItem.strikethrough,
    });
  });

  test('a format one word over is not on', () {
    // The toolbar says what is on *at the caret*, so the syntax of the next
    // word is dark until the caret is in it.
    expect(_activeAt('a **bold** b\n', 0, 0), isEmpty);
    expect(_activeAt('a [[wiki]] e `code`\n', 0, 0), isEmpty);
    // ...and the caret's own word, markers and all, is what is asked.
    expect(_activeAt('a **bold** b\n', 0, 5), {ToolbarItem.bold});
    expect(_activeAt('a **bold** b\n', 0, 9), {
      ToolbarItem.bold,
    }, reason: 'the closing pair belongs to the word it closes');
    expect(_activeAt('a [[wiki]] e `code`\n', 0, 15), {
      ToolbarItem.inlineCode,
    }, reason: 'the second run, not the first');
  });

  test('a phrase reads as one format, not as the word inside it', () {
    // The one place this deliberately differs from the reveal: the reveal shows
    // only the markers of the word being edited, while the toolbar has to say
    // "you are writing in bold" from anywhere inside the phrase.
    expect(_activeAt('**a very long bold phrase**\n', 0, 10), {
      ToolbarItem.bold,
    });
  });

  test('a structural mark follows the line, not the word', () {
    expect(_activeAt('# Titolo\n', 0, 4), {ToolbarItem.heading});
    expect(_activeAt('- item\n', 0, 4), {ToolbarItem.list});
    expect(_activeAt('1. item\n', 0, 4), {ToolbarItem.orderedList});
    // A task is the checkbox list's, not the bulleted list's (#263); a
    // numbered task is both numbered and a task.
    expect(_activeAt('- [ ] item\n', 0, 8), {ToolbarItem.checklist});
    expect(_activeAt('1. [x] item\n', 0, 8), {
      ToolbarItem.orderedList,
      ToolbarItem.checklist,
    });
    expect(_activeAt('> quote\n', 0, 3), {ToolbarItem.quote});
    expect(_activeAt('```\ncode here\n```\n', 1, 2), {ToolbarItem.code});
  });

  test('inline code and a code block are two formats', () {
    expect(_activeAt('`code`\n', 0, 2), isNot(contains(ToolbarItem.code)));
    expect(
      _activeAt('```\ncode here\n```\n', 1, 2),
      isNot(contains(ToolbarItem.inlineCode)),
    );
  });

  test('a heading lights its own level, any other line is body text', () {
    for (var level = 1; level <= 6; level++) {
      expect(_rawActiveAt('${'#' * level} Titolo\n', 0, 3 + level), {
        ToolbarItem.heading,
        ToolbarItem.headingOf(level)!,
      });
    }
    expect(_rawActiveAt('plain text\n', 0, 4), {ToolbarItem.body});
    expect(_rawActiveAt('- item\n', 0, 4), {
      ToolbarItem.list,
      ToolbarItem.body,
    });
    // A closing run of hashes is not a level of its own.
    expect(_rawActiveAt('## Titolo ##\n', 0, 5), {
      ToolbarItem.heading,
      ToolbarItem.heading2,
    });
    // `#tag` is a tag, and a line of body text.
    expect(_rawActiveAt('#tag\n', 0, 2), {ToolbarItem.body});
  });

  test('a quote holding a heading is both', () {
    expect(_activeAt('> # Titolo\n', 0, 6), {
      ToolbarItem.quote,
      ToolbarItem.heading,
    });
    expect(_rawActiveAt('> ## Titolo\n', 0, 6), contains(ToolbarItem.heading2));
  });

  test('what the tokenizer cannot see stays dark', () {
    // An image is an insert action, as it is in the legacy WYSIWYG; a tag and
    // a horizontal rule are not formats the toolbar toggles; `<u>` and `<sup>`
    // have no token of their own, so their buttons stay dark rather than lie.
    expect(_activeAt('![alt](u)\n', 0, 3), isEmpty);
    expect(_activeAt('---\n', 0, 1), isEmpty);
    expect(_activeAt('#tag\n', 0, 2), isEmpty);
    expect(_activeAt('plain text\n', 0, 4), isEmpty);
  });
}
