// A heading renamed in a note that was edited and closed: the question about
// the links to it, put once, at the moment the note is left (#1460).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/library/heading_link_rewrites.dart';
import 'package:niman/src/library/note_rewrites.dart';
import 'package:niman/src/ui/heading_rename_offers.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';

void main() {
  late FakeLibrarySession session;
  late HeadingRenameOffers offers;
  late BuildContext appContext;
  var applied = 0;
  var rewritten = 0;
  var flushed = 0;

  HeadingLinkPlan plan() => HeadingLinkPlan(
    renames: const [(index: 0, from: 'Old', to: 'New')],
    paths: const ['b.md', 'c.md'],
    apply: ({flushOpen, onProgress}) async {
      applied++;
      await flushOpen?.call();
      return const RewriteReport(changed: 2, failed: []);
    },
  );

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              appContext = context;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      await session.open('/lib', create: true);
      await session.seedFile('a.md', content: '# Old\n');
    });
    offers = HeadingRenameOffers(
      controller: session,
      saveOpen: () async => flushed++,
      onRewritten: () => rewritten++,
      context: () => appContext,
      mounted: () => true,
    );
  }

  /// Lets the isolate and the file reads the offers make run.
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    await tester.pumpAndSettle();
  }

  setUp(() {
    session = FakeLibrarySession();
    applied = 0;
    rewritten = 0;
    flushed = 0;
  });

  testWidgets('a renamed heading is offered once the note is closed', (
    tester,
  ) async {
    await pumpApp(tester);
    session.headingLinkPlan = plan();
    offers.loaded('a.md', 6);
    await settle(tester);
    await tester.runAsync(() => session.saveNote('a.md', '# New\n'));
    // Typing and saving does not ask.
    expect(session.headingPlans, isEmpty);

    offers.closed('a.md');
    await settle(tester);
    expect(session.headingPlans, ['a.md']);
    expect(
      find.text(AppStrings.headingLinksOffer('Old', 'New', 2)),
      findsOneWidget,
    );
    expect(applied, 0, reason: 'nothing is written unasked');

    await tester.tap(find.text(AppStrings.headingLinksUpdate));
    await settle(tester);
    expect(applied, 1);
    expect(flushed, 1);
    expect(rewritten, 1);
    expect(find.text(AppStrings.headingLinksDone(2)), findsOneWidget);
  });

  testWidgets('a note that was not loaded, or is closed twice, asks nothing', (
    tester,
  ) async {
    await pumpApp(tester);
    session.headingLinkPlan = plan();
    offers.closed('a.md');
    await settle(tester);
    expect(session.headingPlans, isEmpty);

    offers.loaded('a.md', 6);
    await settle(tester);
    offers.closed('a.md');
    await settle(tester);
    offers.closed('a.md');
    await settle(tester);
    expect(session.headingPlans, ['a.md']);
  });

  testWidgets('a note too long to follow is not read', (tester) async {
    await pumpApp(tester);
    session.headingLinkPlan = plan();
    offers.loaded('a.md', HeadingRenameOffers.lengthLimit + 1);
    await settle(tester);
    offers.closed('a.md');
    await settle(tester);
    expect(session.headingPlans, isEmpty);
  });

  testWidgets('a note that is no Markdown is none', (tester) async {
    await pumpApp(tester);
    session.headingLinkPlan = plan();
    offers.loaded('pic.png', 10);
    await settle(tester);
    offers.closed('pic.png');
    await settle(tester);
    expect(session.headingPlans, isEmpty);
  });
}
