import 'package:flutter/widgets.dart';
import 'package:niman/src/markdown/edit/grapheme_steps.dart';
import 'package:niman/src/markdown/edit/line_edit.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// How the letters of a text are changed.
enum CaseChange {
  /// Every letter a capital.
  upper,

  /// Every letter a small one.
  lower,

  /// The first letter of every word a capital, the rest small.
  title,
}

/// The edit that changes the case of the selection in [buffer] (#1392), or of
/// the word the caret is in or touches when nothing is selected; null when
/// there is no word, or the text already is as it should be.
///
/// A word is the run of letters, digits and underscores the caret moves by
/// (`isWordChar`), read a cluster at a time, so a letter with its accents
/// stays whole; in a title an apostrophe between two letters belongs to the
/// word (`don't` is `Don't`). A selection stays selected whatever the new
/// length; a caret stays at the same letter. Only the text changed is read.
LineEdit? caseEdit(
  SourceBuffer buffer,
  SelectionModel selection,
  CaseChange change,
) {
  final at = selection.clampTo(buffer.length);
  final int start;
  final int end;
  if (at.isCollapsed) {
    final word = _wordAt(GraphemeSteps.ofBuffer(buffer), at.caret);
    if (word == null) return null;
    (start, end) = word;
  } else {
    start = at.start;
    end = at.end;
  }
  final old = buffer.substring(start, end);
  final text = _convert(old, change);
  if (text == old) return null;
  final SelectionModel next;
  if (at.isCollapsed) {
    final before = _convert(old.substring(0, at.caret - start), change);
    next = SelectionModel.at(start + before.length);
  } else if (at.anchor <= at.extent) {
    next = SelectionModel(anchor: start, extent: start + text.length);
  } else {
    next = SelectionModel(anchor: start + text.length, extent: start);
  }
  return lineReplacement(
    buffer,
    start: start,
    end: end,
    text: text,
    selection: next,
  );
}

/// The word the caret is in or touches, or null: the run of word characters,
/// widened over an apostrophe between two letters.
(int, int)? _wordAt(GraphemeSteps steps, int caret) {
  var start = steps.runBackward(caret, word: true);
  var end = steps.runForward(caret, word: true);
  if (start == end) return null;
  while (start > 1 && _joinsLetters(steps, start - 1)) {
    start = steps.runBackward(start - 1, word: true);
  }
  while (end + 1 < steps.length && _joinsLetters(steps, end)) {
    end = steps.runForward(end + 1, word: true);
  }
  return (start, end);
}

/// Whether the apostrophe at [at] stands between two letters.
bool _joinsLetters(GraphemeSteps steps, int at) {
  final mark = steps.slice(at, at + 1);
  if (mark != "'" && mark != '’') return false;
  final before = steps.previous(at);
  return isWordChar(steps.slice(before, at)) &&
      isWordChar(steps.slice(at + 1, steps.next(at + 1)));
}

String _convert(String text, CaseChange change) => switch (change) {
  CaseChange.upper => text.toUpperCase(),
  CaseChange.lower => text.toLowerCase(),
  CaseChange.title => _titled(text),
};

String _titled(String text) {
  final clusters = text.characters.toList();
  final out = StringBuffer();
  var inWord = false;
  for (var at = 0; at < clusters.length; at++) {
    final cluster = clusters[at];
    final letter = isWordChar(cluster);
    final joiner =
        inWord &&
        (cluster == "'" || cluster == '’') &&
        at + 1 < clusters.length &&
        isWordChar(clusters[at + 1]);
    if (!letter && !joiner) {
      out.write(cluster);
      inWord = false;
    } else {
      out.write(
        inWord || !letter ? cluster.toLowerCase() : cluster.toUpperCase(),
      );
      inWord = true;
    }
  }
  return out.toString();
}
