import 'dart:async' show FutureOr;
import 'dart:io' show File;

import 'package:flutter/foundation.dart';
import 'package:meta/meta.dart';
import 'package:niman/src/attachments/duplicates/duplicate_group.dart';
import 'package:niman/src/attachments/duplicates/merge_report.dart';
import 'package:niman/src/core/files.dart' show DiskStamp;
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/index_scan.dart';
import 'package:niman/src/editor/outline.dart' show OutlineEntry;
import 'package:niman/src/frontmatter/fields.dart';
import 'package:niman/src/history/history_manifest.dart';
import 'package:niman/src/home/home_layout.dart';
import 'package:niman/src/journal/journal_settings.dart';
import 'package:niman/src/library/app_preferences.dart';
import 'package:niman/src/library/book_reading.dart';
import 'package:niman/src/library/duplicate_merge.dart' show StillNamed;
import 'package:niman/src/library/file_changed_on_disk.dart'
    show FileChangedOnDisk;
import 'package:niman/src/library/heading_link_rewrites.dart';
import 'package:niman/src/library/library_preferences.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/library/library_tree.dart';
import 'package:niman/src/library/note_op_seams.dart' show FileReplacement;
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/library/note_relocation.dart';
import 'package:niman/src/library/note_rewrites.dart';
import 'package:niman/src/library/note_save_result.dart';
import 'package:niman/src/library/note_write_stream.dart';
import 'package:niman/src/links/library_links.dart';
import 'package:niman/src/links/suggester.dart';
import 'package:niman/src/lint/lint_rule.dart';
import 'package:niman/src/markdown/note_references.dart';
import 'package:niman/src/search/replace.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/search/tag_repo.dart';
import 'package:niman/src/sync/sync_service.dart';
import 'package:niman/src/templates/repo.dart';
import 'package:niman/src/todo/task_link_rewrites.dart';
import 'package:niman/src/update/update_check.dart';
import 'package:niman/src/widget/widget_configs.dart';
import 'package:niman/src/workspace/workspace_slot.dart';

/// A Markdown file as the disk has it: its library-relative path, size and
/// modification time ([NoteOperations.markdownOnDisk]).
typedef DiskNoteStamp = ({String path, int size, DateTime modified});

/// Operations the UI layer performs on an open library.
///
/// Implemented by [NoteOps] (real disk + index, production) and by an
/// in-memory fake in widget tests: `testWidgets` runs on a fake async
/// zone where real filesystem/sqlite I/O never completes, so the UI is
/// exercised against the fake while the real implementation is covered
/// by unit tests.
abstract interface class NoteOperations {
  /// Absolute path of the library the operations are on.
  String? get root;

  /// Creates a `<name>.md` note in [parentPath]; [content] is the
  /// initial file content (default empty). Another [extension] makes a file
  /// that is no note, a whiteboard's `.canvas`, by the same rules (#1609).
  Future<Note> createNote({
    required String parentPath,
    required String name,
    String content = '',
    String extension = '.md',
  });

  /// Creates a folder in [parentPath].
  Future<Note> createFolder({required String parentPath, required String name});

  /// The folder at library-relative [path], created — with every folder
  /// above it — if it is not there (T-TPL-02).
  ///
  /// Unlike [createFolder] this one does *not* uniquify: a template that
  /// files its notes in `Journal/2026` means that folder, and a second
  /// note must not land in `Journal/2026 2`. An existing folder is
  /// returned untouched.
  ///
  /// The row returned carries the folder's canonical path, which is not
  /// always the spelling asked for: a folder the library holds under
  /// another spelling is reused (#857). A note made in [path] as asked
  /// would land in a folder that does not exist on a case-sensitive file
  /// system, so the result is what the caller goes on with (#904).
  @useResult
  Future<Note> ensureFolder(String path);

  /// Adds [content] to the end of the note at library-relative [path],
  /// creating it when it is not there (T-TPL-02).
  ///
  /// A blank line is inserted between what was there and what is added,
  /// unless the file already ends in one, so appended entries do not run
  /// into the last paragraph of the previous one.
  Future<Note> appendToNote(String path, String content);

