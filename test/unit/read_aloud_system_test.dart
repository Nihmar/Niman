// Read aloud on the platforms with no service of their own (#1475): the
// queue that speaks a sentence at a time, and the system's speech behind it:
// the plugin's channel, and speech-dispatcher's client.
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/epub_read_aloud_engine.dart';
import 'package:niman/src/ui/epub_read_aloud_queue.dart';
import 'package:niman/src/ui/epub_read_aloud_system.dart';

/// A backend whose sentences end when the test says so.
final class _Backend implements SpeechBackend {
  final List<String> spoken = [];
  final List<({double rate, String? voice, String? language})> asked = [];
  final List<Completer<SpeechOutcome>> open = [];
  int stops = 0;
  List<SpeechVoice> installed = const [];

  @override
  Future<SpeechOutcome> speak(
    String text, {
    required double rate,
    String? voice,
    String? language,
  }) {
    spoken.add(text);
    asked.add((rate: rate, voice: voice, language: language));
    final done = Completer<SpeechOutcome>();
    open.add(done);
    return done.future;
  }

  @override
  Future<void> stop() async {
    stops++;
    // A stopped sentence is over.
    for (final done in open) {
      if (!done.isCompleted) done.complete(SpeechOutcome.spoken);
    }
  }

  @override
  Future<List<SpeechVoice>> voices() async => installed;
}

