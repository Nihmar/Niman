// The chapter editor's bar (#1535): Read | Edit, the toolbar, what it says of
// the changes, Cancel and Save, in every width the editor has — a phone's, a
// narrow window's, a wide one's — in every language and a larger text, with
// nothing overflowing and nothing pushed out of sight.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/editor/toolbar.dart';
import 'package:niman/src/ui/epub_edit/epub_edit_actions.dart';
import 'package:niman/src/ui/epub_edit/epub_edit_bar.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

const List<double> _widths = [360, 480, 600, 860, 1280];

void main() {
  late AppLanguage language;

  // The test font is a box a letter wide, which sets every word twice as wide
  // as a real one: the bar is measured in the font the app has.
  setUpAll(() async {
    final font = File(
      p.join(
        Platform.environment['FLUTTER_ROOT']!,
        'bin',
        'cache',
        'artifacts',
        'material_fonts',
        'Roboto-Regular.ttf',
      ),
    );
    final loader = FontLoader('Roboto')
      ..addFont(font.readAsBytes().then((b) => ByteData.view(b.buffer)));
    await loader.load();
  });
  setUp(() => language = AppLanguages.choice);
  tearDown(() => AppLanguages.choice = language);

  /// The bar as the editor builds it, [width] wide, with [scale] text.
  Future<void> pumpBar(
    WidgetTester tester, {
    required double width,
    double scale = 1,
    int changed = 3,
    VoidCallback? onCancel,
  }) async {
    tester.view
      ..physicalSize = Size(width, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final compact = width < 600;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamily: 'Roboto'),
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 800),
            textScaler: TextScaler.linear(scale),
          ),
          child: Scaffold(
            body: Builder(
              builder: (context) {
                EpubChangeButtons changes() =>
                    (onPrevious: () {}, onNext: () {}, enabled: changed > 0);
                return EpubEditBar(
                  compact: compact,
                  changed: changed,
                  onRead: () {},
                  onCancel: onCancel ?? () {},
                  onSave: changed > 0 ? () {} : null,
                  changes: changes(),
                  toolbar: compact
                      ? null
                      : ({required roomy}) => EditorToolbar(
                          dense: true,
                          buttons: epubEditButtons(
                            actions: EpubEditActions(
                              surface: () => null,
                              refocus: () {},
                              context: () => context,
                            ),
                            history: null,
                            active: const {},
                            onFind: () {},
                            onMore: (_) {},
                            changes: roomy ? null : changes(),
                          ),
                        ),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  /// Every key a bar of [width] shows, whole inside the bar.
  void expectInPlace(WidgetTester tester, double width, List<String> keys) {
    for (final key in keys) {
      final finder = find.byKey(Key(key));
      expect(finder, findsOneWidget, reason: key);
      final box = tester.getRect(finder);
      expect(box.left, greaterThanOrEqualTo(0), reason: '$key at $width');
      expect(box.right, lessThanOrEqualTo(width), reason: '$key at $width');
    }
  }

  for (final width in _widths) {
    testWidgets('$width px: Read | Edit, Cancel and Save are all in place', (
      tester,
    ) async {
      await pumpBar(tester, width: width);
      expect(tester.takeException(), isNull);
      expectInPlace(tester, width, [
        'epub-edit-mode',
        'epub-edit-save',
        if (width < 600) 'epub-edit-close' else 'epub-edit-cancel',
      ]);
    });

    testWidgets('$width px: the changes can be walked, greyed with none', (
      tester,
    ) async {
      await pumpBar(tester, width: width);
      // The roomy bar has them in the bar, a narrower one in its toolbar —
      // which puts what does not fit behind its overflow button — and a
      // phone's toolbar is below the text, not in the bar.
      if (width >= EpubEditBar.roomyWidth) {
        expectInPlace(tester, width, [
          'epub-edit-previous-change',
          'epub-edit-next-change',
          'epub-edit-status',
        ]);
      }
      await pumpBar(tester, width: width, changed: 0);
      expect(tester.takeException(), isNull);
      if (width >= EpubEditBar.roomyWidth) {
        final next = tester.widget<IconButton>(
          find.byKey(const Key('epub-edit-next-change')),
        );
        expect(next.onPressed, isNull);
      }
    });
  }

  testWidgets('what each button does to the changes is in its tooltip', (
    tester,
  ) async {
    await pumpBar(tester, width: 1280);
    String tip(String key) => tester
        .widget<Tooltip>(
          find
              .ancestor(
                of: find.byKey(Key(key)),
                matching: find.byType(Tooltip),
              )
              .first,
        )
        .message!;
    expect(tip('epub-edit-save'), contains(AppStrings.epubEditSaveTooltip));
    expect(tip('epub-edit-save'), contains(AppStrings.epubEditChanged(3)));
    expect(tip('epub-edit-cancel'), AppStrings.epubEditCancelTooltip);
    final read = tester.widget<SegmentedButton<bool>>(
      find.byKey(const Key('epub-edit-mode')),
    );
    expect(read.segments.first.tooltip, AppStrings.epubEditReadTooltip);
    await pumpBar(tester, width: 1280, changed: 0);
    expect(tip('epub-edit-save'), AppStrings.epubEditChanged(0));
  });

  testWidgets('Cancel is pressed in the bar, the close button on a phone', (
    tester,
  ) async {
    var cancelled = 0;
    await pumpBar(tester, width: 1280, onCancel: () => cancelled++);
    await tester.tap(find.byKey(const Key('epub-edit-cancel')));
    await pumpBar(tester, width: 360, onCancel: () => cancelled++);
    await tester.tap(find.byKey(const Key('epub-edit-close')));
    expect(cancelled, 2);
  });

  // The longest words are not always in one language: every one is tried,
  // at the text's own size and a third larger.
  for (final lang in AppLanguage.values) {
    if (lang == AppLanguage.system) continue;
    testWidgets('${lang.name}: nothing overflows, text at 1 and 1.3', (
      tester,
    ) async {
      AppLanguages.choice = lang;
      for (final width in _widths) {
        for (final (changed, scale) in [(0, 1.0), (12, 1.0), (12, 1.3)]) {
          await pumpBar(tester, width: width, scale: scale, changed: changed);
          expect(
            tester.takeException(),
            isNull,
            reason: '${lang.name} at $width px, $changed changed, ×$scale',
          );
          expectInPlace(tester, width, [
            'epub-edit-mode',
            'epub-edit-save',
            if (width < 600) 'epub-edit-close' else 'epub-edit-cancel',
          ]);
        }
      }
    });
  }
}
