// The state diagram's draft (#1585): a flowchart's, whose steps are states.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/diagram_signature.dart';
import 'package:niman/src/diagrams/builder/draft_issue.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/draft_reader.dart';
import 'package:niman/src/diagrams/builder/draft_targets.dart';
import 'package:niman/src/diagrams/builder/draft_writer.dart';
import 'package:niman/src/diagrams/builder/flowchart_colours.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_groups.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/diagrams/diagram_drawing.dart';
import 'package:niman/src/diagrams/diagram_style.dart';
import 'package:niman/src/diagrams/flowchart_layout.dart';
import 'package:niman/src/diagrams/state_parser.dart';

import 'diagram_builder_support.dart';

FlowchartDraft _ok(String body) {
  final read = readDraft(body);
  if (read is! DraftOk) fail('refused: $read\n$body');
  return read.draft as FlowchartDraft;
}

DraftUnsupported _refused(String body) {
  final read = readDraft(body);
  if (read is! DraftUnsupported) fail('accepted: $body');
  return read;
}

String _body(String lines) => 'stateDiagram-v2\n$lines';

const String _full = '''
stateDiagram-v2
  direction LR
  %% the whole of it
  classDef hot fill:#f00
  [*] --> Idle
  Idle --> Working : start
  state "At work" as Working {
    direction TB
    [*] --> Reading
    Reading --> Writing
    Writing --> [*]
  }
  state Ready <<choice>>
  Working --> Ready
  Ready --> Idle : again
  Ready --> [*]
  note left of Idle : waits for you''';