  /// Renames the note or folder at [path] to [newName]. [confirmLinks]
  /// answers the library's [LinkUpdate.ask] (#848) once the rename is done
  /// and returned, not before it (#859); [onLinksRewritten] runs when a yes
  /// has rewritten the links, and under the automatic setting [onLinksProgress]
  /// tells how far the rewrite, which runs after the rename has returned,
  /// has come (#1041); [flushOpen] saves the open notes' unsaved
  /// edits right before each is rewritten, so an autosave cannot write the
  /// old links back over the rewrite (#913); [taskLinks] plans the rewrite of
  /// the links in the tasks that goes with the notes' (#1152), and with no
  /// seam the tasks are left as written. [asIs] takes [newName] to the letter
  /// instead of making a good name of it: one the entry had, given back.
  Future<Note> rename(
    String path,
    String newName, {
    bool asIs = false,
    LinkUpdateConfirm? confirmLinks,
    void Function()? onLinksRewritten,
    LinkRewriteProgress? onLinksProgress,
    FlushOpenNotes? flushOpen,
    TaskLinkRewrites? taskLinks,
  });

  /// Completes once the rewrites of links [rename] and [move] left are done,
  /// their question answered; never with an error.
  Future<void> get linkQuestion;

  /// Copies the file at [path] beside itself, under a unique name
  /// (`note.md` → `note_1.md`), and returns the new row (#1100).
  ///
  /// The bytes are copied as they are, so a picture, a PDF or an audio
  /// file duplicates whole rather than being re-encoded. Only a file: a
  /// folder holds a tree of its own, and no menu offers the action for
  /// one.
  Future<Note> duplicate(String path);

  /// Moves the note or folder at [path] into [targetParent].
  /// [confirmLinks], [onLinksRewritten], [onLinksProgress], [flushOpen] and
  /// [taskLinks] are [rename]'s.
  Future<Note> move(
    String path,
    String targetParent, {
    LinkUpdateConfirm? confirmLinks,
    void Function()? onLinksRewritten,
    LinkRewriteProgress? onLinksProgress,
    FlushOpenNotes? flushOpen,
    TaskLinkRewrites? taskLinks,
  });

  /// The indexed note/folder at library-relative [path], or null.
  Future<Note?> find(String path);

  /// The Markdown files directly in [folder] (library-relative, '' for the
  /// root) as the disk has them now, whether the index has caught up with
  /// them or not; empty when the folder is not there. Read off the UI
  /// isolate.
  Future<List<DiskNoteStamp>> markdownOnDisk(String folder);

  /// The paths of the notes [query] finds by name, alias or title, best
  /// matches first (#155, #1043); none for a text under two characters.
  Future<List<String>> notesNamed(String query, {int limit = 50});

  /// The [limit] notes modified last, newest first, outside
  /// [excludeFolder] (#535).
  Future<List<Note>> recentlyModified({
    int limit = 8,
    String excludeFolder = '',
  });

  /// A note picked at random outside [excludeFolder], or null when there
  /// is none (#535).
  Future<Note?> randomNote({String excludeFolder = ''});

  /// The text of the note at [path].
  ///
  /// The editor reads notes through its own seam; this is for the flows
  /// that need a note's content without opening it — creating one from a
  /// template, so far. Throws when the note is not there.
  Future<String> readNote(String path);

  /// The bytes of the note at [path], as they are on disk — the export's
  /// own read, for the Markdown payload, which [readNote] would not give
  /// back: it decodes leniently and drops a BOM. Throws when the note is
  /// not there.
  Future<Uint8List> readNoteBytes(String path);

  /// Saves [content] as the text of the note at library-relative [path],
  /// creating the file when it is not there.
  ///
  /// The editor's write path: it completes once the disk holds the text
  /// (the index follows on its own). Saves of one note run in order, saves
  /// of different notes independently. [editSession] names the editor
  /// session the save belongs to — one opening of the note, however many
  /// autosaves it makes.
  ///
  /// [expected] is the file as the editor last saw it (#1055): if the disk
  /// holds another, that version is kept in the history first.
  ///
  /// With [mustExist] a note whose file is gone is not created again: the
  /// save throws `NoteGoneException` (#1321).
  ///
  /// Answers what the write left on the disk, or null when it cannot say.
  Future<NoteSaveResult?> saveNote(
    String path,
    String content, {
    int? editSession,
    DiskStamp? expected,
    bool mustExist = false,
  });

