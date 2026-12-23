import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/ui/diagram_builder/add_button.dart';
import 'package:niman/src/ui/diagram_builder/builder_action_bar.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/builder_deletes.dart';
import 'package:niman/src/ui/diagram_builder/builder_empty.dart';
import 'package:niman/src/ui/diagram_builder/builder_heading.dart';
import 'package:niman/src/ui/diagram_builder/row_keys.dart';
import 'package:niman/src/ui/diagram_builder/row_revealer.dart';
import 'package:niman/src/ui/diagram_builder/sequence_message_row.dart';
import 'package:niman/src/ui/diagram_builder/sequence_note_row.dart';
import 'package:niman/src/ui/diagram_builder/sequence_participants.dart';
import 'package:niman/src/ui/strings.dart';

/// The sequence builder's form (#1415): the participants, then the
/// messages and notes in the order they happen.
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

  MessageDraft? get _lastMessage {
    for (final item in _sequence.items.reversed) {
      if (item is MessageDraft) return item;
    }
    return null;
  }

  void _append(SequenceItemDraft item) {
    final index = _sequence.items.length;
    _fresh = index;
    _controller.update(
      _sequence.addItem(item),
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
    _append(MessageDraft(from: from, to: to.id));
  }

  void _addReply() {
    final last = _lastMessage;
    if (last == null) return;
    _append(
      MessageDraft(from: last.to, to: last.from, kind: MessageKind.reply),
    );
  }

  void _addNote() {
    final target = _lastMessage?.to ?? _sequence.participants.first.id;
    _append(NoteDraft(placement: NotePlacement.over, participants: [target]));
  }

  void _edit(int index, SequenceItemDraft item, {bool typing = false}) =>
      _controller.update(
        _sequence.updateItem(index, item),
        typing: typing ? DraftRow(index) : null,
      );

  void _delete(int index) =>
      unawaited(deletePart(context, _controller, DraftRow(index)));

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) {
      final sequence = _sequence;
      final empty = sequence.participants.isEmpty;
      final fresh = _fresh;
      _fresh = null;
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
              itemBuilder: (context, index) => switch (sequence.items[index]) {
                final MessageDraft message => SequenceMessageRow(
                  key: _rows.keyOf(_keys[index]),
                  index: index,
                  message: message,
                  participants: sequence.participants,
                  selected: _controller.part == DraftRow(index),
                  autofocus: fresh == index,
                  onSelect: () => _controller.select(DraftRow(index)),
                  onChanged: (next) => _edit(index, next),
                  onText: (next) => _edit(index, next, typing: true),
                  onDelete: () => _delete(index),
                ),
                final NoteDraft note => SequenceNoteRow(
                  key: _rows.keyOf(_keys[index]),
                  index: index,
                  note: note,
                  participants: sequence.participants,
                  selected: _controller.part == DraftRow(index),
                  autofocus: fresh == index,
                  onSelect: () => _controller.select(DraftRow(index)),
                  onChanged: (next) => _edit(index, next),
                  onText: (next) => _edit(index, next, typing: true),
                  onDelete: () => _delete(index),
                ),
              },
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
            ],
          ),
        ],
      );
    },
  );
}
