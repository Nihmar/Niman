// A scroll frame deep in a long comic read as a stream (#1420): a webtoon
// can be thousands of slices, and every frame of a scroll lays the list
// out again. Flutter's list of pages of varied heights
// (`ListView.builder` with an `itemExtentBuilder`) sums the heights of every
// page above the view for each page it places, so a frame costs more the
// further down the comic the reader is. The stream's own list
// (`comic_stream_sliver.dart`) places the pages from the column's offsets,
// and a frame costs the same wherever the view is.
//
// Both are timed, near the top of 20,000 pages and near their end; Flutter's
// is printed as the reference. A shared runner's pause or noisy neighbour
// moves a window of frames by far more than the difference between the two
// lists, so a single mean of one window at each place cannot be gated
// (#1438). Each place is timed in [_windows] windows, taken in turn with the
// other place's, and the best (the least disturbed) of each is the figure.
// Every run holds the stream's best frame near the end to [_backstop] times
// its best near the top: Flutter's list reads about 2.5 there, and the
// stream's about 1, so only a list that sums the pages above the view gets
// near it, and to reach it for the stream a runner would have to disturb
// every window at the end and none at the top. A run with `NIMAN_PERF=1`
// holds it to the tight [_ratio] and to [_budget] as well.
// ignore_for_file: avoid_print
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/comic_stream_geometry.dart';
import 'package:niman/src/ui/comic_stream_list.dart';

/// How many pages the comic has: as many as a comic may (`comicMaxPages`).
const int _pages = 20000;

/// How many scroll frames each window is timed over.
const int _frames = 40;

/// How many windows each place is timed in.
const int _windows = 5;

/// How much more the best frame near the end may cost than the best near the
/// top, on every run.
const double _backstop = 2;

/// How much more it may cost where the design's bar is asked for.
const double _ratio = 1.5;

/// What a frame near the end may cost, in microseconds, on this host.
const int _budget = 2000;

/// The pages, a short one and a tall one in turn, 400 wide.
final ComicStreamGeometry _column = ComicStreamGeometry.of(_pages, [
  for (var i = 0; i < _pages; i++)
    if (i.isEven) (width: 40, height: 50) else (width: 40, height: 300),
], 400);

Widget _page(BuildContext context, int page) =>
    const ColoredBox(color: Color(0xFF808080), child: SizedBox.expand());

/// The stream's list, or Flutter's when [flutters].
Widget _list(ScrollController scroll, {required bool flutters}) => flutters
    ? ListView.builder(
        controller: scroll,
        itemCount: _column.pageCount,
        itemExtentBuilder: (page, _) => _column.extentOf(page),
        addAutomaticKeepAlives: false,
        itemBuilder: _page,
      )
    : ComicStreamList(controller: scroll, stream: _column, itemBuilder: _page);

void main() {
  /// The mean cost of a scroll frame, over [_frames], with the view at the
  /// page [page].
  Future<double> frameAt(
    WidgetTester tester,
    int page, {
    required bool flutters,
  }) async {
    final scroll = ScrollController(initialScrollOffset: _column.startOf(page));
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: _list(scroll, flutters: flutters),
      ),
    );
    // A first frame of scroll is not timed: it builds what was off screen.
    scroll.jumpTo(scroll.offset + 10);
    await tester.pump();
    final clock = Stopwatch()..start();
    for (var i = 0; i < _frames; i++) {
      scroll.jumpTo(scroll.offset + 10);
      await tester.pump();
    }
    clock.stop();
    expect(_column.placeAt(scroll.offset).page, page);
    await tester.pumpWidget(const SizedBox());
    return clock.elapsedMicroseconds / _frames;
  }

  testWidgets('a frame deep in the stream costs what one near its top '
      'does', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const deep = _pages - 20;
    Future<({double top, double deep})> time({required bool flutters}) async {
      // One window of each first, to warm the code up and not to count.
      await frameAt(tester, 4, flutters: flutters);
      await frameAt(tester, deep, flutters: flutters);
      var top = double.infinity;
      var bottom = double.infinity;
      for (var i = 0; i < _windows; i++) {
        top = min(top, await frameAt(tester, 4, flutters: flutters));
        bottom = min(bottom, await frameAt(tester, deep, flutters: flutters));
      }
      return (top: top, deep: bottom);
    }

    final flutter = await time(flutters: true);
    final stream = await time(flutters: false);
    String line(String name, ({double top, double deep}) frame) =>
        '$name: best scroll frame at page 4 ${frame.top.round()} us, '
        'at page $deep ${frame.deep.round()} us '
        '(${(frame.deep / frame.top).toStringAsFixed(1)}x)';
    print(line("Flutter's list", flutter));
    final perf = Platform.environment['NIMAN_PERF'] == '1';
    print(
      '${line('the stream', stream)}; held to ${_backstop}x'
      '${perf ? ', and to ${_ratio}x and $_budget us (NIMAN_PERF)' : ''}',
    );
    expect(stream.deep, lessThan(stream.top * _backstop));
    if (perf) {
      expect(stream.deep, lessThan(stream.top * _ratio));
      expect(stream.deep, lessThan(_budget));
    }
  });
}