  /// Saves a note whose text is never joined: [content] makes the bytes one
  /// slice at a time and the write takes them as they arrive.
  ///
  /// The same save as [saveNote] in every other way — the same history
  /// step, the same bytes on disk, the same reindex behind it — for a note
  /// too long to join on the UI isolate (see `docs/records/huge-notes.md`).
  /// [references] are its tags and links as of the text, when the editor
  /// keeps them: the reindex behind the save takes them instead of reading
  /// the note for them.
  Future<NoteSaveResult?> saveNoteStream(
    String path,
    NoteContentProducer content, {
    int? editSession,
    NoteReferences? references,
    DiskStamp? expected,
    bool mustExist = false,
  });

  /// Replaces the text of the note at [path] with what [change] makes of it:
  /// how a write that starts from the note's text is made, rather than
  /// [readNote] and then [saveNote], which writes over an edit saved between
  /// the two. Null from [change], or the same text, writes nothing; answers
  /// whether the note was written.
  ///
  /// [change] is asked again, about the new text, when the note was saved
  /// before its answer was written: it keeps nothing from one time to the
  /// next. [editSession] is [saveNote]'s.
  Future<bool> editNote(
    String path,
    FutureOr<String?> Function(String text) change, {
    int? editSession,
  });

  /// Tidies the note at [path]'s Markdown, in its turn among the note's
  /// saves, as the note stands once they are done; answers whether it
  /// changed. What a note edited and closed gets, when the library asks
  /// for it (`LibraryConfig.tidyOnClose`).
  ///
  /// [rules] are the #72 rules to apply; null applies them all.
  Future<bool> tidyNote(String path, {Set<LintRule>? rules});

  /// The kept history of the note at [path]: its versions, oldest first,
  /// and the pinned ones (issue #55).
  Future<HistoryManifest> noteHistory(String path);

  /// The text of version [number] of the note at [path]; throws when the
  /// version is gone.
  Future<String> readNoteVersion(String path, int number);

  /// Writes version [number] back as the note's text, keeping the text it
  /// replaces as a version first — a restore is itself undoable.
  Future<void> restoreNoteVersion(String path, int number);

  /// Keeps the text the note at [path] has on disk now as a version of its
  /// own under [name] (#1467), which the history's rotation never drops until
  /// it is released; answers the name it was kept under, made unique when
  /// [name] is in use. The caller saves the note first, so the disk holds
  /// what is on screen.
  Future<String> keepNoteVersion(String path, String name);

  /// Releases the version kept under [name] (#1467): it rotates like any
  /// other from here.
  Future<void> releaseKeptVersion(String path, String name);

  /// Writes [text] as the note's text with the same guarantee as
  /// [restoreNoteVersion]: what it replaces is kept as a version first.
  ///
  /// The write path of a restore that takes only part of a version
  /// (issue #67), where the text is neither the note's nor the version's
  /// but the two put together.
  Future<void> restoreNoteText(String path, String text);

  /// Rewrites the notes at [paths] with [rewrite], each through the write
  /// path a rename's rewrite of links takes (#507): read as the disk has it,
  /// saved — the text it replaces kept as a history version, the index and
  /// the sync following — a few notes to a turn of the op chain (#1459).
  ///
  /// [flushOpen] saves the open notes' unsaved edits before each note is
  /// read; [onProgress] hears how many notes have been gone through. A note
  /// that cannot be read or written is in the report, and the rest go on.
  Future<RewriteReport> rewriteNotes(
    List<String> paths,
    NoteTextRewrite rewrite, {
    FlushOpenNotes? flushOpen,
    LinkRewriteProgress? onProgress,
  });

  /// The links to the headings of the note at [path] that were renamed
  /// between the outlines [before] and [after] (#1460): in which notes they
  /// change, and the rewrite that follows them; null when no heading was
  /// renamed or no link names one. The notes come from the links index, and
  /// the rewrite is [rewriteNotes]'.
  Future<HeadingLinkPlan?> planHeadingLinks(
    String path,
    List<OutlineEntry> before,
    List<OutlineEntry> after,
  );

  /// Deletes [path] (into `.trash/` while the trash toggle is on).
  Future<void> delete(String path);

  /// [delete] for each of [paths], none of them under another, in far fewer
  /// steps than one each. One that will not go does not stop the others:
  /// answers what stopped it, by path.
  Future<Map<String, Object>> deleteAll(List<String> paths);

