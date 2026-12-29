/// What is done to a card or an arrow through a question or the library
/// (#1610): opening it, naming it, making a note of it.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/ui/note_save_pipeline.dart' show NoteSavePipeline;
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_ask.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_open.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_controller.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_node_words.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_text_chooser.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_text_dialog.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_merges.dart';
import 'package:niman/src/whiteboard/whiteboard_outline.dart';
import 'package:niman/src/whiteboard/whiteboard_twice.dart';
import 'package:path/path.dart' as p;

/// The commands of one open whiteboard that take more than the file.
final class WhiteboardFlows {
  /// Works on [controller], asking through [ask], in the library at [root].
  const new({required this.controller, required this.ask, required this.root});

  /// The whiteboard.
  final WhiteboardController controller;

  /// The questions.
  final WhiteboardAsk ask;

  /// The library's folder, or null outside one.
  final String? Function() root;

  static const _log = AppLogger(name: 'whiteboard');

  /// Opens or edits what is selected, by what it is.
  Future<void> activate() async {
    final scene = controller.scene;
    if (scene == null) return;
    if (controller.selection.arrow case final arrow?) {
      return await labelArrow(arrow);
    }
    final node = scene.nodes[controller.selection.single];
    if (node != null) await open(node);
  }

  /// Opens the note, the file or the page of [node]; edits a text; names a
  /// group.
  Future<void> open(WhiteboardNode node) async {
    switch (node.type) {
      case 'text':
        controller.startWriting(node.id);
      case 'group':
        await nameGroup(node);
      case _:
        final context = ask.context();
        if (context == null) return;
        await openWhiteboardNode(
          context,
          node,
          sources: ask.sources(),
          services: ask.services(),
        );
    }
  }

  /// Asks the name of the group [node].
  Future<void> nameGroup(WhiteboardNode node) async {
    if (controller.commands.refuses([node.id])) return;
    final name = await ask.line(
      name: 'group',
      title: AppStrings.whiteboardGroupName,
      initial: node.label ?? '',
    );
    if (name != null) controller.commands.nameGroup(node.id, name);
  }

  /// Asks the label of the arrow [id].
  Future<void> labelArrow(String id) async {
    if (controller.commands.refuses([id])) return;
    final label = await ask.line(
      name: 'arrow',
      title: AppStrings.whiteboardArrowLabel,
      initial: controller.scene?.arrow(id)?.edge.label ?? '',
    );
    if (label != null) controller.commands.labelArrow(id, label);
  }

  /// Edits the text of [node] in a dialog: the List's way.
  Future<void> editText(WhiteboardNode node) async {
    final context = ask.context();
    final opened = controller.session.text;
    if (context == null || opened == null || !node.isText) return;
    if (controller.commands.refuses([node.id])) return;
    final text = await showDialog<String>(
      context: context,
      builder: (_) => WhiteboardTextCardDialog(
        text: node.text ?? '',
        suggester: ask.services().wikilinkSuggester,
        spell: ask.services().spellCheck,
      ),
    );
    if (text != null && !ask.gone) {
      controller.commands.writeOver(opened, node.id, text);
    }
  }

  /// Asks what to keep of the texts a merge kept twice.
  Future<void> chooseTexts() async {
    final document = controller.scene?.document;
    final context = ask.context();
    if (document == null || context == null) return;
    final twice = whiteboardTextsTwice(document);
    if (twice.isEmpty) return;
    controller.selection.stopEditing();
    final path = controller.session.path;
    final merged = await WhiteboardMerges.of(path);
    if (!context.mounted || ask.gone) return;
    final choices = await showWhiteboardTextChooser(
      context,
      twice: twice,
      merged: merged,
    );
    if (choices == null || ask.gone) return;
    controller.commands.settleTexts(choices);
    final now = controller.scene?.document;
    if (now != null && whiteboardTextsTwice(now).isEmpty) {
      WhiteboardMerges.forget(path);
    }
  }

