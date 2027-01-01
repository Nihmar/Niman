// Niman — the app's own colors, taken from the logo.
//
// The mark is three colors: an anthracite ground, a cream "N", and one
// blue square. Night wears them as the logo does — cream on anthracite,
// the blue the accent — and day is the same three read from the other
// end, the cream become the ground and the anthracite the ink. The rest
// of the Markdown palette is a small cool family built around the blue,
// since the logo names only the one accent. A task list borrows from that
// family: the warm image color for a priority, the blues and the purple
// for projects and contexts, and a finished task in the markers' grey.

import 'package:flutter/material.dart';
import 'package:niman/src/core/theme_tokens.dart';

/// Niman's chrome at [brightness].
PaletteTokens nimanTokens(Brightness brightness) =>
    brightness == Brightness.dark ? _dark : _light;

/// Niman's Markdown colors at [brightness].
SyntaxColors nimanSyntax(Brightness brightness) =>
    brightness == Brightness.dark ? _darkSyntax : _lightSyntax;

// The three the logo is drawn with.
const Color _anthracite = Color(0xFF23262B); // the ground of the mark
const Color _cream = Color(0xFFF2EDE5); // the "N"

// The logo's square is #587CD3, which reads on neither ground: night has it
// lighter and day darker, so a word in the accent passes the contrast of body
// text on both.
const Color _blueOnAnthracite = Color(0xFF8FAAEE);

// Night — the logo's own look. The grounds step down from the mark's
// anthracite; the raised surfaces step up from it.
const PaletteTokens _dark = PaletteTokens(
  background: _anthracite,
  backdrop: Color(0xFF1B1D21),
  surface: Color(0xFF2C3037),
  surfaceHigh: Color(0xFF363B44),
  text: _cream,
  muted: Color(0xFFAAA69E),
  outline: Color(0xFF4A4F59),
  accent: _blueOnAnthracite,
  onAccent: Color(0xFF14213F),
  error: Color(0xFFE0687A),
);

const SyntaxColors _darkSyntax = SyntaxColors(
  dim: Color(0xFF6B7079),
  code: Color(0xFF7FD1C4),
  codeMuted: Color(0xFF6B7079),
  link: Color(0xFF7CA0E6),
  wikilink: _blueOnAnthracite,
  image: Color(0xFFD8A56B),
  task: Color(0xFF8FBF7F),
  quote: Color(0xFF9A968E),
  math: Color(0xFFC08CD8),
  tag: Color(0xFF6FB8CC),
  template: Color(0xFFA8C77A),
  todoPriority: Color(0xFFD8A56B),
  todoDate: Color(0xFF9A968E),
  todoProject: Color(0xFFC08CD8),
  todoContext: Color(0xFF7CA0E6),
  todoKeyValue: Color(0xFF7FD1C4),
  todoDone: Color(0xFF6B7079),
  calendarDate: Color(0xFF9A968E),
  calendarHead: Color(0xFF6B7079),
  // The mockups' goal green, which Night's template also wears.
  calendarGoal: Color(0xFFA8C77A),
  calendarTime: Color(0xFFD8A56B),
  calendarAside: Color(0xFF6B7079),
  calendarMismatch: Color(0xFFE0687A),
);

// Day — the same three colors turned over: the cream is the ground and
// the anthracite the ink.
const Color _blueOnCream = Color(0xFF4762BE);

const PaletteTokens _light = PaletteTokens(
  background: _cream,
  backdrop: Color(0xFFEAE4D8),
  surface: Color(0xFFEBE5DB),
  surfaceHigh: Color(0xFFDCD5C8),
  text: _anthracite,
  muted: Color(0xFF56595F),
  outline: Color(0xFFC4BDAF),
  accent: _blueOnCream,
  onAccent: _cream,
  error: Color(0xFFC0392B),
);

const SyntaxColors _lightSyntax = SyntaxColors(
  dim: Color(0xFF9B968C),
  code: Color(0xFF2E8C86),
  codeMuted: Color(0xFF9B968C),
  link: Color(0xFF3E63C7),
  wikilink: _blueOnCream,
  image: Color(0xFFB26A25),
  task: Color(0xFF4F8A3E),
  quote: Color(0xFF6E6A60),
  math: Color(0xFF8A44B0),
  tag: Color(0xFF217F94),
  template: Color(0xFF5E7F2A),
  todoPriority: Color(0xFFB26A25),
  todoDate: Color(0xFF56595F),
  todoProject: Color(0xFF8A44B0),
  todoContext: Color(0xFF3E63C7),
  todoKeyValue: Color(0xFF2E8C86),
  todoDone: Color(0xFF9B968C),
  calendarDate: Color(0xFF56595F),
  calendarHead: Color(0xFF9B968C),
  calendarGoal: Color(0xFF5E7F2A),
  calendarTime: Color(0xFFB26A25),
  calendarAside: Color(0xFF9B968C),
  calendarMismatch: Color(0xFFC0392B),
);
