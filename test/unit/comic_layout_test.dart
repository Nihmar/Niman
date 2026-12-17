// How one comic is laid out (#1420): the reader's choice, over what the comic
// says of itself, over the library's look.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_choice.dart';
import 'package:niman/src/comic/comic_hints.dart';
import 'package:niman/src/comic/comic_layout.dart';
import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/comic/comic_options.dart';
import 'package:niman/src/comic/comic_width.dart';

void main() {
  // A look that says the opposite of the defaults everywhere.
  const look = ComicLook(
    mode: ComicMode.stream,
    axis: ComicAxis.vertical,
    direction: ComicDirection.rightToLeft,
    spreads: ComicSpreads.always,
    coverAlone: false,
  );
  const none = ComicHints();
  const nothing = ComicChoice();

  test('with no hint and no choice the look is the layout', () {
    expect(
      ComicLayout.resolve(look, none, nothing),
      const ComicLayout(
        mode: ComicMode.stream,
        axis: ComicAxis.vertical,
        direction: ComicDirection.rightToLeft,
        spreads: ComicSpreads.always,
        coverAlone: false,
        width: ComicWidth.automatic,
      ),
    );
    final plain = ComicLayout.resolve(const ComicLook(), none, nothing);
    expect(plain.mode, ComicMode.pages);
    expect(plain.axis, ComicAxis.horizontal);
    expect(plain.rightToLeft, isFalse);
    expect(plain.spreads, ComicSpreads.wide);
    expect(plain.coverAlone, isTrue);
  });

  group('the mode', () {
    test('is the hint over the look', () {
      expect(
        ComicLayout.resolve(
          const ComicLook(),
          const ComicHints(stream: true),
          nothing,
        ).mode,
        ComicMode.stream,
      );
      expect(
        ComicLayout.resolve(
          look,
          const ComicHints(stream: false),
          nothing,
        ).mode,
        ComicMode.pages,
      );
    });

    test('is the choice over the hint and the look', () {
      expect(
        ComicLayout.resolve(
          const ComicLook(),
          const ComicHints(stream: true),
          const ComicChoice(mode: ComicMode.pages),
        ).mode,
        ComicMode.pages,
      );
      expect(
        ComicLayout.resolve(
          const ComicLook(),
          none,
          const ComicChoice(mode: ComicMode.stream),
        ).mode,
        ComicMode.stream,
      );
    });
  });

  group('the direction', () {
    test('is the hint over the look', () {
      expect(
        ComicLayout.resolve(
          const ComicLook(),
          const ComicHints(rightToLeft: true),
          nothing,
        ).direction,
        ComicDirection.rightToLeft,
      );
      expect(
        ComicLayout.resolve(
          look,
          const ComicHints(rightToLeft: false),
          nothing,
        ).direction,
        ComicDirection.leftToRight,
      );
    });

    test('is the choice over the hint and the look', () {
      final layout = ComicLayout.resolve(
        look,
        const ComicHints(rightToLeft: true),
        const ComicChoice(direction: ComicDirection.leftToRight),
      );
      expect(layout.direction, ComicDirection.leftToRight);
      expect(layout.rightToLeft, isFalse);
    });

    test('is not moved by a hint that is about the mode', () {
      expect(
        ComicLayout.resolve(
          const ComicLook(),
          const ComicHints(stream: true),
          nothing,
        ).direction,
        ComicDirection.leftToRight,
      );
    });
  });

  test('the axis is the choice over the look, and no hint is its', () {
    expect(
      ComicLayout.resolve(
        const ComicLook(),
        const ComicHints(rightToLeft: true, stream: true),
        nothing,
      ).axis,
      ComicAxis.horizontal,
    );
    expect(
      ComicLayout.resolve(
        const ComicLook(),
        none,
        const ComicChoice(axis: ComicAxis.vertical),
      ).axis,
      ComicAxis.vertical,
    );
    expect(
      ComicLayout.resolve(
        look,
        none,
        const ComicChoice(axis: ComicAxis.horizontal),
      ).axis,
      ComicAxis.horizontal,
    );
  });

  test('the spreads are the choice over the look, and no hint is its', () {
    expect(
      ComicLayout.resolve(
        look,
        const ComicHints(rightToLeft: true, stream: true),
        nothing,
      ).spreads,
      ComicSpreads.always,
    );
    expect(
      ComicLayout.resolve(
        look,
        none,
        const ComicChoice(spreads: ComicSpreads.never),
      ).spreads,
      ComicSpreads.never,
    );
  });

  test('the cover is the choice over the look, a false one included', () {
    expect(
      ComicLayout.resolve(
        look,
        none,
        const ComicChoice(coverAlone: true),
      ).coverAlone,
      isTrue,
    );
    expect(
      ComicLayout.resolve(
        const ComicLook(),
        none,
        const ComicChoice(coverAlone: false),
      ).coverAlone,
      isFalse,
    );
    expect(ComicLayout.resolve(look, none, nothing).coverAlone, isFalse);
  });

  test('a choice of every field wins over every hint and the look', () {
    final layout = ComicLayout.resolve(
      look,
      const ComicHints(rightToLeft: true, stream: true),
      const ComicChoice(
        mode: ComicMode.pages,
        axis: ComicAxis.horizontal,
        direction: ComicDirection.leftToRight,
        spreads: ComicSpreads.never,
        coverAlone: true,
        width: ComicWidth.window,
      ),
    );
    expect(
      layout,
      const ComicLayout(
        mode: ComicMode.pages,
        axis: ComicAxis.horizontal,
        direction: ComicDirection.leftToRight,
        spreads: ComicSpreads.never,
        coverAlone: true,
        width: ComicWidth.window,
      ),
    );
    expect(layout.hashCode, layout.hashCode);
  });

  test('hints compare by what they say', () {
    expect(
      const ComicHints(rightToLeft: true),
      const ComicHints(rightToLeft: true),
    );
    expect(const ComicHints(stream: true) == const ComicHints(), isFalse);
  });
}
