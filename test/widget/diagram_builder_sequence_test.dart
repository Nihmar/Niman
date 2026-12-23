// The sequence builder (#1415): participants as chips, messages and notes in
// order, and what adding, reordering and removing does.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/draft_reader.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_participant_draft.dart';
import 'package:niman/src/editor/diagram_kind.dart';
import 'package:niman/src/ui/diagram_builder/add_button.dart';

import 'diagram_builder_harness.dart';

Finder _key(String key) => find.byKey(Key(key));

SequenceDraft _written(WidgetTester tester) =>
    (readDraft(mermaidText(tester)) as DraftOk).draft as SequenceDraft;

Future<void> _pick(WidgetTester tester, String field, String text) async {
  await tester.tap(_key(field));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('it starts from the starter: two participants, two messages', (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.sequence);
    expect(find.text('New sequence diagram'), findsOne);
    expect(_key('participant-chip-Alice'), findsOne);
    expect(_key('participant-chip-Bob'), findsOne);
    expect(_key('msg-text-0'), findsOne);
    expect(_key('msg-text-1'), findsOne);
    expect(_written(tester).items.length, 2);
  });

  testWidgets('a participant is selected, renamed and made an actor', (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.sequence);
    expect(_key('participant-name'), findsNothing);
    await tester.tap(_key('participant-chip-Bob'));
    await tester.pumpAndSettle();
    await tester.enterText(_key('participant-name'), 'Robert');
    await tester.tap(find.text('Actor'));
    await tester.pumpAndSettle();
    final bob = _written(tester).participant('Bob')!;
    expect(bob.label, 'Robert');
    expect(bob.kind, ParticipantKind.actor);
    expect(find.text('Robert'), findsWidgets);
  });

  testWidgets('a participant is added and moved along', (tester) async {
    await openBuilder(tester, DiagramKind.sequence);
    await tester.tap(_key('participant-add'));
    await tester.pumpAndSettle();
    expect(_written(tester).participants.map((p) => p.id), [
      'Alice',
      'Bob',
      'A',
    ]);
    await tester.tap(_key('participant-left'));
    await tester.pumpAndSettle();
    expect(_written(tester).participants.map((p) => p.id), [
      'Alice',
      'A',
      'Bob',
    ]);
    await tester.tap(_key('participant-right'));
    await tester.pumpAndSettle();
    expect(_written(tester).participants.last.id, 'A');
  });

  testWidgets('removing a participant says what goes with it', (tester) async {
    await openBuilder(tester, DiagramKind.sequence);
    await tester.tap(_key('participant-chip-Bob'));
    await tester.pumpAndSettle();
    await tester.tap(_key('participant-remove'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Removing it also removes the messages and notes that name it: 2.',
      ),
      findsOne,
    );
    await tester.tap(_key('builder-confirm'));
    await tester.pumpAndSettle();
    final draft = _written(tester);
    expect(draft.participants.map((p) => p.id), ['Alice']);
    expect(draft.items, isEmpty);
    expect(find.text('No messages yet.'), findsOne);
    // Nothing to reply to.
    expect(
      tester.widget<AddButton>(_key('sequence-add-reply')).onPressed,
      isNull,
    );
  });

  testWidgets('Reply answers the last message, Message and Note go on from '
      'it', (tester) async {
    await openBuilder(tester, DiagramKind.sequence);
    await tester.tap(_key('sequence-add-reply'));
    await tester.pumpAndSettle();
    var items = _written(tester).items;
    expect(items.length, 3);
    expect(
      items.last,
      const MessageDraft(from: 'Alice', to: 'Bob', kind: MessageKind.reply),
    );
    await tester.tap(_key('sequence-add-message'));
    await tester.pumpAndSettle();
    await tester.tap(_key('sequence-add-note'));
    await tester.pumpAndSettle();
    items = _written(tester).items;
    expect(items.length, 5);
    expect(items[3], isA<MessageDraft>());
    expect(
      items[4],
      const NoteDraft(placement: NotePlacement.over, participants: ['Bob']),
    );
    // The row added last has its text ready.
    expect(
      tester.widget<TextField>(_key('note-text-4')).focusNode!.hasFocus,
      isTrue,
    );
  });

  testWidgets('a message is edited: its text, its arrow, its ends', (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.sequence);
    await tester.enterText(_key('msg-text-0'), 'Hi there');
    await tester.tap(_key('msg-kind-0'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dashed line'));
    await tester.pumpAndSettle();
    await _pick(tester, 'msg-to-0-Bob', 'Alice');
    final first = _written(tester).items.first as MessageDraft;
    expect(first.text, 'Hi there');
    expect(first.kind, MessageKind.dashedLine);
    expect(first.to, 'Alice');
    expect(first.from, 'Alice');
  });

  testWidgets('a note is placed, across two participants', (tester) async {
    await openBuilder(tester, DiagramKind.sequence);
    await tester.tap(_key('sequence-add-note'));
    await tester.pumpAndSettle();
    await tester.enterText(_key('note-text-2'), 'Careful');
    await _pick(tester, 'note-second-2-null', 'Bob');
    var note = _written(tester).items.last as NoteDraft;
    expect(note.text, 'Careful');
    expect(note.participants.length, 2);
    await _pick(tester, 'note-placement-2-NotePlacement.over', 'Left of');
    note = _written(tester).items.last as NoteDraft;
    expect(note.placement, NotePlacement.leftOf);
    expect(note.participants.length, 1);
  });

  testWidgets('a message is dragged above the other, text and all', (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.sequence);
    await tester.timedDrag(
      find.byType(ReorderableDragStartListener).first,
      const Offset(0, 260),
      const Duration(milliseconds: 500),
    );
    await tester.pumpAndSettle();
    expect((_written(tester).items.first as MessageDraft).text, 'Hi!');
    expect(
      tester.widget<TextField>(_key('msg-text-0')).controller!.text,
      'Hi!',
    );
  });

  testWidgets('on a phone the rows fit and the page scrolls to the end', (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.sequence, size: phoneSize);
    await showList(tester);
    expect(find.byType(Scaffold), findsWidgets);
    for (var i = 0; i < 6; i++) {
      await tester.tap(_key('sequence-add-message'));
      await tester.pumpAndSettle();
    }
    expect(_key('msg-text-7'), findsOne);
  });
}
