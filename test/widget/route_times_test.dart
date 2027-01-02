import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/frame_log.dart';
import 'package:niman/src/core/route_times.dart';

final class _WordsScreen extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const Text('the words of a note');
}

final class WordsScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const _WordsScreen();
}

void main() {
  /// Opens a route from a page with [open], and says what it is called.
  Future<String> named(
    WidgetTester tester,
    void Function(BuildContext context) open,
  ) async {
    late BuildContext page;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            page = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    open(page);
    await tester.pumpAndSettle();
    final words = find.textContaining('the words').last;
    return describeRoute(ModalRoute.of(tester.element(words))!);
  }

  testWidgets('a route is named by its kind and its key or class', (
    tester,
  ) async {
    expect(
      await named(
        tester,
        (context) => showModalBottomSheet<void>(
          context: context,
          builder: (_) =>
              const Text('the words of a note', key: Key('words-sheet')),
        ),
      ),
      'sheet words-sheet',
    );
    expect(
      await named(
        tester,
        (context) => showDialog<void>(
          context: context,
          builder: (_) => const AlertDialog(
            key: Key('words-dialog'),
            content: Text('the words of a note'),
          ),
        ),
      ),
      'dialog words-dialog',
    );
    expect(
      await named(
        tester,
        (context) => showMenu<void>(
          context: context,
          position: RelativeRect.fill,
          items: const [
            PopupMenuItem(
              key: Key('words-item'),
              child: Text('the words of a note'),
            ),
          ],
        ),
      ),
      'menu words-item',
    );
    expect(
      await named(
        tester,
        (context) => Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => const WordsScreen())),
      ),
      'page WordsScreen',
    );
  });

  testWidgets('with no name in the code, none is taken from the screen', (
    tester,
  ) async {
    expect(
      await named(
        tester,
        (context) => showDialog<void>(
          context: context,
          builder: (_) =>
              const AlertDialog(content: Text('the words of a note')),
        ),
      ),
      'dialog (unnamed)',
    );
  });

  test('an action has its own frames, and no others', () {
    final action = DateTime(2027, 1, 2, 10);

    /// A frame that starts [at] ms after the action.
    FrameTiming frame(int at, {required int build, required int raster}) {
      // The engine's clock is not the wall's.
      final start = 5000000 + at * 1000;
      final finish = start + (build + raster) * 1000;
      return FrameTiming(
        vsyncStart: start,
        buildStart: start,
        buildFinish: start + build * 1000,
        rasterStart: start + build * 1000,
        rasterFinish: finish,
        rasterFinishWallTime: action.microsecondsSinceEpoch + finish - 5000000,
      );
    }

    expect(describeFrames(action, []), 'no frame drawn');
    expect(
      describeFrames(action, [
        // Built before the action, on screen after it.
        frame(-8, build: 5, raster: 9),
        frame(4, build: 12, raster: 7),
        frame(30, build: 2, raster: 3),
        // The next thing the user did.
        frame(900, build: 80, raster: 80),
      ]),
      'on screen in 23.0 ms (build 12.0 ms, raster 7.0 ms); 2 frame(s), '
      '1 over 16 ms, worst build 12.0 ms, worst raster 7.0 ms',
    );
  });
}
