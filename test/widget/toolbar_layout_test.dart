// T-TB-04/05: the editor renders the toolbar the user arranged, and the
// settings screen is where they arrange it.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/editor/toolbar.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/editor/toolbar_layout.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/ui/diagram_builder/row_drag_handle.dart';
import 'package:niman/src/ui/note_editor_options.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/toolbar_settings.dart';

import '../fakes/app_font.dart';
import '../fakes/fake_library_session.dart';

const String _doc = 'hello world';

Widget _app(Widget child) => MaterialApp(home: Scaffold(body: child));

/// Pumps a NoteView whose toolbar is [layout]. The autofocus lands after
/// the first frame and the phone's toolbar slides in with the keyboard
/// it represents: settle both before any assertion.
Future<void> _pumpEditor(
  WidgetTester tester,
  ToolbarLayout layout, {
  bool toolbarTop = false,
  bool showPreview = false,
  bool library = true,
}) async {
  await tester.pumpWidget(
    _app(
      NoteView(
        path: '/notes/a.md',
        options: NoteEditorOptions(
          showLineNumbers: true,
          // The phone's toolbar rides the keyboard: the editor opens
          // focused, so the bar is on screen for the assertions.
          autofocusEditor: true,
          toolbarLayout: layout,
        ),
        toolbarTop: toolbarTop,
        showPreview: showPreview,
        services: NoteServices(
          libraryRoot: library ? '/notes' : null,
          readNote: (_) async => _doc,
          writeNote: (path, content) async {},
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Undo and redo: fixed at the bar's start, whatever the layout (#1336).
const _history = [Key('toolbar-undo'), Key('toolbar-redo')];

/// The toolbar's buttons, in render order.
List<Key?> _renderedKeys(WidgetTester tester) {
  final toolbar = tester.widget<EditorToolbar>(find.byType(EditorToolbar));
  return [for (final button in toolbar.buttons) button.key];
}

void main() {
  testWidgets('the editor renders every button that starts shown', (
    tester,
  ) async {
    await _pumpEditor(tester, ToolbarLayout.defaults);
    // Undo and redo lead the bar, fixed (#1336); the layout's items follow,
    // without the ones added for the format panel, which start hidden.
    expect(_renderedKeys(tester), [
      ..._history,
      for (final item in ToolbarItem.values)
        if (item.shownByDefault) item.widgetKey,
    ]);
    expect(find.byKey(ToolbarItem.heading1.widgetKey), findsNothing);
  });

  testWidgets('without a library to copy into there is no image button', (
    tester,
  ) async {
    await _pumpEditor(tester, ToolbarLayout.defaults, library: false);
    expect(find.byKey(ToolbarItem.bold.widgetKey), findsOne);
    expect(find.byKey(ToolbarItem.image.widgetKey), findsNothing);
  });

  testWidgets('default: the toolbar sits below the editor (phone)', (
    tester,
  ) async {
    await _pumpEditor(tester, ToolbarLayout.defaults);
    final bar = tester.getCenter(find.byKey(ToolbarItem.bold.widgetKey)).dy;
    final editor = tester.getCenter(find.byType(MarkdownSourceView)).dy;
    expect(bar, greaterThan(editor));
  });

  testWidgets('toolbarTop: the toolbar sits above the editor (desktop)', (
    tester,
  ) async {
    await _pumpEditor(tester, ToolbarLayout.defaults, toolbarTop: true);
    expect(find.byType(EditorToolbar), findsOneWidget);
    expect(
      tester.getRect(find.byType(EditorToolbar)).height,
      editorToolbarHeight,
    );
    final bar = tester.getCenter(find.byKey(ToolbarItem.bold.widgetKey)).dy;
    final editor = tester.getCenter(find.byType(MarkdownSourceView)).dy;
    expect(bar, lessThan(editor));
    // A divider sets the bar off the text.
    expect(find.byType(Divider), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('fullscreen preview hides the toolbar, top or bottom', (
    tester,
  ) async {
    await _pumpEditor(tester, ToolbarLayout.defaults, showPreview: true);
    expect(find.byType(EditorToolbar), findsNothing);
    await _pumpEditor(
      tester,
      ToolbarLayout.defaults,
      toolbarTop: true,
      showPreview: true,
    );
    expect(find.byType(EditorToolbar), findsNothing);
  });

  testWidgets('a stored order is the render order', (tester) async {
    await _pumpEditor(tester, ToolbarLayout.parse('link,heading,bold'));
    expect(_renderedKeys(tester).take(5), [
      ..._history,
      ToolbarItem.link.widgetKey,
      ToolbarItem.heading.widgetKey,
      ToolbarItem.bold.widgetKey,
    ]);
  });

  testWidgets('a hidden button is not rendered', (tester) async {
    await _pumpEditor(
      tester,
      ToolbarLayout.defaults.withVisible(ToolbarItem.bold, visible: false),
    );
    expect(find.byKey(ToolbarItem.bold.widgetKey), findsNothing);
    expect(find.byKey(ToolbarItem.italic.widgetKey), findsOneWidget);
  });

  testWidgets('hiding every button hides the toolbar itself', (tester) async {
    var layout = ToolbarLayout.defaults;
    for (final item in ToolbarItem.values) {
      layout = layout.withVisible(item, visible: false);
    }
    await _pumpEditor(tester, layout);
    expect(find.byType(EditorToolbar), findsNothing);
  });

  group('the settings screen', () {
    late FakeLibrarySession controller;

    setUp(() async {
      controller = FakeLibrarySession();
      await controller.open('/fake/library', create: true);
    });

    tearDown(() async {
      await controller.close();
      await controller.dispose();
    });

    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        _app(ToolbarSettingsScreen(controller: controller)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('lists every button, in order, with its name', (tester) async {
      // Tall enough for every row: the list is lazy, so a short surface
      // would simply not build the last ones.
      tester.view.physicalSize = const Size(800, 3600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pump(tester);
      for (final item in ToolbarItem.values) {
        expect(find.text(item.label), findsOneWidget, reason: item.id);
      }
    });

    testWidgets('the eye hides a button and persists it', (tester) async {
      await pump(tester);
      await tester.tap(find.byKey(const Key('toolbar-visibility-bold')));
      await tester.pumpAndSettle();

      final stored = ToolbarLayout.parse(await controller.editorToolbar);
      expect(stored.isVisible(ToolbarItem.bold), isFalse);
      expect(stored.isVisible(ToolbarItem.italic), isTrue);

      // Tapping it again brings the button back.
      await tester.tap(find.byKey(const Key('toolbar-visibility-bold')));
      await tester.pumpAndSettle();
      expect(
        ToolbarLayout.parse(await controller.editorToolbar)
            .isVisible(ToolbarItem.bold),
        isTrue,
      );
    });

    testWidgets('dragging a row reorders and persists it', (tester) async {
      await pump(tester);
      final handle = find
          .descendant(
            of: find.byType(RowDragHandle),
            matching: find.byIcon(Icons.drag_indicator),
          )
          .first;
      final rowHeight = tester
          .getSize(
            find.ancestor(of: handle, matching: find.byType(ListTile)).first,
          )
          .height;

      final gesture = await tester.startGesture(tester.getCenter(handle));
      await tester.pump(const Duration(milliseconds: 200));
      await gesture.moveBy(Offset(0, rowHeight * 1.6));
      await tester.pump(const Duration(milliseconds: 200));
      await gesture.up();
      await tester.pumpAndSettle();

      final stored = ToolbarLayout.parse(await controller.editorToolbar);
      expect(stored.order.first, isNot(ToolbarItem.bold));
      expect(stored.order.indexOf(ToolbarItem.bold), greaterThan(0));
      expect(stored.order.length, ToolbarItem.values.length);
    });

    testWidgets('restore defaults puts the shipped toolbar back', (
      tester,
    ) async {
      await controller.setEditorToolbar('-bold,link');
      await pump(tester);
      await tester.tap(find.text(AppStrings.toolbarResetOrder));
      await tester.pumpAndSettle();

      expect(await controller.editorToolbar, ToolbarLayout.defaults.encode());
    });

    /// The screen as [platform] draws it, [width] wide.
    Future<void> pumpOn(
      WidgetTester tester,
      TargetPlatform platform, {
      double width = 1000,
      double textScale = 1,
    }) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          theme: ThemeData(platform: platform),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: ToolbarSettingsScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();
    }

    // The list adds a handle of its own on a desktop, drawn over the row's.
    testWidgets('a row has one handle, on every platform', (tester) async {
      for (final platform in TargetPlatform.values) {
        await pumpOn(tester, platform);
        expect(find.byIcon(Icons.drag_handle), findsNothing);
        final row = find.byKey(ValueKey(ToolbarItem.bold.id));
        expect(
          find.descendant(of: row, matching: find.byIcon(Icons.drag_indicator)),
          findsOne,
          reason: platform.name,
        );
        final handle = tester.getSize(
          find.descendant(of: row, matching: find.byType(RowDragHandle)),
        );
        expect(handle.width, greaterThanOrEqualTo(48));
        expect(handle.height, greaterThanOrEqualTo(48));
      }
    });

    testWidgets('on a phone a long press anywhere on the row drags it', (
      tester,
    ) async {
      await pumpOn(tester, TargetPlatform.android, width: 360);
      final row = find.byKey(ValueKey(ToolbarItem.bold.id));
      final gesture = await tester.startGesture(
        tester.getCenter(find.text(ToolbarItem.bold.label)),
      );
      await tester.pump(kLongPressTimeout + kPressTimeout);
      // As a finger goes, not in one jump: the list looks at each step.
      final step = Offset(0, tester.getSize(row).height / 4);
      for (var moved = 0; moved < 6; moved++) {
        await gesture.moveBy(step);
        await tester.pump(const Duration(milliseconds: 50));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      final stored = ToolbarLayout.parse(await controller.editorToolbar);
      expect(stored.order.first, isNot(ToolbarItem.bold));
    });

    testWidgets('the words over the rows start where the rows do', (
      tester,
    ) async {
      await pumpOn(tester, TargetPlatform.windows, width: 1600);
      final hint = tester.getRect(find.text(AppStrings.toolbarSettingsHint));
      final icon = tester.getRect(find.byIcon(ToolbarItem.bold.icon));
      expect(hint.left, icon.left);
    });

    group('in the font of the app', () {
      setUpAll(loadAppFont);
      tearDown(() => AppLanguages.choice = AppLanguage.system);

      testWidgets('the title is whole at 360 wide, in every language, and '
          'nothing overflows with larger text', (tester) async {
        for (final language in AppLanguages.supported) {
          AppLanguages.choice = language;
          await pumpOn(tester, TargetPlatform.android, width: 360);
          final title = find.descendant(
            of: find.byType(AppBar),
            matching: find.text(AppStrings.toolbarSettingsTitle),
          );
          final text = tester.renderObject<RenderParagraph>(
            find.descendant(
              of: title,
              matching: find.byType(RichText),
              matchRoot: true,
            ),
          );
          expect(text.didExceedMaxLines, isFalse, reason: language.id);
          expect(
            text.size.width + 0.5,
            greaterThanOrEqualTo(text.getMaxIntrinsicWidth(double.infinity)),
            reason: language.id,
          );
          expect(
            tester.getRect(title).right,
            lessThanOrEqualTo(360),
            reason: language.id,
          );
          await pumpOn(
            tester,
            TargetPlatform.android,
            width: 320,
            textScale: 2,
          );
          expect(tester.takeException(), isNull, reason: language.id);
          for (final name in tester.widgetList<Text>(
            find.descendant(
              of: find.byType(ListTile),
              matching: find.byWidgetPredicate(
                (w) =>
                    w is Text &&
                    ToolbarItem.values.any((i) => i.label == w.data),
              ),
            ),
          )) {
            final shownName = find.byWidget(name);
            final eye = find.descendant(
              of: find
                  .ancestor(of: shownName, matching: find.byType(ListTile))
                  .first,
              matching: find.byType(IconButton),
            );
            final words = tester.renderObject<RenderParagraph>(
              find.descendant(
                of: shownName,
                matching: find.byType(RichText),
                matchRoot: true,
              ),
            );
            // A word may still be wider than the whole row, not than what
            // the controls leave of it.
            if (tester.getRect(eye).top < tester.getRect(shownName).bottom) {
              expect(
                words.getMinIntrinsicWidth(double.infinity),
                lessThanOrEqualTo(words.constraints.maxWidth),
                reason: '${language.id}: ${name.data}',
              );
            }
          }
        }
      });
    });
  });

  testWidgets('a pointer toolbar overflows into a menu (#712)', (tester) async {
    final pressed = <int>[];
    await tester.pumpWidget(
      _app(
        SizedBox(
          width: 120,
          height: editorToolbarHeight,
          child: EditorToolbar(
            dense: true,
            buttons: [
              for (var i = 0; i < 6; i++)
                EditorToolbarButton(
                  key: Key('overflow-$i'),
                  icon: Icons.abc,
                  tooltip: 'Button $i',
                  onPressed: () => pressed.add(i),
                ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Two 30 px buttons fit beside the overflow button; the rest are
    // behind it rather than off the edge.
    expect(find.byKey(const Key('overflow-0')), findsOne);
    expect(find.byKey(const Key('overflow-5')), findsNothing);
    await tester.tap(find.byKey(const Key('editor-toolbar-overflow')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('overflow-5')), findsOne);
    await tester.tap(find.byKey(const Key('overflow-5')));
    await tester.pumpAndSettle();
    expect(pressed, [5]);
  });

  // #788: a format on at the caret reads as on in the overflow menu too.
  testWidgets('an active button behind the overflow shows as on', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        SizedBox(
          width: 120,
          height: editorToolbarHeight,
          child: EditorToolbar(
            dense: true,
            buttons: [
              for (var i = 0; i < 6; i++)
                EditorToolbarButton(
                  key: Key('overflow-$i'),
                  icon: Icons.abc,
                  tooltip: 'Button $i',
                  onPressed: () {},
                  active: i == 5,
                ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('editor-toolbar-overflow')));
    await tester.pumpAndSettle();

    Finder check(int i) => find.descendant(
      of: find.byKey(Key('overflow-$i')),
      matching: find.byIcon(Icons.check),
    );
    expect(check(5), findsOne, reason: 'the active one is checked');
    expect(check(4), findsNothing, reason: 'the others are not');
  });
}