  /// Chooses again the note of a card whose note has gone.
  Future<void> lookFor(WhiteboardNode node) async {
    if (controller.commands.refuses([node.id])) return;
    final path = await ask.file(title: AppStrings.whiteboardLookFor);
    if (path != null) {
      controller.commands.setFile(node.id, path);
    }
  }

  /// Makes a note of the text card [node], beside the whiteboard, and shows it
  /// on the card. With [template], the note is one of the project's, made from
  /// it and filed where it says (#1618).
  Future<void> turnIntoNote(
    WhiteboardNode node, {
    ProjectTemplate? template,
  }) async {
    if (controller.commands.refuses([node.id])) return;
    if (template != null) return await _turnIntoKind(node, template);
    final create = ask.services().createMissingNote;
    final save = ask.services().saveNote;
    final write = ask.services().writeNote;
    if (create == null || (save == null && write == null)) return;
    controller.selection.stopEditing();
    final text = controller.scene?.nodes[node.id]?.text ?? '';
    final title = whiteboardNodeName(node);
    try {
      final path = await create(
        ask.beside(title.isEmpty ? AppStrings.newNoteTitle : title),
      );
      final root = this.root();
      final at = root == null ? path : p.join(root, p.joinAll(path.split('/')));
      // Written before the card gives its text up: a note that could not be
      // saved loses nothing.
      if (save != null) {
        await save(at, text, editSession: NoteSavePipeline.freshEditSession());
      } else {
        await write!(at, text);
      }
      if (!ask.gone) controller.commands.turnIntoFile(node.id, path);
    } on Object catch (error) {
      _log.warning('text not made a note: $error');
      ask.say('whiteboard-note-failed', AppStrings.attachFailed(title));
    }
  }

  Future<void> _turnIntoKind(
    WhiteboardNode node,
    ProjectTemplate template,
  ) async {
    final projects = ask.services().projects;
    final project = ask.sources().project?.project;
    final context = ask.context();
    if (projects == null || project == null || context == null) return;
    controller.selection.stopEditing();
    final text = controller.scene?.nodes[node.id]?.text ?? '';
    final title = whiteboardNodeName(node);
    try {
      final path = await projects.make(context, project, template, title);
      if (path == null) return;
      // Written before the card gives its text up, as above.
      if (text.trim().isNotEmpty) {
        final _ = await projects.state.session.ops!.appendToNote(path, text);
      }
      if (!ask.gone) controller.commands.turnIntoFile(node.id, path);
    } on Object catch (error) {
      _log.warning('text not made a note of the project: $error');
      ask.say('whiteboard-note-failed', AppStrings.audioTranscriptNoteFailed);
    }
  }

  /// Takes back the last edit, saying what it leaves behind.
  void undo() {
    if (!controller.commands.undo()) return;
    ask.say('whiteboard-turn-undo-notice', AppStrings.whiteboardTurnUndoNotice);
  }

  /// Asks which group the card [node] goes to.
  Future<void> moveToGroup(WhiteboardNode node) async {
    if (controller.commands.refuses([node.id])) return;
    final context = ask.context();
    final groups = controller.scene?.groups;
    if (context == null || groups == null) return;
    final picked = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        key: const Key('whiteboard-move-dialog'),
        title: Text(AppStrings.actionMove),
        children: [
          for (final group in groups)
            if (group.id != node.id)
              SimpleDialogOption(
                key: Key('whiteboard-move-group-${group.id}'),
                onPressed: () => Navigator.pop(context, group.id),
                child: Text(whiteboardNodeTitle(group)),
              ),
          SimpleDialogOption(
            key: const Key('whiteboard-move-outside'),
            onPressed: () => Navigator.pop(context, ''),
            child: Text(AppStrings.whiteboardOutsideGroups),
          ),
        ],
      ),
    );
    if (picked == null || ask.gone) return;
    controller.commands.moveInto(node.id, picked.isEmpty ? null : picked);
  }
}
