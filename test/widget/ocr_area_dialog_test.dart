// The text read from an area (#1479): read in front of the reader, then
// copied or handed to an annotation; or why there is none.
import 'dart:async';
import 'dart:isolate';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/download/downloadable.dart';
import 'package:niman/src/ocr/ocr_area.dart';
import 'package:niman/src/ocr/ocr_language.dart';
import 'package:niman/src/ocr/ocr_page_source.dart';
import 'package:niman/src/ui/ocr/ocr_area_dialog.dart';
import 'package:niman/src/ui/strings.dart';

final class _Reader implements OcrTextReader {
  new(this.answer);

  final Future<String> Function() answer;
  Rect? asked;
  final List<List<Downloadable>> downloads = [];
  Future<void> Function(List<Downloadable> missing)? onDownload;

  @override
  Future<String> read(OcrPixels pixels, {Rect? area}) {
    asked = area;
    return answer();
  }

  @override
  Future<void> download(List<Downloadable> missing) async {
    downloads.add(missing);
    await onDownload?.call(missing);
  }
}

Future<OcrPixels> _pixels() async => (
  data: TransferableTypedData.fromList([Uint8List(4)]),
  width: 1,
  height: 1,
  bgra: false,
  ppi: 300,
);

void main() {
  Future<void> open(
    WidgetTester tester,
    _Reader reader, {
    void Function(String text)? onAnnotate,
  }) async {
    tester.view.physicalSize = const Size(900, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showOcrAreaText(
                  context,
                  pixels: _pixels,
                  area: const Rect.fromLTRB(0, 0, 0.5, 0.5),
                  onAnnotate: onAnnotate,
                  reader: reader,
                ),
                child: const Text('read'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('read'));
    await tester.pump();
  }

  testWidgets('waits while it reads, then shows the text', (tester) async {
    final answer = Completer<String>();
    final reader = _Reader(() => answer.future);
    await open(tester, reader);
    expect(find.byKey(const Key('ocr-area-reading')), findsOneWidget);
    answer.complete('  The text of the area.  ');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ocr-area-reading')), findsNothing);
    expect(find.text('The text of the area.'), findsOneWidget);
    expect(reader.asked, const Rect.fromLTRB(0, 0, 0.5, 0.5));
  });

  testWidgets('copies the text', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await open(tester, _Reader(() async => 'Copy me.'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ocr-area-copy')));
    await tester.pumpAndSettle();
    expect(copied, 'Copy me.');
  });

  testWidgets('hands the text to an annotation, and closes', (tester) async {
    String? annotated;
    await open(
      tester,
      _Reader(() async => 'Quote me.'),
      onAnnotate: (text) => annotated = text,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ocr-area-annotate')));
    await tester.pumpAndSettle();
    expect(annotated, 'Quote me.');
    expect(find.byKey(const Key('ocr-area-dialog')), findsNothing);
  });

  testWidgets('offers no annotating where there is none', (tester) async {
    await open(tester, _Reader(() async => 'Words.'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ocr-area-annotate')), findsNothing);
    expect(find.byKey(const Key('ocr-area-look-up')), findsOneWidget);
  });

  testWidgets('says when there is no text, no engine, or it failed', (
    tester,
  ) async {
    await open(tester, _Reader(() async => '  \n '));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ocr-area-nothing')), findsOneWidget);
    expect(find.byKey(const Key('ocr-area-copy')), findsNothing);
  });

  final italian = ocrLanguageByCode('ita')!.file(OcrQuality.fast)!;

  testWidgets('offers the download in place, with its size, and reads again '
      'once it is there (#1479)', (tester) async {
    var there = false;
    final reader = _Reader(() async {
      if (!there) throw OcrNotReady([italian]);
      return 'Now read.';
    })..onDownload = (_) async => there = true;
    await open(tester, reader);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ocr-area-download')), findsOneWidget);
    expect(
      find.textContaining(AppStrings.byteSize(italian.bytes)),
      findsWidgets,
    );
    expect(reader.downloads, isEmpty, reason: 'nothing is fetched unasked');

    await tester.tap(find.byKey(const Key('ocr-area-download-button')));
    await tester.pumpAndSettle();
    expect(reader.downloads.single, [italian]);
    expect(find.text('Now read.'), findsOneWidget);
  });

  testWidgets('shows the download under way, and says when it failed', (
    tester,
  ) async {
    final done = Completer<void>();
    final reader = _Reader(() async => throw OcrNotReady([italian]))
      ..onDownload = (_) => done.future;
    await open(tester, reader);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ocr-area-download-button')));
    await tester.pump();
    expect(find.byKey(const Key('ocr-area-downloading')), findsOneWidget);
    expect(find.byKey(const Key('ocr-area-download-button')), findsNothing);
    done.completeError(StateError('offline'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ocr-area-failed')), findsOneWidget);
  });

  testWidgets('says so when this platform has no engine to download', (
    tester,
  ) async {
    await open(tester, _Reader(() async => throw const OcrNotReady([])));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ocr-area-unavailable')), findsOneWidget);
    expect(find.byKey(const Key('ocr-area-download-button')), findsNothing);
  });

  testWidgets('says when reading failed', (tester) async {
    await open(tester, _Reader(() async => throw StateError('boom')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ocr-area-failed')), findsOneWidget);
  });
}
