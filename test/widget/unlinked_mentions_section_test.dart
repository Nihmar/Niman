// #1461: the unlinked mentions under "Links to this note": closed until
// opened, each row with the line it names the note on and "Link it".
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/links/unlinked_mention_reader.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/unlinked_mentions_section.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_link_source.dart';

void main() {
  late FakeLibrarySession session;
  late FakeLinkSource links;
  final opened = <String>[];
  var flushed = 0;
  var rewritten = 0;

  setUp(() {
    session = FakeLibrarySession();
    links = FakeLinkSource()
      ..linkTargets['Celestia.md'] = 'Celestia'
      ..unlinked['Celestia.md'] = const UnlinkedMentions(
        names: ['Celestia'],
        items: [
          UnlinkedMention(path: 'Names.md', context: 'We went to Celestia.'),
        ],
      );
    opened.clear();
    flushed = 0;
    rewritten = 0;
  });

  Future<void> pump(WidgetTester tester) async {
    await tester.runAsync(() async {
      await session.open('/lib', create: true);
      await session.seedFile('Names.md', content: 'We went to Celestia.\n');
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: UnlinkedMentionsSection(
            source: links,
            path: 'Celestia.md',
            onOpenNote: opened.add,
            ops: session.ops,
            saveOpen: () async => flushed++,
            onRewritten: () => rewritten++,
          ),
        ),
      ),
    );
  }

  testWidgets('closed until it is opened, then lists the notes', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text(AppStrings.unlinkedMentionsTitle), findsOneWidget);
    expect(find.text('We went to Celestia.'), findsNothing);

    await tester.tap(find.byKey(const Key('unlinked-mentions-header')));
    await tester.pumpAndSettle();
    expect(find.text('We went to Celestia.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('unlinked-mention-Names.md')));
    expect(opened, ['Names.md']);
  });

  testWidgets('a note that nothing names says so', (tester) async {
    links.unlinked.clear();
    await pump(tester);
    await tester.tap(find.byKey(const Key('unlinked-mentions-header')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('unlinked-mentions-empty')), findsOneWidget);
  });

  testWidgets('Link it writes the link through the session and drops the row', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('unlinked-mentions-header')));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('unlinked-mention-link-Names.md')));
      // An isolate answers in real time: wait for the write to be told.
      for (var i = 0; i < 100 && rewritten == 0; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    });
    await tester.pumpAndSettle();
    expect(session.rewrites.single, ['Names.md']);
    expect(await session.readNote('Names.md'), 'We went to [[Celestia]].\n');
    expect(flushed, 1);
    expect(rewritten, 1);
    expect(find.text('We went to Celestia.'), findsNothing);
  });
}
