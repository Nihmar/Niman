// The apps a selection can be handed to on Android: what each is called,
// which are pinned and where that is kept, and the list read again after the
// app was away.
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/selection_bar/text_app.dart';
import 'package:niman/src/ui/selection_bar/text_app_pins.dart';
import 'package:niman/src/ui/selection_bar/text_apps.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_text_apps.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('what an app is called', () {
    String? name({String? label, String? app}) => TextApp.fromMap({
      'package': 'com.example.reader',
      'activity': 'com.example.reader.DeepLinkActivity',
      'label': ?label,
      'appLabel': ?app,
    })?.name;

    test('as its activity says', () {
      expect(name(label: 'Translate', app: 'Reader'), 'Translate');
    });

    test('as its app, where the activity says nothing', () {
      expect(name(label: '', app: 'Reader'), 'Reader');
      expect(name(app: 'Reader'), 'Reader');
    });

    test('by its package, where neither says: never by its class', () {
      expect(name(), 'com.example.reader');
    });

    test('an entry that names no activity is no app', () {
      expect(TextApp.fromMap(const {'package': 'com.example'}), isNull);
    });

    test('two apps with the same name take their own', () {
      final apps = toldApart([
        textApp('com.two', 'Translate', appName: 'Two'),
        textApp('com.one', 'Translate', appName: 'One'),
        textApp('com.browser', 'Search', appName: 'Browser'),
      ]);
      expect(
        [for (final app in apps) app.name],
        ['Search', 'Translate · One', 'Translate · Two'],
      );
    });

    test('two activities of one app take a number, each its own always', () {
      const first = TextApp(
        package: 'com.one',
        activity: 'com.one.A',
        name: 'One',
        appName: 'One',
      );
      const second = TextApp(
        package: 'com.one',
        activity: 'com.one.B',
        name: 'One',
        appName: 'One',
      );
      for (final listed in [
        [first, second],
        [second, first],
      ]) {
        expect(
          {for (final app in toldApart(listed)) app.activity: app.name},
          {'com.one.A': 'One', 'com.one.B': 'One (2)'},
        );
      }
    });
  });

  group('the pins', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('niman_text_apps'));
    tearDown(() => dir.deleteSync(recursive: true));

    FileTextAppPins kept() =>
        FileTextAppPins(() async => p.join(dir.path, 'support'));

    TextApps apps(FakeTextAppSource source) {
      final apps = TextApps(source, kept());
      addTearDown(apps.dispose);
      return apps;
    }

    test('are kept across restarts, in the order they were made', () async {
      final source = FakeTextAppSource([
        textApp('com.a', 'Alpha'),
        textApp('com.b', 'Beta'),
        textApp('com.c', 'Gamma'),
      ]);
      final before = apps(source);
      await before.prepare();
      expect(before.pinned, isEmpty);
      await before.toggle(before.apps[2]);
      await before.toggle(before.apps[0]);

      final after = apps(source);
      await after.prepare();
      expect([for (final app in after.pinned) app.name], ['Gamma', 'Alpha']);
      await after.toggle(after.apps[2]);
      expect(await kept().read(), ['com.a/com.a.Main']);
    });

    test('of an app uninstalled are not shown, and wait for it', () async {
      final source = FakeTextAppSource([
        textApp('com.a', 'Alpha'),
        textApp('com.b', 'Beta'),
      ]);
      final before = apps(source);
      await before.prepare();
      await before.toggle(before.apps.first);

      source.apps.removeAt(0);
      final without = apps(source);
      await without.prepare();
      expect(without.pinned, isEmpty);
      await without.toggle(without.apps.single);
      expect(await kept().read(), ['com.a/com.a.Main', 'com.b/com.b.Main']);
    });

    test('of a file that cannot be read are none', () async {
      Directory(p.join(dir.path, 'support')).createSync();
      File(p.join(dir.path, 'support', FileTextAppPins.fileName))
          .writeAsStringSync('{"pinned": 3');
      expect(await kept().read(), isEmpty);
    });
  });

  group('the list', () {
    void resume() =>
        [
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
          AppLifecycleState.paused,
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ].forEach(
          TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged,
        );

    test('is read once, and again after the app was away', () async {
      final source = FakeTextAppSource([textApp('com.a', 'Alpha')]);
      final apps = TextApps(source, MemoryTextAppPins());
      addTearDown(apps.dispose);
      await apps.prepare();
      await apps.prepare();
      expect(source.listed, 1);

      source.apps.add(textApp('com.b', 'Beta'));
      resume();
      // The old list stands in: the new one says when it is there.
      var told = 0;
      apps.addListener(() => told++);
      await apps.prepare();
      await pumpEventQueue();
      expect(source.listed, 2);
      expect(told, 1);
      expect(apps.apps, hasLength(2));
    });

    test('that could not be read is asked for again', () async {
      final source = FakeTextAppSource([textApp('com.a', 'Alpha')])
        ..fails = true;
      final apps = TextApps(source, MemoryTextAppPins());
      addTearDown(apps.dispose);
      await apps.prepare();
      expect(apps.apps, isEmpty);
      source.fails = false;
      await apps.prepare();
      expect(apps.apps, hasLength(1));
    });
  });
}
