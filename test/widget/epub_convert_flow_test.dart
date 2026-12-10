// What a conversion does when it ends (#1138): the new folder is shown and
// its note opened without the library being walked again, and only when the
// library it wrote into is still the one open.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/epub_convert_job.dart';
import 'package:niman/src/ui/epub_convert_flow.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';

const EpubConverted _folder = (
  made: 'Books/Dune',
  open: 'Books/Dune/index.md',
  notes: 12,
  pictures: 2,
  inAttachments: false,
);

void main() {
  late FakeLibrarySession session;
  late List<String> revealed;
  late List<String> opened;

  // Built inside the test, in the zone it runs in: the fake's streams and
  // notifiers belong to it.
  Future<void> openLibrary() async {
    session = FakeLibrarySession();
    revealed = [];
    opened = [];
    await session.open('/library', create: true);
  }

  /// The conversion of a share ends with [result] (or fails with [error]),
  /// [meanwhile] having happened to the screen or the library by then.
  Future<void> ends(
    WidgetTester tester, {
    EpubConverted? result,
    Object? error,
    Future<void> Function()? meanwhile,
  }) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    final done = Completer<EpubConverted>();
    final flow = EpubConvertFlow(
      session: session,
      reveal: revealed.add,
      open: opened.add,
    );
    final settling = flow.settle(
      context,
      done: flow.indexed(done.future, root: '/library', attachments: 'assets'),
      source: '/cache/1-Dune.epub',
      name: 'Dune.epub',
      root: '/library',
      messenger: ScaffoldMessenger.maybeOf(context),
    );
    await meanwhile?.call();
    if (error != null) {
      done.completeError(error);
    } else {
      done.complete(result);
    }
    await settling;
    await tester.pump();
  }

  testWidgets('shows the folder and opens its index, without a rescan', (
    tester,
  ) async {
    await openLibrary();
    await ends(tester, result: _folder);
    expect(revealed, ['Books/Dune']);
    expect(opened, ['Books/Dune/index.md']);
    expect(session.rescans, 0, reason: 'no walk of the whole library');
    expect(
      session.writtenFolders,
      [p.join('/library', 'Books', 'Dune')],
      reason:
          'the folder moved in is told to the index, not left to the '
          'watcher; its pictures are in its own folder, so the '
          "library's attachments folder is not listed again (#1430)",
    );
    expect(find.textContaining('Books/Dune'), findsOneWidget);
  });

  testWidgets('one note is shown by the folder it landed in', (tester) async {
    await openLibrary();
    await ends(
      tester,
      result: (
        made: 'Books/Dune.md',
        open: 'Books/Dune.md',
        notes: 1,
        pictures: 2,
        inAttachments: true,
      ),
    );
    expect(revealed, ['Books']);
    expect(opened, ['Books/Dune.md']);
    expect(session.writtenFiles, [p.join('/library', 'Books', 'Dune.md')]);
    expect(session.writtenFolders, [
      p.join('/library', 'assets'),
    ], reason: 'where its pictures went');
  });

  testWidgets('a note with no picture lists no folder but its own file', (
    tester,
  ) async {
    await openLibrary();
    await ends(
      tester,
      result: (
        made: 'Books/Dune.md',
        open: 'Books/Dune.md',
        notes: 1,
        pictures: 0,
        inAttachments: false,
      ),
    );
    expect(session.writtenFiles, [p.join('/library', 'Books', 'Dune.md')]);
    expect(session.writtenFolders, isEmpty, reason: 'nothing in assets');
  });

  testWidgets('a library closed meanwhile is not shown, nor does it throw', (
    tester,
  ) async {
    await openLibrary();
    await ends(tester, result: _folder, meanwhile: session.close);
    expect(session.writtenFolders, isEmpty);
    expect(revealed, isEmpty);
    expect(opened, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a library switched meanwhile is not shown in the new one', (
    tester,
  ) async {
    await openLibrary();
    await ends(
      tester,
      result: _folder,
      meanwhile: () => session.switchTo('/other'),
    );
    expect(session.writtenFolders, isEmpty, reason: 'told to no library');
    expect(session.writtenFiles, isEmpty);
    expect(revealed, isEmpty);
    expect(opened, isEmpty);
    expect(session.rescans, 0);
  });

  testWidgets('a screen that is gone shows nothing', (tester) async {
    await openLibrary();
    await ends(
      tester,
      result: _folder,
      // Another screen in its place, under the same app.
      meanwhile: () => tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: Text('elsewhere'))),
      ),
    );
    expect(revealed, isEmpty);
    expect(opened, isEmpty);
  });

  testWidgets('the result is answered only once the index has it', (
    tester,
  ) async {
    await openLibrary();
    final gate = session.wroteGate = Completer<void>();
    final flow = EpubConvertFlow(
      session: session,
      reveal: revealed.add,
      open: opened.add,
    );
    var answered = false;
    unawaited(
      flow
          .indexed(
            Future.value(_folder),
            root: '/library',
            attachments: 'assets',
          )
          .then((_) => answered = true),
    );
    await tester.pump();
    expect(session.writtenFolders, isNotEmpty, reason: 'the index was told');
    expect(answered, isFalse, reason: 'its dialog stays up meanwhile');

    gate.complete();
    await tester.pump();
    expect(answered, isTrue);
  });

  testWidgets('a refused book says so, by the name it came with', (
    tester,
  ) async {
    await openLibrary();
    await ends(tester, error: const EpubRefused(EpubRefusal.notABook, 'no'));
    expect(revealed, isEmpty);
    expect(find.textContaining('Dune.epub'), findsOneWidget);
  });
}
