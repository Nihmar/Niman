import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/exit_log.dart';
import 'package:niman/src/core/start_log.dart';

void main() {
  final main = DateTime.fromMillisecondsSinceEpoch(1000000);

  // Built [at] ms after main; the engine's own clock reads something else.
  FrameTiming frame(int at, {required int build, required int raster}) {
    const clock = 77000;
    return FrameTiming(
      vsyncStart: (clock + at) * 1000,
      buildStart: (clock + at) * 1000,
      buildFinish: (clock + at + build) * 1000,
      rasterStart: (clock + at + build) * 1000,
      rasterFinish: (clock + at + build + raster) * 1000,
      rasterFinishWallTime: main
          .add(Duration(milliseconds: at + build + raster))
          .microsecondsSinceEpoch,
    );
  }

  test('a start is told from the process to its slow frames', () {
    expect(
      describeStart(
        main: main,
        process: main.subtract(const Duration(milliseconds: 400)),
        activity: main.subtract(const Duration(milliseconds: 300)),
        frames: [
          frame(50, build: 90, raster: 20),
          frame(170, build: 4, raster: 3),
          frame(200, build: 2, raster: 30),
        ],
        held: [
          (
            from: main.add(const Duration(milliseconds: 240)),
            length: const Duration(milliseconds: 210),
          ),
        ],
      ),
      'process -400 ms; activity -300 ms; main 0 ms; first frame +160 ms; '
      'slow frames: +50 (build 90, raster 20), +200 (build 2, raster 30); '
      'thread held: +240 for 210',
    );
  });

  test('a start no platform dates and no frame followed still has a line', () {
    expect(
      describeStart(main: main, frames: const []),
      'main 0 ms; slow frames: none; thread held: none',
    );
  });

  test('why Android ended a process is told in words', () {
    final at = DateTime(2027, 1, 1, 20, 2, 5);
    expect(
      describeExit({
        'at': at.millisecondsSinceEpoch,
        'reason': 3,
        'status': 0,
        'importance': 400,
        'rssKb': 412 * 1024,
        'description': null,
      }),
      'process ended 2027-01-01 20:02:05: low memory; status 0; '
      'it was cached in the background; rss 412 MB',
    );
    // A maker's own killer, and a reason newer than this build.
    expect(
      describeExit({
        'at': at.millisecondsSinceEpoch,
        'reason': 99,
        'status': 9,
        'importance': 410,
        'rssKb': 0,
        'description': 'stopped by the battery manager',
      }),
      'process ended 2027-01-01 20:02:05: reason 99; status 9; '
      'it was of importance 410; rss 0 MB; '
      'Android says "stopped by the battery manager"',
    );
  });
}