void main() {
  group('the queue', () {
    late _Backend backend;
    late QueuedReadAloudEngine engine;
    late List<ReadAloudEvent> events;
    setUp(() {
      backend = _Backend();
      engine = QueuedReadAloudEngine(backend);
      events = [];
      engine.events.listen(events.add);
    });

    String name(ReadAloudEvent event) => switch (event) {
      ReadAloudStarted(:final id) => 'start $id',
      ReadAloudDone(:final id) => 'done $id',
      ReadAloudFailed(:final id) => 'fail $id',
      ReadAloudCommanded() => 'command',
    };

    Future<List<String>> told() async {
      await pumpEventQueue();
      return [for (final event in events) name(event)];
    }

    test('speaks a sentence at a time, in order, telling each', () async {
      await engine.speak(1, 'One.', flush: true, rate: 1);
      await engine.speak(2, 'Two.', flush: false, rate: 1);
      expect(await told(), ['start 1']);
      expect(backend.spoken, ['One.']);

      backend.open[0].complete(SpeechOutcome.spoken);
      expect(await told(), ['start 1', 'done 1', 'start 2']);
      backend.open[1].complete(SpeechOutcome.spoken);
      expect(await told(), ['start 1', 'done 1', 'start 2', 'done 2']);
    });

    test('a flush drops what was queued and what was being said', () async {
      await engine.speak(1, 'One.', flush: true, rate: 1);
      await engine.speak(2, 'Two.', flush: false, rate: 1);
      await pumpEventQueue();
      await engine.speak(3, 'Three.', flush: true, rate: 1);
      await pumpEventQueue();
      // The sentence cut off is not told as done, nor the one dropped started.
      expect(await told(), ['start 1', 'start 3']);
      expect(backend.spoken, ['One.', 'Three.']);
      // Stopped when it started, and again for the sentence that cut it off.
      expect(backend.stops, 2);
      backend.open[1].complete(SpeechOutcome.spoken);
      expect(await told(), ['start 1', 'start 3', 'done 3']);
    });

    test('a stop ends the queue and tells nothing more', () async {
      await engine.speak(1, 'One.', flush: true, rate: 1);
      await engine.speak(2, 'Two.', flush: false, rate: 1);
      await pumpEventQueue();
      await engine.stop();
      expect(await told(), ['start 1']);
      expect(backend.spoken, ['One.']);
    });

    test(
      'a sentence that cannot be spoken fails, and what follows waits',
      () async {
        await engine.speak(1, 'One.', flush: true, rate: 1);
        await engine.speak(2, 'Two.', flush: false, rate: 1);
        await pumpEventQueue();
        backend.open[0].complete(SpeechOutcome.failed);
        expect(await told(), ['start 1', 'fail 1']);
        expect(backend.spoken, ['One.']);
      },
    );

    test('passes the speed, the voice and the language on', () async {
      await engine.speak(
        1,
        'Ciao.',
        flush: true,
        rate: 1.5,
        voice: 'Alice',
        language: 'it',
      );
      await pumpEventQueue();
      expect(backend.asked.single, (rate: 1.5, voice: 'Alice', language: 'it'));
    });
  });

  group('the voices', () {
    test(
      'are those of the language, whatever the locale is written like',
      () async {
        final backend = _Backend()
          ..installed = const [
            (name: 'Alice', locale: 'it-IT'),
            (name: 'Luca', locale: 'it_IT'),
            (name: 'Daniel', locale: 'en-GB'),
          ];
        final engine = QueuedReadAloudEngine(backend);
        final italian = await engine.voices('it');
        expect(italian.available, isTrue);
        expect(
          [for (final voice in italian.voices) voice.name],
          ['Alice', 'Luca'],
        );
        expect((await engine.voices('IT-ch')).voices, hasLength(2));
        expect((await engine.voices('fr')).available, isFalse);
        // A platform that lists none does not say it cannot speak.
        expect(
          (await QueuedReadAloudEngine(_Backend()).voices('fr')).available,
          isTrue,
        );
        expect((await engine.voices(null)).voices, hasLength(3));
      },
    );

    test('have no settings to be sent to on these platforms', () async {
      expect(QueuedReadAloudEngine(_Backend()).hasSettings, isFalse);
      await QueuedReadAloudEngine(_Backend()).openSettings();
    });
  });

  group('the speed', () {
    test("half to twice is the plugin's quarter to its top", () {
      expect(flutterTtsRate(1), 0.5);
      expect(flutterTtsRate(0.5), 0.25);
      expect(flutterTtsRate(2), 1.0);
      expect(flutterTtsRate(3), 1.0);
    });

    test("is speech-dispatcher's -100 to 100 round 0", () {
      expect(speechDispatcherRate(1), 0);
      expect(speechDispatcherRate(0.5), -50);
      expect(speechDispatcherRate(2), 100);
      expect(speechDispatcherRate(0.1), -90);
    });
  });

  group('speech-dispatcher', () {
    test('lists the voices under the header', () {
      expect(
        parseSpdVoices(
          '          NAME                 LANGUAGE       VARIANT\n'
          '          afrikaans            af             none\n'
          '          italian              it             Female1\n'
          '\n',
        ),
        [(name: 'afrikaans', locale: 'af'), (name: 'italian', locale: 'it')],
      );
    });

    test('speaks through spd-say, waiting for the end', () async {
      final calls = <List<String>>[];
      final backend = SpeechDispatcherBackend(
        run: (command, arguments) async {
          calls.add([command, ...arguments]);
          return ProcessResult(0, 0, '', '');
        },
      );
      final outcome = await backend.speak(
        'Ciao a tutti.',
        rate: 1.5,
        language: 'it',
        voice: 'italian',
      );
      expect(outcome, SpeechOutcome.spoken);
      expect(calls.single, [
        'spd-say',
        '-w',
        '-r',
        '50',
        '-l',
        'it',
        '-y',
        'italian',
        '--',
        'Ciao a tutti.',
      ]);
    });

    test('fails where there is no client, or it fails', () async {
      final missing = SpeechDispatcherBackend(
        run: (command, arguments) =>
            throw ProcessException(command, arguments, 'not found'),
      );
      expect(await missing.speak('x', rate: 1), SpeechOutcome.failed);
      expect(await missing.voices(), isEmpty);
      await missing.stop();
      final broken = SpeechDispatcherBackend(
        run: (command, arguments) async => ProcessResult(0, 1, '', 'no'),
      );
      expect(await broken.speak('x', rate: 1), SpeechOutcome.failed);
    });

    test('stops what is said with spd-say -S', () async {
      final calls = <List<String>>[];
      await SpeechDispatcherBackend(
        run: (command, arguments) async {
          calls.add([command, ...arguments]);
          return ProcessResult(0, 0, '', '');
        },
      ).stop();
      expect(calls.single, ['spd-say', '-S']);
    });
  });

  group('the plugin', () {
    final calls = <MethodCall>[];

    setUp(() {
      calls.clear();
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('flutter_tts'), (
            call,
          ) async {
            calls.add(call);
            if (call.method == 'getVoices') {
              return [
                {'name': 'Alice', 'locale': 'it-IT'},
                {'name': 'Daniel', 'locale': 'en-GB'},
              ];
            }
            return 1;
          });
    });

    tearDown(() {
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('flutter_tts'), null);
    });

    test('speaks with the voice of the language, at the speed asked', () async {
      final outcome = await FlutterTtsBackend().speak(
        'Ciao.',
        rate: 2,
        language: 'it',
      );
      expect(outcome, SpeechOutcome.spoken);
      final names = [for (final call in calls) call.method];
      expect(names, containsAllInOrder(['awaitSpeakCompletion', 'speak']));
      final rate = calls.firstWhere((c) => c.method == 'setSpeechRate');
      expect(rate.arguments, 1.0);
      final voice = calls.firstWhere((c) => c.method == 'setVoice');
      expect(voice.arguments, {'name': 'Alice', 'locale': 'it-IT'});
      expect(calls.last.arguments, 'Ciao.');
    });

    test('names the voice when it is asked for by name', () async {
      await FlutterTtsBackend().speak('Hello.', rate: 1, voice: 'Daniel');
      final voice = calls.firstWhere((c) => c.method == 'setVoice');
      expect(voice.arguments, {'name': 'Daniel', 'locale': 'en-GB'});
    });

    test('lists what the system has', () async {
      expect(await FlutterTtsBackend().voices(), [
        (name: 'Alice', locale: 'it-IT'),
        (name: 'Daniel', locale: 'en-GB'),
      ]);
    });
  });
}
