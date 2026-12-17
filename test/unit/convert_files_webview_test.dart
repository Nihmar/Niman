// Loose PDFs where the system WebView prints (Android, a Mac's WebKit)
// (#1547): the conversion's isolate asks the UI isolate to print each page,
// as the folder's zip does, and a stop reaches the platform print.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/export/export_note.dart';
import 'package:niman/src/export/files/convert_export.dart';
import 'package:niman/src/export/files/convert_request.dart';
import 'package:niman/src/export/files/convert_result.dart';
import 'package:niman/src/export/pdf_webview.dart';
import 'package:path/path.dart' as p;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory lib;
  final printed = <String>[];
  var cancels = 0;

  setUp(() async {
    debugSystemWebViewPrints = true;
    printed.clear();
    cancels = 0;
    lib = await Directory.systemTemp.createTemp('niman_convert_webview_');
    await Directory(p.join(lib.path, 'Notes', 'sub')).create(recursive: true);
    await File(p.join(lib.path, 'Notes', 'a.md'))
        .writeAsString('# A\n\nalpha\n');
    await File(p.join(lib.path, 'Notes', 'sub', 'b.md'))
        .writeAsString('# B\n\nbeta\n');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel(webViewPdfChannel), (
          call,
        ) async {
          if (call.method == 'cancel') {
            cancels++;
            return null;
          }
          final arguments = (call.arguments as Map).cast<String, String>();
          printed.add(File(arguments['htmlPath']!).readAsStringSync());
          await File(arguments['pdfPath']!).writeAsString('%PDF-fake');
          return null;
        });
  });

  tearDown(() async {
    debugSystemWebViewPrints = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel(webViewPdfChannel), null);
    if (lib.existsSync()) await lib.delete(recursive: true);
  });

  test('the UI isolate prints every page the conversion asks for', () async {
    final export = await ConvertExport.start(
      ConvertRequest(
        root: lib.path,
        dir: p.join(lib.path, 'Notes'),
        format: ExportFormat.pdf,
        language: 'en',
        destination: const ConvertBeside(),
      ),
    );
    final result = await export.done;
    expect(result.end, ConvertEnd.finished);
    expect(result.failures, isEmpty);
    expect(
      File(p.join(lib.path, 'Notes', 'a.pdf')).readAsStringSync(),
      '%PDF-fake',
    );
    expect(
      File(p.join(lib.path, 'Notes', 'sub', 'b.pdf')).existsSync(),
      isTrue,
    );
    expect(printed, hasLength(2));
    expect(printed.join(), allOf(contains('alpha'), contains('beta')));
  });

  test('a stop tells the platform print to stop', () async {
    final export = await ConvertExport.start(
      ConvertRequest(
        root: lib.path,
        dir: p.join(lib.path, 'Notes'),
        format: ExportFormat.pdf,
        language: 'en',
        destination: const ConvertBeside(),
      ),
    );
    await export.cancel();
    await export.done;
    expect(cancels, 1);
  });
}
