// A chosen chip is plain to see on every surface a chip can stand on (the
// Convert dialog's chosen format was the colour of the dialog). Material fills
// a selected chip with `secondaryContainer`, which the scheme maps to the
// fill of a dialog; the theme gives a chosen chip or segment the accent
// instead, as a tint over whatever is under it and an outline.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/app_theme.dart';
import 'package:niman/src/core/theme.dart';
import 'package:niman/src/core/theme_tokens.dart';
import 'package:niman/src/ui/theme/palettes.dart';

import '../fakes/sample_themes.dart';

/// The WCAG contrast ratio between two opaque colors.
double _contrast(Color a, Color b) {
  final one = a.computeLuminance();
  final two = b.computeLuminance();
  final lighter = one > two ? one : two;
  final darker = one > two ? two : one;
  return (lighter + 0.05) / (darker + 0.05);
}

/// The surfaces a chip stands on: a sheet, the page, a card and a dialog or
/// a menu.
Map<String, Color> _surfaces(PaletteTokens tokens) => {
  'backdrop': tokens.backdrop,
  'background': tokens.background,
  'surface': tokens.surface,
  'surfaceHigh': tokens.surfaceHigh,
};

final Map<String, AppTheme> _themes = {
  for (final palette in AppPalette.values) palette.id: BuiltinAppTheme(palette),
  'custom': CustomAppTheme(sampleCustomTheme()),
};

/// What a chip is drawn with: its fill and outline, and its label's colour.
typedef _Drawn = ({Color? fill, BorderSide side, Color label, Size size});

_Drawn _drawnOf(WidgetTester tester, Key key) {
  // A chip is filled and outlined by the ink its material carries.
  final ink = tester.widget<Ink>(
    find.descendant(of: find.byKey(key), matching: find.byType(Ink)).first,
  );
  final decoration = ink.decoration! as ShapeDecoration;
  final label = tester.widget<RichText>(
    find.descendant(of: find.byKey(key), matching: find.byType(RichText)).last,
  );
  return (
    fill: decoration.color,
    side: (decoration.shape as OutlinedBorder).side,
    label: label.text.style!.color!,
    size: tester.getSize(find.byKey(key)),
  );
}