  /// Keeps the file at [kept], one of [group], and does away with the others,
  /// identical to it (#1582): every link and use of a copy, in the notes, the
  /// tasks, the calendar and the Home, is made to name the file kept, and only
  /// then does the copy go to the trash. A copy something still names stays,
  /// and the report says why. The report undoes it all.
  ///
  /// [flushOpen] saves the open notes first; when it throws nothing was done.
  /// [stillNamed] looks for a use that is no link, for each copy, before it
  /// goes. [onProgress] hears how many notes have been gone through. With the
  /// trash off the copies are deleted for good, and only when [forGood] says
  /// that the user agreed.
  ///
  /// A copy that is not identical to the file kept stays, unless
  /// [evenIfDifferent] says that the user took the two for one book in two
  /// files: its reading place then goes only to a book of the same kind, and
  /// one with unsaved changes stays.
  Future<MergeReport> mergeDuplicates(
    DuplicateGroup group,
    String kept, {
    FlushOpenNotes? flushOpen,
    StillNamed? stillNamed,
    LinkRewriteProgress? onProgress,
    bool forGood = false,
    bool evenIfDifferent = false,
  });

  /// Writes [bytes] in the place of the file at [path] (#1480, #1478): the
  /// old file goes to the trash under its own name while the toggle is on,
  /// so a restore brings it back to [path], and the new one is written whole
  /// under the same name, so every link to it stays.
  Future<void> replaceFile(String path, List<int> bytes);

  /// [replaceFile] with the new file already written: [temp], beside the
  /// file at [path], takes its place by a flush and a rename (EPUB editing,
  /// #1533). The old file goes to the trash under the same rule, and the
  /// answer says whether it did, and gives the new file's stamp.
  ///
  /// With [unchanged] the file at [path] must still be the one it stamped,
  /// checked once the operation's turn has come and right before anything
  /// moves: otherwise [FileChangedOnDisk] is thrown and nothing is touched.
  /// The temp is the caller's to delete when this throws.
  Future<FileReplacement> replaceFileWith(
    String path,
    File temp, {
    DiskStamp? unchanged,
  });

  /// Pins or unpins the note at [path] (T-M4-04).
  ///
  /// Pinning is a frontmatter edit — `pinned: true` goes into the note's
  /// own block, and unpinning takes the key back out — so the pin travels
  /// with the file and is visible to whoever opens it elsewhere. Returns
  /// the re-indexed row.
  Future<Note> setPinned(String path, {required bool pinned});

  /// Whether deletes move notes into `.trash/` (default true).
  Future<bool> get trashEnabled;

  /// Whether a delete takes the file's own notes with it by default
  /// (#717): which of the question's two actions is emphasised, the last
  /// answer remembered.
  Future<bool> get deleteCarriesNotes;

  /// The user-chosen quick note (library-relative path), or null while
  /// none has been chosen.
  Future<String?> get quickNotePath;

  /// The folder (library-relative) that holds the list notes
  /// (default `Lists`).
  Future<String> get listNoteFolder;

  /// Sets the list-note folder.
  Future<void> setListNoteFolder({required String folder});

  /// The folder (library-relative) that holds the note templates
  /// (default `Templates`, T-M4-05).
  Future<String> get templateFolder;

  /// Sets the template folder.
  Future<void> setTemplateFolder({required String folder});

  /// The folder (library-relative) that holds the attachments
  /// (default `assets`, issue #56).
  Future<String> get attachmentsFolder;

  /// Sets the attachments folder.
  Future<void> setAttachmentsFolder({required String folder});

  /// The folder (library-relative) where a note annotating a PDF or a
  /// book is made (default `Annotations`, #284).
  Future<String> get annotationsFolder;

  /// Sets the annotations folder.
  Future<void> setAnnotationsFolder({required String folder});

  /// The folder (library-relative) a web page or a quote captured as a
  /// new note goes in unless another is picked (default `Clippings`).
  Future<String> get captureFolder;

  /// Sets the capture folder.
  Future<void> setCaptureFolder({required String folder});

  /// The folder new projects are made in (#1590).
  Future<String> get projectsFolder;

