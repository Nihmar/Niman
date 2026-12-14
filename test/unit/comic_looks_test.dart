// The look the comics wear (#1420): published by the library session, put
// over by a screen of comics outside any library, and edited through the
// source the look sheet is handed.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/comic/comic_looks.dart';
import 'package:niman/src/comic/comic_options.dart';
import 'package:niman/src/core/app_theme.dart';
import 'package:niman/src/core/settings/custom_theme_repo.dart';
import 'package:niman/src/core/theme.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/library/open_library_preferences.dart';
import 'package:niman/src/library/open_library_settings.dart';
import 'package:niman/src/library/session_comic_look.dart';
import 'package:niman/src/library/session_themes.dart';
import 'package:niman/src/reading/outside_books.dart';
import 'package:niman/src/reading/outside_comic_look.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';
import '../fakes/sample_themes.dart';

void main() {
  const gruvbox = BuiltinAppTheme(AppPalette.gruvbox);
  final published = ComicLook(
    theme: AppPalette.gruvbox.id,
    direction: ComicDirection.rightToLeft,
  );

  tearDown(() {
    ComicLooks.clearOverride();
    ComicLooks.reset();
  });

  group('the global look', () {
    test('starts as a fresh library has it', () {
      expect(ComicLooks.look, const ComicLook());
      expect(ComicLooks.theme, isNull);
    });

    test('publishes the library look, and tells the panes once', () {
      final seen = <int>[];
      void listener() => seen.add(ComicLooks.revision.value);
      ComicLooks.revision.addListener(listener);
      addTearDown(() => ComicLooks.revision.removeListener(listener));
      ComicLooks.apply(published, theme: gruvbox);
      expect(ComicLooks.look, published);
      expect(ComicLooks.theme, gruvbox);
      ComicLooks.apply(published, theme: gruvbox);
      expect(seen, hasLength(1), reason: 'the same look is no change');
    });

    test('puts a screen over the library, which shows again when it goes', () {
      ComicLooks.apply(published, theme: gruvbox);
      const over = ComicLook(spreads: ComicSpreads.never);
      ComicLooks.override(over);
      expect(ComicLooks.look, over);
      expect(ComicLooks.theme, isNull);
      ComicLooks.apply(const ComicLook(coverAlone: false));
      expect(ComicLooks.look, over, reason: 'the override wins');
      ComicLooks.clearOverride();
      expect(ComicLooks.look, const ComicLook(coverAlone: false));
    });

    test('previews on the layer that shows', () {
      ComicLooks.apply(published, theme: gruvbox);
      ComicLooks.preview(published.copyWith(coverAlone: false));
      expect(ComicLooks.look.coverAlone, isFalse);
      expect(ComicLooks.theme, gruvbox);
      ComicLooks.override(const ComicLook());
      ComicLooks.preview(const ComicLook(mode: ComicMode.stream));
      expect(ComicLooks.look.mode, ComicMode.stream);
      ComicLooks.clearOverride();
      expect(ComicLooks.look.coverAlone, isFalse, reason: 'the library kept');
      expect(ComicLooks.look.mode, ComicMode.pages);
    });

    test('is put back when the library closes, an override stays', () {
      ComicLooks.apply(published, theme: gruvbox);
      ComicLooks.reset();
      expect(ComicLooks.look, const ComicLook());
      expect(ComicLooks.theme, isNull);
      ComicLooks.override(published);
      ComicLooks.reset();
      expect(ComicLooks.look, published);
    });

    test('is not the books look', () {
      ComicLooks.apply(published);
      expect(EpubLooks.look, const EpubLook());
      EpubLooks.apply(const EpubLook(font: EpubFont.mono));
      expect(ComicLooks.look, published);
      EpubLooks.reset();
    });
  });

  group('the library session', () {
    late AppDatabase db;
    late int changed;
    late SessionThemes themes;
    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      changed = 0;
      themes = SessionThemes(
        appDatabase: () async => db,
        onCustomThemesChanged: () async => changed++,
      );
    });
    tearDown(() => db.close());

    test('publishes a shipped palette', () async {
      await themes.publishComicLook(published);
      expect(ComicLooks.look, published);
      expect(ComicLooks.theme?.id, AppPalette.gruvbox.id);
    });

    test(
      'publishes a custom theme of the device, none when it is gone',
      () async {
        await CustomThemeRepo(db).save(sampleCustomTheme());
        final id = CustomAppTheme(sampleCustomTheme()).id;
        await themes.publishComicLook(ComicLook(theme: id));
        expect(ComicLooks.theme?.id, id);
        await themes.deleteCustomTheme('sample');
        expect(changed, 1, reason: 'the session republishes on a deletion');
        await themes.publishComicLook(ComicLook(theme: id));
        expect(ComicLooks.look.theme, id);
        expect(ComicLooks.theme, isNull);
      },
    );

    test('keeps what is set in the settings, and puts it on screen', () async {
      final library = Directory.systemTemp.createTempSync('niman_comic_look_');
      addTearDown(() => library.deleteSync(recursive: true));
      Directory(p.join(library.path, '.niman')).createSync();
      final settings = OpenLibrarySettings();
      await settings.attach(library.path, db, opening: true);
      final shown = <ComicLook>[];
      final preferences = OpenLibraryPreferences(
        settings,
        (_) async {},
        (look) async => shown.add(look),
        (_) async {},
      );
      expect(await preferences.comicLook, const ComicLook());
      final look = ComicLook(
        theme: AppPalette.sepia.id,
        mode: ComicMode.stream,
        direction: ComicDirection.rightToLeft,
        showClock: true,
      );
      await preferences.setComicLook(look);
      expect(shown, [look]);
      expect(await preferences.comicLook, look);
      // The next open of the library finds it, in the device's settings.
      final reopened = OpenLibrarySettings();
      await reopened.attach(library.path, db, opening: true);
      expect((await reopened.config).comicLook, look);
      expect((await reopened.config).epubLook, const EpubLook());
    });
  });

  group('the look sheet source', () {
    test('of the library is its settings, as they were', () async {
      final session = FakeLibrarySession();
      final source = SessionComicLook(session);
      expect(await source.look, const ComicLook());
      await source.setLook(const ComicLook(axis: ComicAxis.vertical));
      expect((await session.comicLook).axis, ComicAxis.vertical);
      expect((await source.look).axis, ComicAxis.vertical);
      expect(ComicLooks.look.axis, ComicAxis.vertical, reason: 'on screen');
      await session.saveCustomTheme(sampleCustomTheme());
      expect((await source.customThemes()).single.id, 'sample');
      await session.close();
      expect(ComicLooks.look, const ComicLook(), reason: 'put back on close');
    });
  });

  group('outside any library', () {
    late Directory dir;
    late OutsideBooks books;
    late FakeLibrarySession app;
    late OutsideComicLook outside;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('niman_outside_comic_look_');
      books = OutsideBooks(() async => dir.path);
      app = FakeLibrarySession();
      outside = OutsideComicLook(books, app);
    });
    tearDown(() => dir.deleteSync(recursive: true));

    test(
      'starts, with none kept, from the look published, and keeps none',
      () async {
        ComicLooks.apply(published);
        expect(await outside.look, published);
        expect(await books.storedComicLook(), isNull);
      },
    );

    test('is the one kept, once there is one', () async {
      ComicLooks.apply(published);
      await books.writeComicLook(const ComicLook(spreads: ComicSpreads.never));
      expect(await outside.look, const ComicLook(spreads: ComicSpreads.never));
    });

    test('keeps what the sheet sets, shown or not', () async {
      await outside.setLook(const ComicLook(coverAlone: false));
      expect(await books.storedComicLook(), const ComicLook(coverAlone: false));
      expect(ComicLooks.look, const ComicLook(), reason: 'not on screen');
    });

    test('lists the custom themes of the installation', () async {
      await app.saveCustomTheme(sampleCustomTheme());
      expect((await outside.customThemes()).map((theme) => theme.id), [
        'sample',
      ]);
    });

    test('shows the device look, with its theme, over the library', () async {
      ComicLooks.apply(published, theme: gruvbox);
      final kept = ComicLook(
        theme: AppPalette.sepia.id,
        mode: ComicMode.stream,
      );
      await books.writeComicLook(kept);
      await outside.show();
      expect(outside.shown, isTrue);
      expect(ComicLooks.look, kept);
      expect(ComicLooks.theme?.id, AppPalette.sepia.id);
      ComicLooks.apply(const ComicLook(showClock: true));
      expect(ComicLooks.look, kept, reason: 'the device look wins');
      outside.hide();
      expect(outside.shown, isFalse);
      expect(ComicLooks.look, const ComicLook(showClock: true));
    });

    test('shows a custom theme, none for one that is gone', () async {
      await app.saveCustomTheme(sampleCustomTheme());
      final id = CustomAppTheme(sampleCustomTheme()).id;
      await books.writeComicLook(ComicLook(theme: id));
      await outside.show();
      expect(ComicLooks.theme?.id, id);
      outside.hide();
      await books.writeComicLook(const ComicLook(theme: 'custom:gone'));
      await outside.show();
      expect(ComicLooks.look.theme, 'custom:gone');
      expect(ComicLooks.theme, isNull);
    });

    test('shows what was published, with none kept; hidden, nothing', () async {
      ComicLooks.apply(published, theme: gruvbox);
      outside.hide();
      await outside.show();
      await outside.show();
      expect(ComicLooks.look, published);
      expect(await books.storedComicLook(), isNull);
      outside.hide();
      expect(ComicLooks.look, published);
    });

    test('gone before it was read shows nothing', () async {
      ComicLooks.apply(published);
      await books.writeComicLook(const ComicLook(coverAlone: false));
      final shown = outside.show();
      outside.hide();
      await shown;
      expect(ComicLooks.look, published);
    });

    test('follows what is set while it is on screen', () async {
      await outside.show();
      await outside.setLook(ComicLook(theme: AppPalette.sepia.id));
      expect(ComicLooks.look.theme, AppPalette.sepia.id);
      expect(ComicLooks.theme?.id, AppPalette.sepia.id);
      outside.hide();
      expect(ComicLooks.look, const ComicLook());
    });

    test('is kept apart from the books look', () async {
      await outside.setLook(const ComicLook(coverAlone: false));
      await books.writeLook(const EpubLook(font: EpubFont.mono));
      expect(await books.look(), const EpubLook(font: EpubFont.mono));
      expect(await books.storedComicLook(), const ComicLook(coverAlone: false));
    });
  });
}
