/// The colors a holiday's drawing takes from the theme.
library;

import 'package:flutter/material.dart';

/// The colors of [scheme] by the names the drawings call them: the grounds are
/// the theme's own surfaces, the rest is drawn for a light or a dark one.
Map<String, Color> holidayColors(ColorScheme scheme) => {
  'g0': scheme.surface,
  'g1': scheme.surfaceContainerHigh,
  'g2': scheme.surfaceContainer,
  ...scheme.brightness == Brightness.dark ? _dark : _light,
};

const Map<String, Color> _light = {
  'cord': Color(0xFF8B867B),
  'cap': Color(0xFF5C5F66),
  'cuff': Color(0xFFC4BDAF),
  'night': Color(0xFF3D3350),
  'far': Color(0xFFB9C9B0),
  'far2': Color(0xFFADBFA4),
  'shade': Color(0xFF23262B),
  'snow': Color(0xFFB9C4DC),
  'b1': Color(0xFFC9C1B2),
  'b2': Color(0xFFBAB2A3),
  'pane': Color(0xFFDED7CA),
  'tower': Color(0xFF8D8677),
  'tower2': Color(0xFF5D5850),
  'moon': Color(0xFFECD49C),
  'moon2': Color(0xFFE0C283),
  'tree': Color(0xFF5A4A4A),
  'house': Color(0xFF6B5470),
  'roof': Color(0xFF4B3A54),
  'gr1': Color(0xFFA9C48C),
  'gr2': Color(0xFFC9D9B2),
};

const Map<String, Color> _dark = {
  'cord': Color(0xFF7D828C),
  'cap': Color(0xFFA6A29A),
  'cuff': Color(0xFFF2EDE5),
  'night': Color(0xFF8D7AA8),
  'far': Color(0xFF36493D),
  'far2': Color(0xFF304237),
  'shade': Color(0xFF000000),
  'snow': Color(0xFFDFE5F3),
  'b1': Color(0xFF3B414D),
  'b2': Color(0xFF454C59),
  'pane': Color(0xFF2B2F37),
  'tower': Color(0xFF6D7482),
  'tower2': Color(0xFFA6A29A),
  'moon': Color(0xFFE9CF92),
  'moon2': Color(0xFFD6B873),
  'tree': Color(0xFF6E5D62),
  'house': Color(0xFF54425C),
  'roof': Color(0xFF7A6387),
  'gr1': Color(0xFF47613F),
  'gr2': Color(0xFF35493A),
};