void main() {
  for (final MapEntry(key: name, value: theme) in _themes.entries) {
    for (final brightness in Brightness.values) {
      testWidgets('a chosen chip shows on every surface: $name, '
          '${brightness.name}', (tester) async {
        final tokens = themeColors(theme, brightness).tokens;
        final surfaces = _surfaces(tokens);
        final step = _contrast(tokens.surfaceHigh, tokens.background);
        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(theme, brightness),
            home: Scaffold(
              body: Column(
                children: [
                  for (final MapEntry(key: tone, value: color)
                      in surfaces.entries)
                    ColoredBox(
                      color: color,
                      child: Row(
                        children: [
                          ChoiceChip(
                            key: Key('on-$tone'),
                            label: const Text('Markdown'),
                            showCheckmark: false,
                            selected: true,
                            onSelected: (_) {},
                          ),
                          ChoiceChip(
                            key: Key('off-$tone'),
                            label: const Text('Markdown'),
                            showCheckmark: false,
                            selected: false,
                            onSelected: (_) {},
                          ),
                          FilterChip(
                            key: Key('filter-$tone'),
                            label: const Text('Markdown'),
                            showCheckmark: false,
                            selected: true,
                            onSelected: (_) {},
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
        for (final MapEntry(key: tone, value: ground) in surfaces.entries) {
          final reason = '$name ${brightness.name} on $tone';
          final on = _drawnOf(tester, Key('on-$tone'));
          final off = _drawnOf(tester, Key('off-$tone'));
          // The fill is the accent over the surface, as far from it as a
          // raised surface was from the page, which is what a chosen chip
          // was on the page.
          final fill = Color.alphaBlend(on.fill!, ground);
          expect(
            _contrast(fill, ground),
            greaterThanOrEqualTo(step),
            reason: '$reason: the fill is told from the surface',
          );
          expect(off.fill?.a ?? 0, 0, reason: '$reason: unchosen is bare');
          // The outline is the accent: 3:1 against the surface wherever the
          // accent reaches it there, and at least 2:1 where it does not.
          expect(on.side.color, tokens.accent, reason: reason);
          final outline = _contrast(on.side.color, ground);
          expect(
            outline,
            greaterThanOrEqualTo(_contrast(tokens.accent, ground) >= 3 ? 3 : 2),
            reason: '$reason: the outline is told from the surface',
          );
          expect(on.side.color, isNot(off.side.color), reason: reason);
          // Choosing a chip moves nothing.
          expect(on.side.width, off.side.width, reason: reason);
          expect(on.size, off.size, reason: reason);
          // The label reads on the tinted fill: 4.5:1 where the palette's
          // own text has the room for it, and at least four fifths of what
          // that text has on the bare surface where it has not.
          final plain = _contrast(tokens.text, ground);
          final label = _contrast(on.label, fill);
          expect(
            label,
            greaterThanOrEqualTo(plain * 0.8 < 4.5 ? plain * 0.8 : 4.5),
            reason: '$reason: label $label, plain text $plain',
          );
          // A filter chip is themed as a choice chip is.
          final filter = _drawnOf(tester, Key('filter-$tone'));
          expect(filter.fill, on.fill, reason: reason);
          expect(filter.side.color, on.side.color, reason: reason);
        }
      });

      test('a chosen segment is tinted in the accent: $name, '
          '${brightness.name}', () {
        final tokens = themeColors(theme, brightness).tokens;
        final step = _contrast(tokens.surfaceHigh, tokens.background);
        final style = buildAppTheme(
          theme,
          brightness,
        ).segmentedButtonTheme.style!;
        final chosen = style.backgroundColor!.resolve({WidgetState.selected});
        final label = style.foregroundColor!.resolve({WidgetState.selected})!;
        expect(chosen, isNotNull);
        for (final MapEntry(key: tone, value: ground) in _surfaces(
          tokens,
        ).entries) {
          final reason = '$name ${brightness.name} on $tone';
          final fill = Color.alphaBlend(chosen!, ground);
          expect(
            _contrast(fill, ground),
            greaterThanOrEqualTo(step),
            reason: reason,
          );
          final plain = _contrast(tokens.text, ground);
          expect(
            _contrast(label, fill),
            greaterThanOrEqualTo(plain * 0.8 < 4.5 ? plain * 0.8 : 4.5),
            reason: '$reason: the label reads on the fill',
          );
        }
        expect(style.backgroundColor!.resolve({}), isNull);
        expect(style.foregroundColor!.resolve({}), tokens.text);
      });

      test("an unchosen chip keeps Material's outline: $name, "
          '${brightness.name}', () {
        final data = buildAppTheme(theme, brightness);
        final side = data.chipTheme.side! as WidgetStateBorderSide;
        expect(side.resolve({})!.color, data.colorScheme.outlineVariant);
        expect(
          side.resolve({WidgetState.disabled})!.color,
          data.colorScheme.onSurface.withValues(alpha: 0.12),
        );
      });
    }
  }

  // The app boots in one theme and animates to the platform's: every frame
  // between them lerps the chip theme, which resolves its side with no state.
  testWidgets('a chip is drawn while the theme changes', (tester) async {
    Widget app(Brightness brightness) => MaterialApp(
      theme: buildAppTheme(_themes.values.first, brightness),
      home: Scaffold(
        body: Center(
          child: ChoiceChip(
            label: const Text('Markdown'),
            selected: false,
            onSelected: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpWidget(app(Brightness.light));
    await tester.pumpWidget(app(Brightness.dark));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  test('every theme lerps into every other', () {
    final all = [
      for (final theme in _themes.values)
        for (final brightness in Brightness.values)
          buildAppTheme(theme, brightness),
    ];
    for (final from in all) {
      for (final to in all) {
        expect(() => ThemeData.lerp(from, to, 0.5), returnsNormally);
      }
    }
  });
}