  /// Sets [projectsFolder] (sanitized, blank restores the default).
  Future<void> setProjectsFolder({required String folder});

  /// The colour a passage is highlighted in: the one last chosen, by its
  /// id (default `yellow`, #626).
  Future<String> get highlightColour;

  /// Keeps [colour], an id, as the one to highlight in.
  Future<void> setHighlightColour(String colour);

  /// Sets (or clears, with null) the user-chosen quick note.
  Future<void> setQuickNotePath({required String? path});

  /// The journal's settings (#7), its folder spelled as the library holds
  /// it (#1246).
  Future<JournalSettings> get journal;

  /// Keeps [settings] as the journal's.
  Future<void> setJournal(JournalSettings settings);

  /// The navigation's layout (#536): the library's, and this device's own
  /// when *Only on this device* is on; null is the defaults.
  Future<({NavigationLayout? library, NavigationLayout? device})>
  get navigation;

  /// Keeps [layout] as this device's own navigation when [onDevice], or
  /// as the library's, dropping the device's own, when not.
  Future<void> setNavigation(NavigationLayout layout, {required bool onDevice});

  /// The library's Home (#535): the file's, and this device's own when
  /// *Only on this device* is on; null for none (the defaults).
  Future<({HomeLayout? library, HomeLayout? device})> get home;

  /// Keeps [layout] as this device's own Home when [onDevice]; as the
  /// library's when not, dropping the device's own.
  Future<void> setHome(HomeLayout layout, {required bool onDevice});

  /// Makes the edit that turned [from] into [to] on the Home as it is
  /// kept now — this device's own when [onDevice], else the library's —
  /// and returns the Home that results: the tiles the edit touched as
  /// [to] has them, the others as they stand (#691).
  Future<HomeLayout> editHome({
    required HomeLayout from,
    required HomeLayout to,
    required bool onDevice,
  });

  /// Drops this device's own Home: the library's shows here again.
  Future<void> clearDeviceHome();

  /// The paths of the notes under [folder], at any depth (every note's
  /// for the root): an index seek, not a walk of the disk.
  Future<List<String>> notePathsUnder(String folder);

  /// How many files are under [folder], at any depth, counted no further than
  /// [atMost].
  Future<int> fileCountUnder(String folder, {required int atMost});

  /// Sets the trash toggle: `true` = deletes move into `.trash/`.
  Future<void> setTrashEnabled({required bool enabled});

  /// Remembers the delete question's answer for the next one.
  Future<void> setDeleteCarriesNotes({required bool enabled});

  /// Lists the managed trash items, in deletion order.
  Future<List<TrashItem>> trashItems();

  /// Restores the trash item [trashName] to its original location.
  Future<Note> restoreTrash(String trashName);

  /// [restoreTrash] for each of [trashNames], at once: answers what stopped
  /// the ones still in the trash, by name.
  Future<Map<String, Object>> restoreAllTrash(List<String> trashNames);

  /// Permanently deletes the trash item [trashName].
  Future<void> deleteTrashPermanently(String trashName);

  /// [deleteTrashPermanently] for each of [trashNames], at once: answers what
  /// stopped the ones that did not go, by name.
  Future<Map<String, Object>> deleteAllTrash(List<String> trashNames);

  /// Permanently deletes every managed trash item.
  Future<void> emptyTrash();
}

/// What the UI layer needs from a library session (open/resume/lifecycle,
/// change events, tree reads, and the operation surface).
///
/// Implemented by [LibraryController] (production) and by an in-memory
/// fake in widget tests.
abstract interface class LibrarySession {
  /// Coarse lifecycle of the session.
  LibraryPhase get phase;

  /// Absolute root path while [phase] is opening or ready.
  String? get root;

  /// Last failure message, or null.
  String? get lastError;

  /// Bumped after every index change.
  int get revision;

  /// Bumped after an index change that can move the tree's rows (#751): a
  /// row added, removed or reshaped, a pin. A save's or a folder's new
  /// size and time is not one — the name orders draw the same tree — and a
  /// tree that reads only [revision] would flatten again on every save.
  int get treeRevision;

  /// The note the first index is reading, or null when no scan is
  /// running. Reported while the notes of a newly indexed library are read
  /// (#1068).
  IndexProgress? get indexProgress;

  /// Fires with the new [revision] after every index change.
  Stream<int> get events;