void main() {
  FlowchartDraft full() => _ok(_full);

  test('is read as written, and draws the same written again', () {
    final draft = full();
    expect(draft.isState, isTrue);
    expect(draft.direction, FlowchartDirection.right);
    expect(draft.kept, ['%% the whole of it', 'classDef hot fill:#f00']);
    expect(
      [for (final step in draft.steps) (step.shownLabel, step.shape.name)],
      containsAll([
        ('Idle', 'rounded'),
        ('Reading', 'rounded'),
        ('Ready', 'choice'),
        ('waits for you', 'note'),
      ]),
    );
    expect(draft.steps.where((s) => s.shape == StepShape.start), hasLength(2));
    expect(draft.steps.where((s) => s.shape == StepShape.end), hasLength(2));
    final group = draft.groups.single;
    expect((group.id, group.title), ('Working', 'At work'));
    expect(group.direction, FlowchartDirection.down);
    // As written, and not to the state it is drawn to.
    expect(
      draft.arrows.any((a) => a.from == 'Idle' && a.to == 'Working'),
      isTrue,
    );
    final note = draft.steps.last;
    expect((note.noteOn, note.isLeft), ('Idle', true));

    final text = writeDraft(draft);
    expect(bodySignature(text), bodySignature(_full));
    expect(writeDraft(_ok(text)), text);
  });

  test('the ways of writing a state are one', () {
    final draft = _ok(
      _body(
        's1 : the first\ns1 : line two\nstate "Second" as s2\n'
        's1 --> s2\nstate s3\nstate f <<fork>>\nstate j <<join>>\n'
        'note right of s1\n  one\n  two\nend note',
      ),
    );
    expect(
      [for (final s in draft.steps) (s.label, s.shape.name)],
      [
        ('the first<br/>line two', 'rounded'),
        ('Second', 'rounded'),
        ('s3', 'rounded'),
        ('', 'fork'),
        ('', 'join'),
        ('one<br/>two', 'note'),
      ],
    );
    expect(writeDraft(_ok(writeDraft(draft))), writeDraft(draft));
  });

  group('text comes back as typed', () {
    for (final text in nastyPieces) {
      test(text.codeUnits.join(' '), () {
        final draft = full();
        final idle = draft
            .updateStep('Idle', label: 'a$text')
            .renameGroup('Working', '${text}b')
            .updateArrow(1, draft.arrows[1].copyWith(label: '$text b'));
        final note = idle.updateStep(idle.steps.last.id, label: text);
        final again = _ok(writeDraft(note));
        String html(String? s) => s!.replaceAll(RegExp(r'\r\n|\r|\n'), '<br/>');
        expect(again.step('Idle')!.label, html('a$text'));
        expect(again.group('Working')!.title, html('${text}b'));
        expect(again.arrows[1].label, html('$text b'));
        expect(again.steps.last.label, text == ' ' ? '' : html(text));
      });
    }
  });

  test('what it does not hold is refused at its line', () {
    DraftIssue issue(String lines) => _refused(_body(lines)).issue;
    expect(issue('A --> B:::hot'), DraftIssue.styling);
    expect(issue('state A {\nB\n--\nC\n}'), isA<DraftIssue>());
    expect(_refused(_body('state A {\nB --> C\n--\nD --> E\n}')).line, 4);
    expect(issue('A --> B\naccDescr {\nx\n}'), DraftIssue.metadata);
    expect(issue('a-b;c --> B'), DraftIssue.identifier);
  });

  test('a start and an end are one in each group', () {
    var draft = _ok(_body('A --> B\nstate G {\n  C --> D\n}'));
    expect(draft.terminalFor('A', isEnd: false), 'A');
    draft = draft.addTerminal('A', isEnd: false);
    expect(draft.terminalFor('B', isEnd: false), isNull);
    expect(draft.terminalFor('C', isEnd: false), 'C');
    draft = draft.addTerminal('D', isEnd: true);
    final text = writeDraft(draft);
    expect(text, contains('[*] --> A'));
    expect(text, contains('    D --> [*]'));
    // Nothing leaves an end, and what a group's end is reached from is in it.
    final end = draft.steps.firstWhere((s) => s.shape == StepShape.end).id;
    expect(draft.arrowStarts, isNot(contains(end)));
    expect(draft.canJoin('C', end), isTrue);
    expect(draft.canJoin('A', end), isFalse);
    // A start with no arrow is nowhere to be written.
    final start = draft.arrows.indexWhere((a) => a.to == 'A');
    expect(
      draft.removeArrow(start).steps.where((s) => s.shape == StepShape.start),
      isEmpty,
    );
  });

  test('a note goes with its state', () {
    final draft = _ok(_body('A --> B\nstate G {\n  C --> D\n}')).addNote('A');
    final note = draft.steps.last.id;
    final moved = draft
        .updateStep(note, label: 'hello')
        .withStepIn('A', 'G')
        .withNoteSide(note, isLeft: true);
    expect(moved.step(note)!.group, 'G');
    expect(writeDraft(moved), contains('    note left of A : hello'));
    expect(moved.removeStep('A').step(note), isNull);
    // And on a group, with it.
    final on = draft.addNote('G');
    expect(on.removeGroup('G').steps.where((s) => s.noteOn == 'G'), isEmpty);
    expect(on.removeGroup('G').arrows, hasLength(2));
  });

  test('a new state is after the one selected, in its group', () {
    final draft = full().addStepAfter('Reading', label: 'Thinking');
    final added = draft.steps.firstWhere((s) => s.label == 'Thinking');
    expect(added.group, 'Working');
    expect(draft.arrows, hasLength(full().arrows.length + 1));
    expect(writeDraft(_ok(writeDraft(draft))), writeDraft(draft));
  });

  test('a shape with no text drops the one it had', () {
    final draft = full().updateStep('Idle', shape: StepShape.fork);
    expect(draft.step('Idle')!.label, isEmpty);
    expect(writeDraft(draft), contains('state Idle <<fork>>'));
  });

  test('every part is where it is drawn', () {
    final draft = full();
    final layout = layoutFlowchart(
      parseStateDiagram(writeDraft(draft)),
      const DiagramStyle(),
    );
    final parts = {
      for (final target in draftTargets(draft, FlowDrawing(layout)))
        target.part,
    };
    expect(parts, {
      for (final step in draft.steps) DraftBox(step.id),
      for (final group in draft.groups) DraftBox(group.id),
      for (var i = 0; i < draft.arrows.length; i++) DraftRow(i),
    });
  });

  test('every edit leaves a diagram that is read back', () {
    final random = Random(1585);
    var now = full();
    for (var i = 0; i < 4000; i++) {
      final ids = [for (final step in now.steps) step.id];
      final groups = [for (final group in now.groups) group.id];
      final before = now;
      final op = random.nextInt(20);
      final any = [...ids, ...groups];
      final what = any.isEmpty ? null : pick(random, any);
      final step = ids.isEmpty ? null : pick(random, ids);
      final group = groups.isEmpty ? null : pick(random, groups);
      final arrow = now.arrows.isEmpty
          ? null
          : random.nextInt(now.arrows.length);
      bool isState(String id) =>
          StepShape.ofState.contains(now.step(id)!.shape) ||
          now.step(id)!.shape == StepShape.join;
      switch (op) {
        case 0:
          now = now.addStep(
            label: nastyText(random),
            group: pick(random, [null, ...groups]),
          );
        case 1 when now.arrowStarts.isNotEmpty:
          now = now.addStepAfter(pick(random, now.arrowStarts));
        case 2 when step != null && now.hasText(now.step(step)!):
          now = now.updateStep(step, label: nastyText(random));
        case 3 when step != null && isState(step):
          now = now.updateStep(step, shape: pick(random, StepShape.ofState));
        case 4 || 5 when step != null:
          now = now.removeStep(step);
        case 6 when step != null:
          now = now.moveStep(
            random.nextInt(ids.length),
            random.nextInt(ids.length),
          );
        case 7 || 8 || 9 when now.arrowStarts.isNotEmpty:
          final from = pick(random, now.arrowStarts);
          final to = pick(random, now.arrowEnds);
          if (now.canJoin(from, to)) {
            now = now.addArrow(
              ArrowDraft(from: from, to: to, label: nastyText(random)),
            );
            expect(now.arrows, hasLength(before.arrows.length + 1));
          }
        case 10 when arrow != null:
          now = now.removeArrow(arrow);
        case 11 when arrow != null:
          now = now.moveArrow(arrow, random.nextInt(now.arrows.length));
        case 12 when groups.length < 6:
          now = now.addGroup(
            title: nastyText(random),
            parent: pick(random, [null, ...groups]),
          );
        case 13 || 14 when step != null && isState(step):
          now = now.withStepIn(step, pick(random, [null, ...groups]));
        case 15 when group != null:
          final to = pick(random, [null, ...groups]);
          if (!now.groupsIn(group).contains(to)) {
            now = now.withGroupIn(group, to);
          }
        case 16 when group != null:
          now = random.nextBool()
              ? now.removeGroup(group)
              : now.runGroup(
                  group,
                  pick(random, [null, ...FlowchartDirection.values]),
                );
        case 17 when what != null:
          final isEnd = random.nextBool();
          if (now.terminalFor(what, isEnd: isEnd) case final at?) {
            now = now.addTerminal(at, isEnd: isEnd);
            expect(now.arrows, hasLength(before.arrows.length + 1));
          }
        case 18 when group != null || (step != null && isState(step)):
          final on = group ?? step!;
          now = now.addNote(on);
          expect(now.steps, hasLength(before.steps.length + 1));
        case 19 when step != null && isState(step):
          now = now.duplicateStep(step);
          expect(now.steps, hasLength(before.steps.length + 1));
        case _:
      }
      // It stays small enough to be read by eye when it fails.
      while (now.steps.length > 14) {
        now = now.removeStep(now.steps[random.nextInt(now.steps.length)].id);
      }
      for (final arrow in now.arrows) {
        if (now.canJoin(arrow.from, arrow.to)) continue;
        fail('edit $op leaves $arrow\n${writeDraft(before)}');
      }
      final text = writeDraft(now);
      final read = readDraft(text);
      if (read is! DraftOk) {
        fail('edit $op refused: $read\n${writeDraft(before)}\n->\n$text');
      }
      final again = read.draft as FlowchartDraft;
      expect(writeDraft(again), text, reason: 'edit $op');
      expect(again.steps, hasLength(now.steps.length), reason: text);
      expect(again.arrows, hasLength(now.arrows.length), reason: text);
    }
  });
}
