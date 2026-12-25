/// Adapter views over one open note (#51): the unsaved registry and the
/// kind GUIs talk to these instead of the note view's state, through
/// explicit getters and callbacks — so the state file grows no public
/// surface for them.
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/frontmatter/note_kind.dart';
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/unsaved_notes.dart';

/// The [UnsavedNote] view over a note view's revision pair (T-PP-11): no
/// text copy, so the dirty bit cannot drift from the buffer.
final class UnsavedNoteAdapter
    implements UnsavedNote, UnsavedNoteHead, UnsavedNoteDiscard {
  /// Creates an adapter reading the note's live state through getters,
  /// saving through [saveForClose].
  const new({
    required this.notePath,
    required this.loading,
    required this.revision,
    required this.lastSavedRevision,
    required this.saveForClose,
    required this.bufferText,
    required this.bufferHead,
    required this.discardWrites,
    required this.restoreWrites,
    required this.discarded,
  });

  /// Drops the note's pending writes for a delete; completes when the save
  /// running has ended (`NoteSavePipeline.discard`).
  final Future<void> Function() discardWrites;

  /// Takes it back when the delete failed (`NoteSavePipeline.undiscard`).
  final void Function() restoreWrites;

  /// Whether the writes were dropped: the note then reads as saved.
  final bool Function() discarded;

  /// The open note's path.
  final String Function() notePath;

  /// Whether a load is in flight.
  final bool Function() loading;

  /// The text-edit counter; the disk matches [lastSavedRevision].
  final int Function() revision;

  /// The revision the disk matches.
  final int Function() lastSavedRevision;

  /// Saves for close.
  final Future<void> Function() saveForClose;

  /// The buffer's text.
  final String Function() bufferText;

  /// The first `maxChars` units of the buffer's text, without joining the
  /// rest.
  final String Function(int maxChars) bufferHead;

  @override
  String get text => bufferText();

  @override
  String textHead(int maxChars) => bufferHead(maxChars);

  @override
  String get path => notePath();

  @override
  // While a load is in flight the buffer holds the outgoing note and the
  // incoming one has nothing to save yet: not dirty, so a close landing on
  // the swap cannot write stale text under the new path.
  bool get unsaved =>
      !loading() && !discarded() && revision() != lastSavedRevision();

  @override
  Future<void> discard() => discardWrites();

  @override
  void restore() => restoreWrites();

  @override
  Future<void> save() => saveForClose();
}

/// The kind GUIs' window onto the note (T-TK-02): the buffer text, and
/// byte-stable edits that persist through the regular save path.
final class NoteKindHostAdapter implements NoteKindHost {
  /// Creates a host reading [noteText] and applying [applyNoteEdit].
  const new({
    required this.noteText,
    required this.applyNoteEdit,
    required this.noteFilePath,
    required this.rootDirectory,
    required this.attachmentsFolderOf,
    required this.linkTypeOf,
    required this.embedResolver,
    required this.linkOpener,
    required this.wikiLinkOpener,
    required this.markdownShower,
    required this.projectSheets,
  });

  /// The full note text (frontmatter + body).
  final String Function() noteText;

  /// Applies a byte-stable edit to the note text; the host persists it.
  final void Function(String newText) applyNoteEdit;

  /// The note's absolute file path.
  final String Function() noteFilePath;

  /// The library root, or null outside a library.
  final String? Function() rootDirectory;

  /// The folder (library-relative) new attachments are copied into.
  final String Function() attachmentsFolderOf;

  /// What new attachment links look like.
  final LinkType Function() linkTypeOf;

  /// Resolves an embed's target to an absolute path.
  final Future<String?> Function(String target) embedResolver;

  /// Follows a Markdown link.
  final void Function(BuildContext context, String href) linkOpener;

  /// Follows a wikilink.
  final void Function(BuildContext context, String inner) wikiLinkOpener;

  /// The switch to the note's Markdown preview, when the screen has one.
  final VoidCallback? Function() markdownShower;

  /// The projects of the library.
  final ProjectSheets? Function() projectSheets;

  @override
  String get text => noteText();

  @override
  void applyEdit(String newText) => applyNoteEdit(newText);

  @override
  String get notePath => noteFilePath();

  @override
  String? get libraryRoot => rootDirectory();

  @override
  String get attachmentsFolder => attachmentsFolderOf();

  @override
  LinkType get linkType => linkTypeOf();

  @override
  Future<String?> resolveEmbed(String target) => embedResolver(target);

  @override
  void openLink(BuildContext context, String href) => linkOpener(context, href);

  @override
  void openWikiLink(BuildContext context, String inner) =>
      wikiLinkOpener(context, inner);

  @override
  VoidCallback? get showMarkdown => markdownShower();

  @override
  ProjectSheets? get projects => projectSheets();
}
