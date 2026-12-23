import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_rows.dart';
import 'package:niman/src/ui/diagram_builder/add_button.dart';
import 'package:niman/src/ui/diagram_builder/add_menu_button.dart';
import 'package:niman/src/ui/diagram_builder/block_kind_label.dart';
import 'package:niman/src/ui/diagram_builder/builder_action_bar.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/builder_empty.dart';
import 'package:niman/src/ui/diagram_builder/builder_heading.dart';
import 'package:niman/src/ui/diagram_builder/row_keys.dart';
import 'package:niman/src/ui/diagram_builder/row_revealer.dart';
import 'package:niman/src/ui/diagram_builder/selection_action.dart';
import 'package:niman/src/ui/diagram_builder/sequence_actions.dart';
import 'package:niman/src/ui/diagram_builder/sequence_item_row.dart';
import 'package:niman/src/ui/diagram_builder/sequence_participants.dart';
import 'package:niman/src/ui/strings.dart';

/// The sequence builder's form (#1415): the participants, then the
/// messages, notes and blocks in the order they happen.
final class SequenceForm extends StatefulWidget {
  /// A form over [controller]'s sequence.
  const new({required this.controller, super.key});

  /// What is being built.
  final DiagramBuilderController controller;

  @override
  State<SequenceForm> createState() => _SequenceFormState();
}

final class _SequenceFormState extends State<SequenceForm> {
  late final RowKeys _keys = RowKeys(_sequence.items);
  final RowRevealer _rows = RowRevealer();
  int _seenReveal = 0;
  int? _fresh;

  DiagramBuilderController get _controller => widget.controller;

  SequenceDraft get _sequence => widget.controller.draft as SequenceDraft;

  @override
  void initState() {
    super.initState();
    _seenReveal = _controller.revealTick;
    _controller.addListener(_onController);
  }

  @override
  void dispose() {
    _controller.removeListener(_onController);
    _rows.dispose();
    super.dispose();
  }

  void _onController() {
    _keys.follow(_sequence.items);
    final ids = [for (var i = 0; i < _keys.length; i++) _keys[i]];
    _rows.keepOnly(ids);
    if (_controller.revealTick == _seenReveal) return;
    _seenReveal = _controller.revealTick;
    switch (_controller.part) {
      case DraftRow(:final index):
        _rows.reveal(ids, index);
      case DraftBox():
        _rows.revealTop();
      case _:
    }
  }

  /// The message a new row comes after, or the last one where none is
  /// before it.
  MessageDraft? get _lastMessage {
    final items = _sequence.items;
    return items.take(_place).whereType<MessageDraft>().lastOrNull ??
        items.whereType<MessageDraft>().lastOrNull;
  }

  /// Where a new row goes: after the selected one where that is part of a
  /// block, so that it is in the block too, or else at the end.
  int get _place {
    final items = _sequence.items;
    final part = _controller.part;
    if (part is! DraftRow || part.index >= items.length) return items.length;
    final at = part.index;
    final isInside = switch (items[at]) {
      BlockDraft() || SectionDraft() => true,
      _ => depthsOf(items)[at] > 0,
    };
    if (!isInside) return items.length;
    var next = at + 1;
    while (next < items.length && items[next] is KeptLineDraft) {
      next++;
    }
    return next;
  }

  /// Adds [rows], of which the first is then selected.
  void _add(List<SequenceItemDraft> rows, {int? at}) {
    final index = at ?? _place;
    _fresh = index;
    _controller.update(
      _sequence.copyWith(items: [..._sequence.items]..insertAll(index, rows)),
      select: DraftRow(index),
      reveal: true,
    );
  }

  void _addMessage() {
    final people = _sequence.participants;
    final from = _lastMessage?.from ?? people.first.id;
    final to = people.firstWhere(
      (p) => p.id != from,
      orElse: () => people.first,
    );
    _add([MessageDraft(from: from, to: to.id)]);
  }

  void _addReply() {
    final last = _lastMessage;
    if (last == null) return;
    _add([MessageDraft(from: last.to, to: last.from, kind: MessageKind.reply)]);
  }