  /// The folders whose rows moved since [since] — a [treeRevision] when
  /// [tree], a [revision] otherwise — by row id (0 = the root), or null when
  /// any may have: a change that did not say which — one that took a row from
  /// its place never says — or one too long ago to remember. What a tree
  /// re-reads instead of every folder it shows (#1132).
  Set<int>? foldersMovedSince(int since, {required bool tree});

  /// Fires with the new [treeRevision] after a change that may move the
  /// tree's rows (#751).
  Stream<int> get treeEvents;

  /// Fires with the library-relative paths a re-index pruned from the tree:
  /// a note or a folder gone from disk, renamed paths excluded (a rename is
  /// paired, not pruned). What holds a path open — a tab — closes it here.
  Stream<Set<String>> get removals;

  /// Fires with the absolute paths the file watcher reported changed (#1055):
  /// another program, a sync client or Niman's own sync rewrote them — and,
  /// as the watcher cannot tell, the app's own saves too. What holds a note
  /// open compares the file with what it last read or wrote before it
  /// believes a change.
  Stream<Set<String>> get externalChanges;

  /// CRUD ops for the open library, or null while closed.
  NoteOperations? get ops;

  /// The open library's WebDAV sync (docs/records/sync.md), or null while
  /// closed. Present for every open library; its status says whether one
  /// is configured.
  SyncService? get sync;

  /// Resumes the last opened library (if it still exists).
  ///
  /// Non-blocking: the library becomes ready immediately from the last
  /// index, and a background reconciliation scan converges it with the
  /// disk, so a relaunch does not wait on a full disk walk.
  Future<void> resume();

  /// Opens the library at [path]; with [create] true it is created first
  /// when missing.
  ///
  /// The library is ready as soon as there is an index to show: one that
  /// holds rows is ready at once and reconciled with the disk behind it, and
  /// an empty one gets its tree first and its notes read behind the tree
  /// (#1073). There is no mode that waits for a full walk.
  Future<void> open(String path, {required bool create});

  /// Closes the current library (stops watching; keeps the index).
  Future<void> close();

  /// Closes the open library and opens the one at [libraryPath]
  /// (T-ML-06).
  ///
  /// One library is open at a time, so a switch is a close and an open —
  /// but it is one operation for the caller, and it takes the fast path:
  /// the target keeps its own index (T-ML-03), so it comes up from that
  /// and reconciles in the background rather than waiting on a scan.
  /// Switching to the library already open does nothing.
  Future<void> switchTo(String libraryPath);

  /// The libraries the app knows about, most recently opened first
  /// (T-ML-04); what the home screen lists.
  Future<List<KnownLibrary>> knownLibraries();

  /// Drops [libraryPath] from that list.
  ///
  /// Forgetting is a list operation: the folder, its notes and its
  /// `.niman/settings.json` are untouched, so opening it again lists it
  /// again with its settings.
  ///
  /// The library open right now can be forgotten too (#286): the session
  /// closes it first — the index it is reading goes with it — and the
  /// caller is left with no library open, on the home screen.
  Future<void> forgetLibrary(String libraryPath);

  /// The home-screen widget instances reading [libraryPath] (issue 6).
  Future<List<WidgetConfig>> widgetConfigsFor(String libraryPath);

  /// Records a placed todo widget for [path] (issue 6), keeping an
  /// existing configuration: a placed widget keeps its library, and only
  /// an unknown instance adopts the open one. With [replace] the config
  /// screen has just chosen the library again for a placed instance (#1487),
  /// and the choice takes the old one's place.
  Future<void> adoptTodoWidget(int id, String path, {bool replace = false});

  /// Records a placed Study widget reading [path] (#533), keeping
  /// an existing configuration like [adoptTodoWidget].
  Future<void> adoptStudyWidget(int id, String path, {bool replace = false});

  /// Records a placed note widget for [note] in [path]
  /// (issue 6), keeping an existing configuration like [adoptTodoWidget].
  Future<void> adoptNoteWidget(
    int id,
    String path,
    String note, {
    bool replace = false,
  });

