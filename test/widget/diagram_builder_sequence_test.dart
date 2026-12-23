// The sequence builder (#1415): participants as chips, messages and notes in
// order, and what adding, reordering and removing does.
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/draft_reader.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_participant_draft.dart';
import 'package:niman/src/editor/diagram_kind.dart';
import 'package:niman/src/ui/diagram_builder/add_button.dart';
import 'package:niman/src/ui/diagram_builder/kept_line_row.dart';
import 'package:niman/src/ui/diagram_builder/row_frame.dart';
import 'package:niman/src/ui/diagram_builder/sequence_message_row.dart';
import 'package:path/path.dart' as p;

import 'diagram_builder_harness.dart';

Finder _key(String key) => find.byKey(Key(key));

SequenceDraft _written(WidgetTester tester) =>
    (readDraft(mermaidText(tester)) as DraftOk).draft as SequenceDraft;

/// Scrolls the rows, down or [up], until [row] is built, then wholly in view.
Future<void> _show(WidgetTester tester, Finder row, {bool up = false}) async {
  await tester.scrollUntilVisible(
    row,
    up ? -120 : 120,
    scrollable: find
        .descendant(
          of: _key('sequence-items'),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.ensureVisible(row);
  await tester.pumpAndSettle();
}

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

  testWidgets('a message has its two names in sight on a narrow phone', (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.sequence, size: const Size(320, 700));
    await showList(tester);
    Finder field(String end) => find.byKey(ValueKey('msg-$end'));
    final from = tester.getRect(field('from-0-Alice'));
    final to = tester.getRect(field('to-0-Bob'));
    expect(to.top, greaterThanOrEqualTo(from.bottom));
    for (final (end, name) in [
      ('from-0-Alice', 'Alice'),
      ('to-0-Bob', 'Bob'),
    ]) {
      final text = tester.renderObject<RenderParagraph>(
        find.descendant(of: field(end), matching: find.text(name)).last,
      );
      expect(
        text.size.width,
        greaterThanOrEqualTo(text.getMaxIntrinsicWidth(double.infinity)),
      );
    }
  });

  group('blocks', () {
    const body =
        'sequenceDiagram\n  A->>B: one\n  alt ok\n    B->>A: two\n  end\n'
        '  A->>B: three';

    testWidgets('are a row to open, one to end, and what is in them set in', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.sequence, body: body);
      final outside = tester.getTopLeft(_key('msg-text-0')).dx;
      await _show(tester, _key('msg-text-2'));
      expect(tester.getTopLeft(_key('msg-text-2')).dx, greaterThan(outside));
      await _show(tester, find.text('End of block: Alternatives (alt)'));
      await _show(tester, _key('block-text-1'), up: true);
      await tester.enterText(_key('block-text-1'), 'fine');
      await _pick(tester, 'block-kind-1', 'In parallel (par)');
      expect(
        _written(tester).items[1],
        const BlockDraft(kind: BlockKind.par, label: 'fine'),
      );
      await chooseFromRow(tester, 'row-menu-1', 'Add a section');
      await tester.enterText(_key('block-text-3'), 'also');
      await tester.pumpAndSettle();
      expect(_written(tester).items[3], const SectionDraft('also'));
      expect(find.text('Section (and)'), findsOne);
      // With two sections it can only be what has them.
      await _show(tester, _key('block-kind-1'), up: true);
      await tester.tap(_key('block-kind-1'));
      await tester.pumpAndSettle();
      expect(find.text('Loop (loop)'), findsNothing);
      expect(find.text('Critical (critical)'), findsOne);
    });

    testWidgets('a new one takes what is added while it is selected', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.sequence);
      await _pick(tester, 'sequence-add-block', 'Loop (loop)');
      await tester.tap(_key('sequence-add-message'));
      await tester.pumpAndSettle();
      final items = _written(tester).items;
      expect(items[2], const BlockDraft(kind: BlockKind.loop));
      expect(items[3], isA<MessageDraft>());
      expect(items[4], const BlockEndDraft());
    });

    testWidgets('a message is put in one, a coloured background too', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.sequence);
      await tester.tap(
        find
            .descendant(
              of: find.byType(SequenceMessageRow).first,
              matching: find.byIcon(Icons.more_vert),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Put in a block'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Shaded background'));
      await tester.pumpAndSettle();
      await _pick(tester, 'block-colour-0', 'Yellow');
      final items = _written(tester).items;
      expect(
        items.first,
        const BlockDraft(kind: BlockKind.rect, label: 'rgb(254, 249, 195)'),
      );
      expect(items[2], const BlockEndDraft());
    });

    testWidgets('one deleted by its end leaves what it held', (tester) async {
      await openBuilder(tester, DiagramKind.sequence, body: body);
      await _show(tester, _key('row-menu-3'));
      await chooseFromRow(tester, 'row-menu-3', 'Delete');
      expect(_written(tester).items, everyElement(isA<MessageDraft>()));
      expect(_written(tester).items, hasLength(3));
    });
  });

  testWidgets('activations are marks and rows, and one astray is said', (
    tester,
  ) async {
    await openBuilder(
      tester,
      DiagramKind.sequence,

      body: 'sequenceDiagram\n  A->>B: one\n  B-->>A: two\n  deactivate B',
    );
    const stray =
        'It was not active here, so other Mermaid apps refuse this diagram.';
    await _show(tester, find.text(stray));
    await tester.drag(_key('sequence-items'), const Offset(0, 2000));
    await tester.pumpAndSettle();
    await tester.tap(
      find
          .descendant(
            of: find.byType(SequenceMessageRow).first,
            matching: find.byIcon(Icons.more_vert),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Activity: No change'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('The receiver becomes active'));
    await tester.pumpAndSettle();
    expect(find.text(stray), findsNothing);
    expect(mermaidText(tester), contains('A->>+B: one'));
    await _show(tester, _key('activation-active-2'));
    expect(find.text(stray), findsNothing);
    await _pick(tester, 'activation-who-2', 'A');
    expect(
      _written(tester).items[2],
      const ActivationDraft('A', active: false),
    );
    await _pick(tester, 'activation-active-2', 'Becomes active');
    expect(_written(tester).items[2], const ActivationDraft('A', active: true));
  });

  testWidgets('the messages are numbered from the top, by what is typed', (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.sequence);
    await _pick(tester, 'sequence-add-more', 'Message numbers');
    expect(_written(tester).items.first, const AutonumberDraft());
    await tester.enterText(_key('numbering-step-0'), '5');
    await tester.pumpAndSettle();
    expect(
      _written(tester).items.first,
      const AutonumberDraft(start: 1, step: 5),
    );
    String text(String name) =>
        tester.widget<TextField>(_key('$name-0')).controller!.text;
    // A start left out is 1, and what is typed is not written over.
    expect(text('numbering-start'), isEmpty);
    await tester.enterText(_key('numbering-start-0'), '05');
    await tester.pumpAndSettle();
    expect(text('numbering-start'), '05');
    expect(
      _written(tester).items.first,
      const AutonumberDraft(start: 5, step: 5),
    );
    await tester.enterText(_key('numbering-start-0'), '');
    await tester.pumpAndSettle();
    expect(text('numbering-start'), isEmpty);
    expect(
      _written(tester).items.first,
      const AutonumberDraft(start: 1, step: 5),
    );
    await tester.enterText(_key('numbering-step-0'), '');
    await tester.enterText(_key('numbering-start-0'), '');
    await tester.pumpAndSettle();
    expect(_written(tester).items.first, const AutonumberDraft());
    await _pick(tester, 'numbering-visible-0', 'Hidden from here');
    expect(_written(tester).items.first, const AutonumberDraft(visible: false));
  });

  testWidgets('a reply added in a block answers the message before it', (
    tester,
  ) async {
    await openBuilder(
      tester,
      DiagramKind.sequence,
      body:
          'sequenceDiagram\n  opt gift\n  A->>B: wrap it\n  end\n'
          '  C->>D: later',
    );
    await tester.tap(_key('msg-text-1'));
    await tester.pumpAndSettle();
    await tester.tap(_key('sequence-add-reply'));
    await tester.pumpAndSettle();
    expect(
      _written(tester).items[2],
      const MessageDraft(from: 'B', to: 'A', kind: MessageKind.reply),
    );
  });

  testWidgets('a row goes up and down from its menu, in and out of a block', (
    tester,
  ) async {
    await openBuilder(
      tester,
      DiagramKind.sequence,
      body: 'sequenceDiagram\n  A->>B: one\n  opt gift\n  A->>B: two\n  end',
    );
    Future<void> move(String field, String way) async {
      final row = find.ancestor(
        of: _key(field),
        matching: find.byType(RowFrame),
      );
      await tester.tap(
        find.descendant(of: row, matching: find.byIcon(Icons.more_vert)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(way));
      await tester.pumpAndSettle();
    }

    List<Type> rows() => [
      for (final item in _written(tester).items) item.runtimeType,
    ];
    await move('msg-text-0', 'Move down');
    expect(rows(), [BlockDraft, MessageDraft, MessageDraft, BlockEndDraft]);
    expect((_written(tester).items[1] as MessageDraft).text, 'one');
    await move('msg-text-1', 'Move up');
    expect(rows(), [MessageDraft, BlockDraft, MessageDraft, BlockEndDraft]);
    // The whole block goes, not its first row.
    await move('block-text-1', 'Move up');
    expect(rows(), [BlockDraft, MessageDraft, BlockEndDraft, MessageDraft]);
    expect((_written(tester).items[3] as MessageDraft).text, 'one');
  });

  testWidgets('a participant is put in a box, titled and coloured', (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.sequence);
    await tester.tap(_key('participant-chip-Bob'));
    await tester.pumpAndSettle();
    await _pick(tester, 'participant-box', 'New box');
    await tester.tap(find.text('Box (Bob)').last);
    await tester.pumpAndSettle();
    await tester.enterText(_key('box-title'), 'Us');
    await tester.pumpAndSettle();
    await _pick(tester, 'box-colour', 'Green');
    var sequence = _written(tester);
    expect(sequence.boxes.single.title, 'Us');
    expect(sequence.boxes.single.colour, 'rgb(220, 252, 231)');
    expect(sequence.participant('Bob')!.box, sequence.boxes.single.id);
    await tester.tap(_key('box-remove'));
    await tester.pumpAndSettle();
    sequence = _written(tester);
    expect(sequence.boxes, isEmpty);
    expect(sequence.participants, hasLength(2));
  });

  testWidgets('lines kept as written are locked rows where they are', (
    tester,
  ) async {
    await openBuilder(
      tester,
      DiagramKind.sequence,

      body:
          'sequenceDiagram\n  title Hello\n  participant A\n  %% him\n'
          '  A->>B: one\n  %% why\n  B->>A: two',
    );
    expect(find.text('title Hello'), findsOne);
    expect(find.text('After: A'), findsOne);
    final why = find.text('%% why');
    await _show(tester, _key('msg-text-2'));
    expect(
      tester.getCenter(why).dy,
      lessThan(tester.getCenter(_key('msg-text-2')).dy),
    );
    await tester.tap(why);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.ancestor(of: why, matching: find.byType(KeptLineRow)),
        matching: find.byIcon(Icons.more_vert),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(_written(tester).keptLines, ['title Hello', '%% him']);
  });

  testWidgets('on a phone nothing of a full sequence runs over, at 200% too', (
    tester,
  ) async {
    final body = File(
      p.join('test', 'fixtures', 'mermaid', 'checkout-sequence.mmd'),
    ).readAsStringSync();
    await openBuilder(
      tester,
      DiagramKind.sequence,
      size: phoneSize,
      textScale: 2,
      body: body,
    );
    await showList(tester);
    expect(tester.takeException(), isNull);
    final list = find
        .descendant(
          of: _key('sequence-items'),
          matching: find.byType(Scrollable),
        )
        .first;
    final position = tester.state<ScrollableState>(list).position;
    while (position.pixels < position.maxScrollExtent) {
      position.jumpTo(min(position.pixels + 300, position.maxScrollExtent));
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
  });
}
