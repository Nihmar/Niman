import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/ui/note_editor_options.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:path/path.dart' as p;

/// External-change reloads (home-screen widget toggles edit the note in
/// a background isolate): the shell bumps `reloadToken` when the
/// already-open note may have changed on disk, and the view re-reads
/// the file only when its buffer is clean.
Widget _app(NoteView view) => MaterialApp(home: Scaffold(body: view));

NoteView _view({
  required String path,
  required Future<String> Function(String) readNote,
  Future<void> Function(String, String)? writeNote,
  int reloadToken = 0,
}) => NoteView(
  path: path,
  options: const NoteEditorOptions(
    showLineNumbers: true,
    autofocusEditor: false,
  ),
  services: NoteServices(readNote: readNote, writeNote: writeNote),
  reloadToken: reloadToken,
);

MarkdownSourceViewState _surface(WidgetTester tester) =>
    tester.state<MarkdownSourceViewState>(find.byType(MarkdownSourceView));

String _editorText(WidgetTester tester) => _surface(tester).widget.buffer.text;

void main() {
  // The gate in front of the read (docs/records/huge-notes.md item 4): a watcher
  // reports that something happened to a path, and a reload asks the file
  // what it looks like before it reads it. These two use a real file, since
  // the read they are about is the real one — `readNote` is null and the view
  // reads through the same path production does.
  group('NoteView reload gate', () {
    late Directory dir;
    late String path;

    setUp(() async {
      dir = await Directory.current.createTemp('niman_reload_');
      path = p.join(dir.path, 'note.md');
    });

    tearDown(() => dir.delete(recursive: true));

    testWidgets('a bump with the file untouched does not read it again', (
      tester,
    ) async {
      File(path).writeAsStringSync('one two three');
      await tester.pumpWidget(
        _app(
          NoteView(
            path: path,
            options: const NoteEditorOptions(
              showLineNumbers: false,
              autofocusEditor: false,
            ),
          ),
        ),
      );
      // The real read is an isolate: give it its turn.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();
      await tester.pump();
      expect(find.byType(MarkdownSourceView), findsOneWidget);
      final buffer = tester
          .state<MarkdownSourceViewState>(find.byType(MarkdownSourceView))
          .widget
          .buffer;
      expect(buffer.text, 'one two three');
      // The test's own edit: what is on screen is not what is on disk, and a
      // reload that actually read would replace it.
      final at = buffer.length;
      buffer.insert(at, ' AND MORE');
      await tester.pump();

      await tester.pumpWidget(
        _app(
          NoteView(
            path: path,
            options: const NoteEditorOptions(
              showLineNumbers: false,
              autofocusEditor: false,
            ),
            reloadToken: 1,
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      expect(
        buffer.text,
        'one two three AND MORE',
        reason: 'the file did not change, so nothing was read',
      );
    });

    testWidgets('a change adopted is not read again by the next bump (#1060)', (
      tester,
    ) async {
      File(path).writeAsStringSync('one two three');
      Widget app({int token = 0}) => _app(
        NoteView(
          path: path,
          options: const NoteEditorOptions(
            showLineNumbers: false,
            autofocusEditor: false,
          ),
          reloadToken: token,
        ),
      );
      // The reload asks the file system, then reads: two real waits.
      Future<void> settle() async {
        for (var turn = 0; turn < 2; turn++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 300)),
          );
          await tester.pump();
        }
      }

      await tester.pumpWidget(app());
      await settle();
      await tester.pump();

      File(path).writeAsStringSync('changed on disk, and longer');
      await tester.pumpWidget(app(token: 1));
      await settle();
      final buffer = tester
          .state<MarkdownSourceViewState>(find.byType(MarkdownSourceView))
          .widget
          .buffer;
      expect(buffer.text, 'changed on disk, and longer');

      // The file is as the pane has it. The test's own edit stands in for
      // "a read here would replace the pane": if the next bump reads the file
      // again, it puts the disk's text back over it.
      buffer.insert(buffer.length, ' AND MORE');
      await tester.pumpWidget(app(token: 2));
      await settle();
      expect(
        buffer.text,
        'changed on disk, and longer AND MORE',
        reason: 'the adopted file was stamped, so nothing was read',
      );
    });

    testWidgets('a bump after the file changed adopts it', (tester) async {
      File(path).writeAsStringSync('one two three');
      await tester.pumpWidget(
        _app(
          NoteView(
            path: path,
            options: const NoteEditorOptions(
              showLineNumbers: false,
              autofocusEditor: false,
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();
      await tester.pump();

      // A different size and a new time: what a real external write looks
      // like, and what the gate has to let through.
      File(path).writeAsStringSync('changed on disk, and longer');
      await tester.pumpWidget(
        _app(
          NoteView(
            path: path,
            options: const NoteEditorOptions(
              showLineNumbers: false,
              autofocusEditor: false,
            ),
            reloadToken: 1,
          ),
        ),
      );
      // The reload asks the file system, then reads: two real waits.
      for (var turn = 0; turn < 2; turn++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await tester.pump();
      }
      final buffer = tester
          .state<MarkdownSourceViewState>(find.byType(MarkdownSourceView))
          .widget
          .buffer;
      expect(buffer.text, 'changed on disk, and longer');
    });
  });

  group('NoteView disk changes announced by the tracker (#1042)', () {
    testWidgets('a clean note adopts the file; a note with edits keeps them', (
      tester,
    ) async {
      final tracker = UnsavedTracker();
      var disk = 'Acme plan';
      Widget note(String path) => _app(
        NoteView(
          path: path,
          options: const NoteEditorOptions(
            showLineNumbers: false,
            autofocusEditor: false,
          ),
          services: NoteServices(
            unsavedTracker: tracker,
            readNote: (_) async => disk,
            writeNote: (_, _) async {},
          ),
        ),
      );
      await tester.pumpWidget(note('/notes/a.md'));
      await tester.pump();
      expect(_editorText(tester), 'Acme plan');

      disk = 'Globex plan';
      tracker.notifyDiskChanged(const {});
      await tester.pump();
      await tester.pump();
      expect(_editorText(tester), 'Globex plan');

      // Another file's change is not this note's business.
      disk = 'something else';
      tracker.notifyDiskChanged({'/notes/other.md'});
      await tester.pump();
      await tester.pump();
      expect(_editorText(tester), 'Globex plan');

      // A note with edits keeps them where the file changed the same words.
      _surface(tester).replaceText(0, 6, 'typed');
      tracker.notifyDiskChanged({'/notes/a.md'});
      await tester.pump();
      await tester.pump();
      expect(_editorText(tester), 'typed plan');
      await tester.pump(const Duration(seconds: 2));
    });
  });

  group('NoteView reloadToken', () {
    testWidgets('a token bump re-reads the file when clean', (tester) async {
      var disk = '- [ ] one';
      final writes = <String>[];
      await tester.pumpWidget(
        _app(
          _view(
            path: '/notes/a.md',
            readNote: (_) async => disk,
            writeNote: (_, c) async => writes.add(c),
          ),
        ),
      );
      await tester.pump();
      expect(_editorText(tester), '- [ ] one');

      // A widget toggle flips the box on disk; the shell reopens the
      // already-open note, bumping the token.
      disk = '- [x] one';
      await tester.pumpWidget(
        _app(
          _view(
            path: '/notes/a.md',
            readNote: (_) async => disk,
            writeNote: (_, c) async => writes.add(c),
            reloadToken: 1,
          ),
        ),
      );
      await tester.pump();
      expect(_editorText(tester), '- [x] one');
      // The adopted disk text is clean: no save of identical content.
      await tester.pump(const Duration(milliseconds: 600));
      expect(writes, isEmpty);
    });

    testWidgets('an edit after a reload that added lines is counted', (
      tester,
    ) async {
      // A reload replaced the text and left the word count on the note it
      // had been: one line, where the disk now had two, and the first edit
      // on the second threw a RangeError (crash reports, 2026-09-24).
      var disk = 'one line';
      Future<void> write(String _, String _) async {}
      await tester.pumpWidget(
        _app(
          _view(
            path: '/notes/a.md',
            readNote: (_) async => disk,
            writeNote: write,
          ),
        ),
      );
      await tester.pump();

      disk = 'one line\ntwo words';
      await tester.pumpWidget(
        _app(
          _view(
            path: '/notes/a.md',
            readNote: (_) async => disk,
            writeNote: write,
            reloadToken: 1,
          ),
        ),
      );
      await tester.pump();
      expect(_editorText(tester), 'one line\ntwo words');

      _surface(tester).replaceText(18, 18, ' more');
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('5 words'), findsOneWidget);
    });

    testWidgets('unsaved edits stay, and so does the change on the disk', (
      tester,
    ) async {
      var disk = '- [ ] one';
      final writes = <String>[];
      await tester.pumpWidget(
        _app(
          _view(
            path: '/notes/a.md',
            readNote: (_) async => disk,
            writeNote: (_, c) async => writes.add(c),
          ),
        ),
      );
      await tester.pump();
      _surface(tester).replaceText(9, 9, ' (typed)');
      await tester.pump();
      disk = '- [x] one';

      await tester.pumpWidget(
        _app(
          _view(
            path: '/notes/a.md',
            readNote: (_) async => disk,
            writeNote: (_, c) async => writes.add(c),
            reloadToken: 1,
          ),
        ),
      );
      await tester.pump();
      // The user's edit survives; the debounced save persists both.
      expect(_editorText(tester), '- [x] one (typed)');
      await tester.pump(const Duration(milliseconds: 600));
      expect(writes, ['- [x] one (typed)']);
    });

    testWidgets('identical content is a no-op', (tester) async {
      var reads = 0;
      await tester.pumpWidget(
        _app(
          _view(
            path: '/notes/a.md',
            readNote: (_) async {
              reads++;
              return 'same';
            },
          ),
        ),
      );
      await tester.pump();
      expect(_editorText(tester), 'same');

      await tester.pumpWidget(
        _app(
          _view(
            path: '/notes/a.md',
            readNote: (_) async {
              reads++;
              return 'same';
            },
            reloadToken: 1,
          ),
        ),
      );
      await tester.pump();
      expect(reads, 2);
      expect(_editorText(tester), 'same');
      expect(find.text('Saved'), findsOneWidget);
    });
  });
}