  /// Drops [libraryPath]'s [provider] widget configurations whose
  /// instance is no longer placed (issue 6).
  ///
  /// The native provider's `onDeleted` cannot reach the database (the
  /// engine may be dead), so the refresh owns the cleanup: without it a
  /// removed widget's row keeps pushing on every refresh, and every push
  /// re-broadcasts the update to the instances still placed.
  Future<void> pruneWidgetConfigs({
    required String libraryPath,
    required WidgetProvider provider,
    required Set<int> placedIds,
  });

  /// Triggers a full rescan immediately (explicit re-index). A scan already
  /// running is not doubled: the call completes with the one that follows it.
  Future<void> rescanNow();

  /// Tells the index of what the app wrote into the library at [root]
  /// behind the ops' back — a book converted, a file exported into it: the
  /// [files] written and the [folders] made or moved in whole, absolute
  /// paths.
  ///
  /// They go the watcher's way — its queue, then the index, the open
  /// editors and the sync — without waiting for the watcher to see them: a
  /// folder moved in whole tells it of the folder alone, and Android's
  /// shared storage may tell it nothing, which left them out of the index
  /// until the next full walk, or a re-index by hand. Completes once the
  /// batch they joined is applied.
  ///
  /// Does nothing unless the library open now is the one at [root]: a flow
  /// awaits a good deal between writing and telling, and the user may have
  /// opened another library meanwhile, whose watch the paths of the first
  /// must not reach (#1432). No caller re-checks after its awaits.
  Future<void> wrote({
    required String root,
    List<String> files = const [],
    List<String> folders = const [],
  });

  /// Tells the session whether the app is on screen (resumed, or merely
  /// unfocused) or in the background or hidden (#1067). A hidden app runs no
  /// periodic full walk; coming back runs the one that fell due.
  void appVisibilityChanged({required bool visible});

  /// Rebuilds the open library's index from disk (#368): the index file is
  /// deleted and re-created, and the notes are read again into it.
  ///
  /// The repair for a damaged index, without forgetting the library — its
  /// known-list entry, its workspace, its per-device settings and its sync
  /// destination are all outside the index and stay.
  Future<void> rebuildIndex();

  /// The open library's own settings (#1258): its `.niman/settings.json`,
  /// the shipped defaults while none is open.
  LibraryPreferences get librarySettings;

  /// The app's own settings (#1258): the ones every library shares — the
  /// language, the theme, the shortcuts — kept in the app's database.
  AppPreferences get appSettings;

  /// The latest available update the background check found, if any
  /// (issue #81). The shell banner and the settings row read it; both
  /// rebuild on session events.
  UpdateAvailable? get pendingUpdate;

  /// Drops the pending update (the banner's dismiss action).
  void clearPendingUpdate();

  /// Where the open library's notes left open are kept on this device
  /// (issue #23), bound to the library open now (#1083): the slot keeps
  /// answering for it after the session has closed it or opened another.
  /// Nothing is kept for no library.
  WorkspaceSlot get workspaceSlot;

  /// Notifies listeners that state changed without an index mutation.
  void notify();

  /// Closes the session and releases resources; call exactly once.
  Future<void> dispose();

  /// The open library's tree as its index holds it (#1258); every read
  /// answers empty while no library is open.
  LibraryTree get tree;

  /// The books of the open library read into their own index while the
  /// library's `searchBooks` switch is on (#1510): the queue's progress, and
  /// the search over them.
  BookReading get bookReading;

  /// The search data source (FTS words + contains scan over the open
  /// library's index); null while no library is ready.
  Future<SearchSource?> get searchSource;

  /// The replace data source (exact whole-word replace across the open
  /// library's notes, T-M3-10); null while no library is ready.
  Future<ReplaceSource?> get replaceSource;

  /// The tag data source (tag list with counts, tag→notes).
  Future<TagSource?> get tagSource;

  /// The frontmatter-field data source (pinned notes, `key = value`
  /// filtering, the keys in use); null while no library is ready.
  Future<FieldSource?> get fieldSource;

  /// The template data source (the configured folder and what is in it);
  /// null while no library is ready.
  Future<TemplateSource?> get templateSource;

  /// The link-resolution source (wiki targets + markdown hrefs against
  /// the open index).
  Future<LibraryLinks?> get linkSource;

  /// The library the wikilink suggester panel reads (#475): the notes,
  /// their aliases and their headings, over the open index. Null while no
  /// library is ready.
  Future<WikilinkSuggester?> get wikilinkSuggester;
}
