// The phone's Home at sizes of its own (#535): every kind of tile, at every
// size it takes, on narrow phones and with large text.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/home/home_layout.dart';
import 'package:niman/src/home/home_phone_size.dart';
import 'package:niman/src/home/home_tile.dart';
import 'package:niman/src/ui/home/home_tile_room.dart';

import '../fakes/full_home.dart';
import '../fakes/shell_harness.dart';

void main() {
  Finder tile(HomeTileKind kind) => find.byKey(Key('home-tile-${kind.name}'));

  for (final width in [320.0, 360.0, 412.0]) {
    for (final scale in [1.0, 1.6, 2.0]) {
      testWidgets('every tile fits at every size, $width wide, text $scale', (
        tester,
      ) async {
        final home = await FullHome.open(
          tester,
          // Tall enough for the whole Home: a tile off screen is not laid
          // out in full by every widget.
          size: Size(width, 9000),
          layout: FullHome.every(),
          scale: scale,
        );
        for (final columns in [1, 2]) {
          for (final rows in [1, 2, 3, 4]) {
            final layout = FullHome.every(columns: columns, rows: rows);
            await home.show(tester, layout);
            final size = '$columns x $rows';
            // An overflow is an exception: none may be left behind.
            expect(tester.takeException(), isNull, reason: size);
            for (final t in layout.tiles) {
              final drawn = tester.getSize(tile(t.kind!));
              final half = t.phoneSize.columns == 1;
              expect(
                drawn.width,
                half ? (width - 24 - 12) / 2 : width - 24,
                reason: '${t.id} at $size',
              );
              final height = t.phoneSize.rows! * 124.0 - 12;
              expect(
                drawn.height,
                t.kind!.phoneFits ? greaterThanOrEqualTo(height) : height,
                reason: '${t.id} at $size',
              );
            }
          }
        }
      });
    }
  }

  testWidgets('a long date leaves the row half of it', (tester) async {
    // A day is longest in Basque.
    final language = AppLanguages.choice;
    addTearDown(() => AppLanguages.choice = language);
    await FullHome.open(
      tester,
      size: const Size(360, 1600),
      layout: HomeLayout([
        FullHome.tile(HomeTileKind.recent, columns: 1, rows: 1),
        FullHome.tile(HomeTileKind.tasksDue, columns: 1, rows: 1),
      ]),
    );
    AppLanguages.choice = AppLanguage.basque;
    await settle(tester);
    expect(tester.takeException(), isNull);
    for (final (kind, date) in [
      (HomeTileKind.recent, '(a)'),
      (HomeTileKind.tasksDue, '${DateTime.now().year - 1} '),
    ]) {
      final end = find.descendant(
        of: tile(kind),
        matching: find.ancestor(
          of: find.textContaining(date),
          matching: find.byType(HomeRowEnd),
        ),
      );
      expect(end, findsAtLeast(1), reason: kind.name);
      final row = find.ancestor(of: end.first, matching: find.byType(Row));
      expect(
        tester.getSize(end.first).width,
        lessThanOrEqualTo(tester.getSize(row.first).width / 2),
        reason: kind.name,
      );
    }
  });

  for (final scale in [1.0, 1.6]) {
    testWidgets('a button is there at the smallest size, text $scale', (
      tester,
    ) async {
      await FullHome.open(
        tester,
        size: const Size(320, 4000),
        layout: FullHome.every(columns: 1, rows: 1),
        scale: scale,
      );
      for (final (kind, key) in [
        (HomeTileKind.journalToday, 'home-journal-write'),
        (HomeTileKind.study, 'home-study-first'),
        (HomeTileKind.randomNote, 'home-random-another'),
        for (final id in ['note', 'journal', 'task', 'long'])
          (HomeTileKind.actions, 'home-action-$id'),
      ]) {
        final button = tester.getRect(find.byKey(Key(key)));
        final frame = tester.getRect(tile(kind));
        expect(frame.expandToInclude(button), frame, reason: key);
      }
    });
  }

  testWidgets('a calendar shows every day whole, with large text too', (
    tester,
  ) async {
    await FullHome.open(
      tester,
      size: const Size(320, 4000),
      layout: FullHome.every(columns: 1, rows: 1),
      scale: 1.6,
    );
    final frame = tester.getRect(tile(HomeTileKind.journalCalendar));
    final days = find.descendant(
      of: tile(HomeTileKind.journalCalendar),
      matching: find.byWidgetPredicate(
        (w) => w is Text && int.tryParse(w.data ?? '') != null,
      ),
    );
    expect(days, findsAtLeast(28));
    for (final day in days.evaluate()) {
      final box = day.renderObject! as RenderBox;
      // As it is painted: the box around it shrinks it to its cell.
      final drawn = MatrixUtils.transformRect(
        box.getTransformTo(null),
        Offset.zero & box.size,
      );
      expect(frame.expandToInclude(drawn), frame, reason: '${day.widget}');
      expect(
        box.size.width,
        greaterThanOrEqualTo(box.getMaxIntrinsicWidth(99)),
      );
    }
  });

  testWidgets('two halves stand side by side, a full one under them', (
    tester,
  ) async {
    await FullHome.open(
      tester,
      size: const Size(360, 1600),
      layout: HomeLayout([
        FullHome.tile(HomeTileKind.recent, columns: 1, rows: 2),
        FullHome.tile(HomeTileKind.pinned, columns: 1, rows: 1),
        FullHome.tile(HomeTileKind.topTags, columns: 1, rows: 2),
        FullHome.tile(HomeTileKind.randomNote),
        FullHome.tile(HomeTileKind.study, columns: 1),
      ]),
    );
    Rect at(HomeTileKind kind) => tester.getRect(tile(kind));
    final recent = at(HomeTileKind.recent);
    final pinned = at(HomeTileKind.pinned);
    final tags = at(HomeTileKind.topTags);
    final random = at(HomeTileKind.randomNote);
    expect(pinned.topLeft, recent.topRight + const Offset(12, 0));
    expect(tags.topLeft, pinned.bottomLeft + const Offset(0, 12));
    expect(random.top, tags.bottom + 12);
    expect(random.width, 336);
    expect(
      at(HomeTileKind.study).topLeft,
      random.bottomLeft + const Offset(0, 12),
    );
  });
}