  String get _target => _lastMessage?.to ?? _sequence.participants.first.id;

  void _addNote() => _add([
    NoteDraft(placement: NotePlacement.over, participants: [_target]),
  ]);

  SelectionAction _blocks({required bool isOn}) => SelectionAction.menu(
    name: 'block',
    label: AppStrings.diagramBuilderBlock,
    icon: const Icon(Icons.add),
    value: isOn ? '' : null,
    choices: [
      for (final kind in BlockKind.values)
        SelectionChoice(
          label: blockKindLabel(kind),
          icon: Icon(blockKindIcon(kind), size: 20),
          onChosen: () => _add([
            BlockDraft(kind: kind, label: newBlockLabel(kind)),
            const BlockEndDraft(),
          ]),
        ),
    ],
  );

  SelectionAction _marks({required bool isOn}) => SelectionAction.menu(
    name: 'more',
    label: AppStrings.diagramBuilderMore,
    icon: const Icon(Icons.more_horiz),
    value: isOn ? '' : null,
    choices: [
      SelectionChoice(
        label: AppStrings.diagramBuilderActivationStart,
        icon: const Icon(Icons.align_vertical_center, size: 20),
        onChosen: () => _add([ActivationDraft(_target, active: true)]),
      ),
      SelectionChoice(
        label: AppStrings.diagramBuilderActivationEnd,
        icon: const Icon(Icons.align_vertical_center, size: 20),
        onChosen: () => _add([ActivationDraft(_target, active: false)]),
      ),
      SelectionChoice(
        label: AppStrings.diagramBuilderNumbering,
        icon: const Icon(Icons.format_list_numbered, size: 20),
        // The first numbers every message; another changes the count.
        onChosen: () => _add([
          const AutonumberDraft(),
        ], at: _sequence.items.any((i) => i is AutonumberDraft) ? null : 0),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) {
      final sequence = _sequence;
      final empty = sequence.participants.isEmpty;
      final fresh = _fresh;
      _fresh = null;
      final depths = depthsOf(sequence.items);
      final blocks = blocksOf(sequence.items);
      final stray = strayDeactivations(sequence.items);
      return Column(
        children: [
          Expanded(
            child: ReorderableListView.builder(
              key: const Key('sequence-items'),
              scrollController: _rows.scroll,
              buildDefaultDragHandles: false,
              padding: const EdgeInsets.only(bottom: 8),
              header: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SequenceParticipants(controller: _controller),
                  BuilderHeading(text: AppStrings.diagramBuilderMessages),
                ],
              ),
              footer: sequence.items.isEmpty
                  ? BuilderEmpty(text: AppStrings.diagramBuilderNoMessages)
                  : null,
              itemCount: sequence.items.length,
              onReorderItem: (from, to) =>
                  _controller.update(_sequence.moveItem(from, to)),
              itemBuilder: (context, index) => SequenceItemRow(
                key: _rows.keyOf(_keys[index]),
                controller: _controller,
                index: index,
                depth: depths[index],
                open: blocks[index]?.open,
                isStray: stray.contains(index),
                autofocus: fresh == index,
              ),
            ),
          ),
          BuilderActionBar(
            children: [
              AddButton(
                key: const Key('sequence-add-message'),
                label: AppStrings.diagramBuilderAddMessage,
                onPressed: empty ? null : _addMessage,
              ),
              AddButton(
                key: const Key('sequence-add-note'),
                label: AppStrings.diagramBuilderAddNote,
                onPressed: empty ? null : _addNote,
              ),
              AddButton(
                key: const Key('sequence-add-reply'),
                label: AppStrings.diagramBuilderReply,
                icon: Icons.reply,
                onPressed: _lastMessage == null ? null : _addReply,
              ),
              AddMenuButton(
                key: const Key('sequence-add-block'),
                action: _blocks(isOn: !empty),
              ),
              AddMenuButton(
                key: const Key('sequence-add-more'),
                icon: Icons.more_horiz,
                isCompact: true,
                action: _marks(isOn: !empty),
              ),
            ],
          ),
        ],
      );
    },
  );
}
