// The look of the books opened from outside any library: kept on the device,
// put over the library's while one is read and taken away when it goes.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/app_theme.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/theme.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/epub/epub_progress.dart';
import 'package:niman/src/epub/epub_spacing.dart';
import 'package:niman/src/library/session_epub_look.dart';
import 'package:niman/src/reading/outside_books.dart';
import 'package:niman/src/reading/outside_epub_look.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/sample_themes.dart';

void main() {
  late Directory dir;
  late OutsideBooks books;
  late FakeLibrarySession app;
  late OutsideEpubLook outside;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_outside_look_');
    books = OutsideBooks(() async => dir.path);
    app = FakeLibrarySession();
    outside = OutsideEpubLook(books, app);
  });
  tearDown(() {
    EpubLooks.clearOverride();
    EpubLooks.reset();
    dir.deleteSync(recursive: true);
  });

  /// What an open library published before the book was opened.
  final published = EpubLook(
    theme: AppPalette.gruvbox.id,
    font: EpubFont.mono,
    textScale: 1.3,
  );
  const gruvbox = BuiltinAppTheme(AppPalette.gruvbox);

  group('the look', () {
    test('starts, with none kept, from the look published', () async {
      EpubLooks.apply(published);
      expect(await outside.look, published);
      expect(await books.storedLook(), isNull, reason: 'nothing kept yet');
    });

    test('is the one kept, once there is one', () async {
      EpubLooks.apply(published);
      await books.writeLook(const EpubLook(font: EpubFont.sans));
      expect(await outside.look, const EpubLook(font: EpubFont.sans));
    });

    test('keeps what the sheet sets, shown or not', () async {
      await outside.setLook(const EpubLook(font: EpubFont.serif));
      expect(await books.look(), const EpubLook(font: EpubFont.serif));
      expect(EpubLooks.look, const EpubLook(), reason: 'not on screen');
    });

    test('keeps how the text is spaced', () async {
      final spaced = EpubLook(
        spacing: const EpubSpacing()
            .withMeasure(EpubMeasure.margin, 48)
            .withToggle(EpubToggle.justify, on: true),
      );
      await outside.setLook(spaced);
      expect(await books.look(), spaced);
    });

    test('lists the custom themes of the installation', () async {
      await app.saveCustomTheme(sampleCustomTheme());
      expect((await outside.customThemes()).map((theme) => theme.id), [
        'sample',
      ]);
    });
  });

  group('on screen', () {
    test('shows the device look, with the theme it names', () async {
      EpubLooks.apply(published);
      final kept = EpubLook(
        theme: AppPalette.sepia.id,
        font: EpubFont.serif,
        textScale: 1.6,
      );
      await books.writeLook(kept);
      await outside.show();
      expect(outside.shown, isTrue);
      expect(EpubLooks.look, kept);
      expect(EpubLooks.theme?.id, AppPalette.sepia.id);
    });

    test('shows a custom theme of the installation', () async {
      await app.saveCustomTheme(sampleCustomTheme());
      final id = CustomAppTheme(sampleCustomTheme()).id;
      await books.writeLook(EpubLook(theme: id));
      await outside.show();
      expect(EpubLooks.theme?.id, id);
    });

    test("shows the app's theme for a custom one that is gone", () async {
      await books.writeLook(const EpubLook(theme: 'custom:gone'));
      await outside.show();
      expect(EpubLooks.look.theme, 'custom:gone');
      expect(EpubLooks.theme, isNull);
    });

    test('shows, with none kept, what was published, and keeps none', () async {
      EpubLooks.apply(published, theme: gruvbox);
      await outside.show();
      expect(EpubLooks.look, published);
      expect(await books.storedLook(), isNull);
    });

    test('shows the look of the library again, when it goes', () async {
      final before = EpubLook(
        theme: AppPalette.gruvbox.id,
        brightness: AppBrightness.night,
      );
      EpubLooks.apply(before, theme: gruvbox);
      await books.writeLook(EpubLook(theme: AppPalette.sepia.id));
      await outside.show();
      expect(EpubLooks.look.theme, AppPalette.sepia.id);
      outside.hide();
      expect(outside.shown, isFalse);
      expect(EpubLooks.look, before);
      expect(EpubLooks.theme?.id, AppPalette.gruvbox.id);
    });

    test('shows the default look, and no theme, when it goes', () async {
      await books.writeLook(EpubLook(theme: AppPalette.sepia.id));
      await outside.show();
      outside.hide();
      expect(EpubLooks.look, const EpubLook());
      expect(EpubLooks.theme, isNull);
    });

    test('shown twice is on screen once', () async {
      EpubLooks.apply(published);
      await books.writeLook(const EpubLook(font: EpubFont.sans));
      await outside.show();
      await outside.show();
      outside.hide();
      expect(EpubLooks.look, published);
    });

    test('hidden while it is not shown does nothing', () async {
      EpubLooks.apply(published);
      outside.hide();
      expect(EpubLooks.look, published);
    });

    test('gone before it was read shows nothing', () async {
      EpubLooks.apply(published);
      await books.writeLook(const EpubLook(font: EpubFont.sans));
      final shown = outside.show();
      outside.hide();
      await shown;
      expect(EpubLooks.look, published);
    });

    test('keeps its look over what a library publishes meanwhile', () async {
      final kept = EpubLook(theme: AppPalette.sepia.id);
      await books.writeLook(kept);
      await outside.show();
      final later = EpubLook(theme: AppPalette.gruvbox.id, textScale: 1.2);
      EpubLooks.apply(later, theme: gruvbox);
      expect(EpubLooks.look, kept, reason: 'the device look wins');
      expect(EpubLooks.theme?.id, AppPalette.sepia.id);
      outside.hide();
      expect(EpubLooks.look, later, reason: 'the library look shows now');
      expect(EpubLooks.theme, gruvbox);
    });

    test('previews on the layer that shows', () async {
      await books.writeLook(const EpubLook(font: EpubFont.sans));
      await outside.show();
      EpubLooks.apply(published, theme: gruvbox);
      EpubLooks.preview(EpubLooks.look.copyWith(textScale: 1.8));
      expect(EpubLooks.look.font, EpubFont.sans);
      expect(EpubLooks.look.textScale, 1.8);
      outside.hide();
      expect(EpubLooks.look, published, reason: 'the library look as it was');
    });

    test('follows what is set while it is on screen', () async {
      await outside.show();
      await outside.setLook(EpubLook(theme: AppPalette.sepia.id));
      expect(EpubLooks.look.theme, AppPalette.sepia.id);
      expect(EpubLooks.theme?.id, AppPalette.sepia.id);
      expect((await books.look()).theme, AppPalette.sepia.id);
      outside.hide();
      expect(EpubLooks.look, const EpubLook());
    });
  });

  group('the callbacks of the pane', () {
    test('keep a text size, the rest of the look as it was', () async {
      await books.writeLook(const EpubLook(font: EpubFont.mono));
      await outside.show();
      await outside.keepTextScale(1.4);
      expect(
        await books.look(),
        const EpubLook(font: EpubFont.mono, textScale: 1.4),
      );
      expect(EpubLooks.look.textScale, 1.4);
    });

    test('keep a size within the range of the books', () async {
      await outside.keepTextScale(9);
      expect((await books.look()).textScale, maxBookTextScale);
    });

    test('keep a size from the look published, with none kept', () async {
      EpubLooks.apply(published);
      await outside.show();
      await outside.keepTextScale(1.1);
      expect(
        await books.look(),
        EpubLook(
          theme: AppPalette.gruvbox.id,
          font: EpubFont.mono,
          textScale: 1.1,
        ),
      );
    });

    test('keep the view of the progress line', () async {
      await books.writeLook(const EpubLook(textScale: 1.2));
      await outside.keepProgressView(EpubProgressView.time);
      expect(
        await books.look(),
        const EpubLook(textScale: 1.2, progress: EpubProgressView.time),
      );
    });

    test('together lose neither', () async {
      await books.writeLook(const EpubLook(font: EpubFont.serif));
      await outside.show();
      await Future.wait([
        outside.keepTextScale(1.5),
        outside.keepProgressView(EpubProgressView.book),
        outside.keepTextScale(1.7),
      ]);
      const kept = EpubLook(
        font: EpubFont.serif,
        textScale: 1.7,
        progress: EpubProgressView.book,
      );
      expect(await books.look(), kept);
      expect(EpubLooks.look, kept);
    });
  });

  group("the library's own", () {
    test('is its settings, as it was', () async {
      final session = FakeLibrarySession();
      final source = SessionEpubLook(session);
      expect(await source.look, const EpubLook());
      await source.setLook(const EpubLook(font: EpubFont.mono));
      expect((await session.epubLook).font, EpubFont.mono);
      expect((await source.look).font, EpubFont.mono);
      await session.saveCustomTheme(sampleCustomTheme());
      expect((await source.customThemes()).single.id, 'sample');
    });
  });
}
