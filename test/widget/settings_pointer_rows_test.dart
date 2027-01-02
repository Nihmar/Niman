// The shape of a settings row: a switch beside its text, a value at the end
// of the title's line or under the text. And #712: where a pointer aims, a
// choice is a drop-down under its value and a scale is a slider in its row; a
// phone keeps the dialogs.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/settings_slider_row.dart';
import 'package:niman/src/ui/strings.dart';

void main() {
  Widget app(Widget child, {required bool dense}) => MaterialApp(
    theme: ThemeData(
      visualDensity: dense ? VisualDensity.compact : VisualDensity.standard,
    ),
    home: Scaffold(body: child),
  );

  Widget choiceRow(List<String> picked) => Builder(
    builder: (context) => SettingsValueRow(
      title: 'Keep',
      value: '7 days',
      onTap: () async {
        final days = await showSettingsChoice<int>(
          context,
          dialogKey: const Key('keep-dialog'),
          title: 'Keep',
          current: 7,
          options: const [
            SettingsOption(7, '7 days'),
            SettingsOption(30, '30 days'),
          ],
        );
        picked.add('$days');
      },
    ),
  );

  testWidgets('a value with its word, a warning and a reason hold on a '
      'narrow phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final scale in [1.6, 2.0]) {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(320, 1600),
              textScaler: TextScaler.linear(scale),
            ),
            child: Scaffold(
              body: Column(
                children: [
                  SettingsValueRow(
                    title: 'Download folder',
                    value: 'A folder/with a long/name of its own',
                    badge: 'to create on first use',
                    warning: 'There is a file with this name in the library',
                    onTap: () {},
                  ),
                  SettingsSwitchRow(
                    title: 'Wi-Fi only',
                    disabledNote: 'Turn on “Automatically” first',
                    value: false,
                    onChanged: (_) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull, reason: 'at $scale');
    }
  });

  testWidgets('a pointer picks from a drop-down under the value', (
    tester,
  ) async {
    final picked = <String>[];
    await tester.pumpWidget(app(choiceRow(picked), dense: true));
    final value = find.text('7 days');
    final valueBottom = tester.getBottomLeft(value).dy;
    await tester.tap(value);
    await tester.pumpAndSettle();
    expect(find.byType(SimpleDialog), findsNothing);
    final option = find.byKey(const Key('settings-choice-30'));
    expect(
      tester.getTopLeft(option).dy,
      greaterThanOrEqualTo(valueBottom - 1),
      reason: 'under the value',
    );
    await tester.tap(option);
    await tester.pumpAndSettle();
    expect(picked, ['30']);
  });

  testWidgets('a choice reads as a drop-down where a pointer is; what opens '
      'a dialog or a screen keeps its chevron', (tester) async {
    Widget rows() => Column(
      children: [
        SettingsValueRow(
          title: 'Language',
          value: 'English',
          choice: true,
          onTap: () {},
        ),
        SettingsValueRow(title: 'Folder', value: 'Notes', onTap: () {}),
      ],
    );
    await tester.pumpWidget(app(rows(), dense: true));
    expect(find.byIcon(Icons.arrow_drop_down), findsOne);
    expect(find.byIcon(Icons.chevron_right), findsOne);
    await tester.pumpWidget(app(rows(), dense: false));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.arrow_drop_down), findsNothing);
    expect(find.byIcon(Icons.chevron_right), findsNWidgets(2));
  });

  testWidgets('a long list keeps to a menu and opens on the value picked', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showSettingsChoice<int>(
              context,
              title: 'Pick',
              current: 30,
              options: [for (var i = 0; i < 40; i++) SettingsOption(i, 'v$i')],
            ),
            child: const Text('open'),
          ),
        ),
        dense: true,
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('v30').hitTestable(), findsOne);
    expect(find.text('v0').hitTestable(), findsNothing);
  });

  testWidgets('a phone keeps the dialog', (tester) async {
    await tester.pumpWidget(app(choiceRow([]), dense: false));
    await tester.tap(find.text('7 days'));
    await tester.pumpAndSettle();
    expect(find.byType(SimpleDialog), findsOne);
  });

  testWidgets('a slider row keeps a drag when it is let go', (tester) async {
    final kept = <double>[];
    await tester.pumpWidget(
      app(
        SettingsSliderRow(
          sliderKey: const Key('s'),
          title: 'Size',
          value: 1,
          min: 0.5,
          max: 1.5,
          divisions: 10,
          format: (v) => '${(v * 100).round()} %',
          onChanged: kept.add,
        ),
        dense: true,
      ),
    );
    expect(find.text('100 %'), findsOne);
    final slider = find.byKey(const Key('s'));
    final gesture = await tester.startGesture(tester.getCenter(slider));
    await gesture.moveBy(Offset(tester.getSize(slider).width / 4, 0));
    await tester.pump();
    expect(kept, isEmpty, reason: 'not while dragging');
    expect(find.text('100 %'), findsNothing, reason: 'the value follows');
    await gesture.up();
    await tester.pump();
    expect(kept, hasLength(1));
    expect(kept.single, greaterThan(1));
  });

  group('the shape of a row', () {
    /// Pumps [row] in a window [width] wide, with the text [scale] times as
    /// large.
    Future<void> pump(
      WidgetTester tester,
      Widget row, {
      double width = 360,
      double scale = 1,
    }) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: Scaffold(body: ListView(children: [row])),
            ),
          ),
        ),
      );
    }

    const about = 'A line about what the setting does, in a few words';

    testWidgets('a switch stands beside its text, and near it in a wide '
        'window', (tester) async {
      for (final width in [320.0, 360.0, 1400.0]) {
        await pump(
          tester,
          SettingsSwitchRow(
            title: 'Line numbers',
            description: about,
            value: true,
            onChanged: (_) {},
          ),
          width: width,
        );
        final toggle = tester.getRect(find.byType(Switch));
        final description = tester.getRect(find.text(about));
        expect(toggle.left, greaterThan(description.right), reason: '$width');
        expect(toggle.center.dy, lessThan(description.bottom));
        // The column's own padding, and the cap (#172).
        expect(toggle.right, lessThanOrEqualTo(settingsRowMaxWidth + 16));
      }
    });

    testWidgets('a short value ends the title’s line, before the chevron', (
      tester,
    ) async {
      await pump(
        tester,
        SettingsValueRow(
          title: 'Text size',
          subtitle: about,
          value: '100%',
          onTap: () {},
        ),
      );
      final title = tester.getRect(find.text('Text size'));
      final value = tester.getRect(find.text('100%'));
      final chevron = tester.getRect(find.byIcon(Icons.chevron_right));
      expect(value.center.dy, moreOrLessEquals(title.center.dy, epsilon: 1));
      expect(value.left, greaterThan(title.right));
      expect(chevron.left, greaterThanOrEqualTo(value.right));
      expect(chevron.right, 360 - 16);
      expect(
        tester.getRect(find.text(about)).top,
        greaterThanOrEqualTo(title.bottom),
      );
    });

    testWidgets('a value that does not fit goes under the text, and never '
        'takes the title’s room', (tester) async {
      const title = 'New notes and folders go to';
      const value = 'The folder of the note that is open';
      Future<Rect> titleWith(String? value, {double scale = 1}) async {
        await pump(
          tester,
          SettingsValueRow(
            title: title,
            subtitle: about,
            value: value,
            onTap: () {},
          ),
          width: 320,
          scale: scale,
        );
        expect(tester.takeException(), isNull);
        return tester.getRect(find.text(title));
      }

      for (final (text, scale) in [
        (value, 1.0),
        (value, 1.6),
        (value, 2.0),
        // Short, and too much all the same beside a large title.
        ('Monospace', 1.6),
        ('Monospace', 2.0),
      ]) {
        final alone = await titleWith(null, scale: scale);
        expect(await titleWith(text, scale: scale), alone, reason: '$scale');
        final under = tester.getRect(find.text(text));
        expect(
          under.top,
          greaterThanOrEqualTo(tester.getRect(find.text(about)).bottom),
        );
        expect(under.left, alone.left);
        // The chevron keeps the end of the title's line.
        expect(
          tester.getCenter(find.byIcon(Icons.chevron_right)).dy,
          moreOrLessEquals(alone.center.dy, epsilon: 1),
        );
      }
    });

    testWidgets('right to left, the row is mirrored', (tester) async {
      await pump(
        tester,
        Directionality(
          textDirection: TextDirection.rtl,
          child: SettingsValueRow(
            title: 'Text size',
            value: '100%',
            onTap: () {},
          ),
        ),
      );
      final title = tester.getRect(find.text('Text size'));
      expect(title.right, 360 - 16);
      expect(tester.getRect(find.text('100%')).right, lessThan(title.left));
    });

    testWidgets('a row is one thing to a screen reader: its name, what it '
        'does, its value or its state', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(
        tester,
        SettingsValueRow(
          title: 'Text size',
          subtitle: about,
          value: '100%',
          onTap: () {},
        ),
      );
      expect(
        tester.getSemantics(find.text('Text size')),
        isSemantics(
          label: 'Text size\n$about',
          value: '100%',
          hasTapAction: true,
        ),
      );
      await pump(
        tester,
        SettingsSwitchRow(
          title: 'Line numbers',
          description: about,
          value: true,
          onChanged: (_) {},
        ),
      );
      expect(
        tester.getSemantics(find.text('Line numbers')),
        isSemantics(
          label: 'Line numbers\n$about',
          hasToggledState: true,
          isToggled: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('a tap anywhere on the row acts, on a target a thumb hits', (
      tester,
    ) async {
      var taps = 0;
      for (final row in [
        SettingsValueRow(title: 'Size', value: '1', onTap: () => taps++),
        SettingsSwitchRow(title: 'Size', value: true, onChanged: (_) => taps++),
        SettingsActionRow(title: 'Size', onTap: () => taps++),
      ]) {
        await pump(tester, row, width: 1400);
        final rect = tester.getRect(find.byType(InkWell).first);
        expect(rect.height, greaterThanOrEqualTo(48));
        taps = 0;
        await tester.tapAt(rect.topLeft + const Offset(4, 4));
        await tester.tapAt(rect.bottomRight - const Offset(4, 4));
        expect(taps, 2, reason: '${row.runtimeType}');
      }
    });

    testWidgets('busy or off, a row keeps its height and its places', (
      tester,
    ) async {
      Future<(Size, Offset)> action({bool busy = false}) async {
        await pump(
          tester,
          SettingsActionRow(
            title: 'Check now',
            description: about,
            busy: busy,
            onTap: () {},
          ),
        );
        return (
          tester.getSize(find.byType(SettingsActionRow)),
          tester.getTopLeft(find.text('Check now')),
        );
      }

      expect(await action(busy: true), await action());

      Future<(Size, Rect)> toggle({String? note}) async {
        await pump(
          tester,
          SettingsSwitchRow(
            title: 'Wi-Fi only',
            description: 'What it does',
            disabledNote: note,
            value: false,
            onChanged: (_) {},
          ),
        );
        return (
          tester.getSize(find.byType(SettingsSwitchRow)),
          tester.getRect(find.byType(Switch)),
        );
      }

      expect(await toggle(note: 'Why it is off'), await toggle());
    });
  });

  group('a section’s heading', () {
    testWidgets('says where its rows are kept, on its own line where it does '
        'not fit', (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<(Rect, Rect)> headed(double width, double scale) async {
        tester.view.physicalSize = Size(width, 900);
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: Scaffold(
                  body: ListView(
                    children: const [
                      SettingsSection(
                        'Editor look',
                        scope: SettingsScope.device,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.byIcon(Icons.devices_outlined), findsOne);
        return (
          tester.getRect(find.text('Editor look')),
          tester.getRect(
            find.textContaining(
              AppStrings.settingsScopeDevice,
              findRichText: true,
            ),
          ),
        );
      }

      final (title, caption) = await headed(960, 1);
      expect(caption.left, greaterThan(title.right));
      final (large, under) = await headed(320, 2);
      expect(under.top, greaterThanOrEqualTo(large.bottom));
    });
  });
}
