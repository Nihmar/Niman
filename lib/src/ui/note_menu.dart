import 'package:flutter/material.dart';
import 'package:niman/src/ui/menu_row.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// What the open note's ⋮ menu can do.
enum NoteMenuAction {
  /// Study the deck the note is (#533): the review the deck view's button
  /// starts.
  studyDeck,

  /// The deck's Markdown, in place of its cards (#533): what the pencil does.
  editMarkdown,

  /// Which columns of the deck's table are the question and the answer
  /// (#533).
  deckColumns,

  /// Forget the review of every card of the deck (#533).
  deckReset,

  /// Present the slides note (#534): the slide alone, full screen.
  present,

  /// The slides note's presenter view (#534).
  presenterView,

  /// The slides note's Markdown preview, in place of its slides (#534).
  markdownPreview,

  /// The slides note as a PDF, one 16:9 sheet a slide (#534).
  exportSlides,

  /// The note's headings (#175): the dock's pane where there is room for
  /// the dock, a sheet on a phone.
  outline,

  /// The note's tags, and the notes that share them.
  tags,

  /// The notes that link to the note (#842): the dock's pane where there is
  /// room for the dock, a sheet on a phone.
  links,

  /// The tasks that link the note (#1152): the dock's pane where there is
  /// room for the dock, a sheet on a phone.
  tasks,

  /// A new task that links the note (#1152): the task dialog, with the link
  /// written in -- and the text selected in the editor before it.
  newTask,

  /// Typewriter mode on or off (#70): on the phone, where there is no
  /// key and no switch on the status row, the way to it beside the note.
  typewriter,

  /// The command palette (#206): on the phone, a way in that does not
  /// ask for the two-finger swipe to be known already.
  palette,

  /// Tidy the note's Markdown (#227).
  format,

  /// Turn the note's kind around (#309): a list into a shopping list, a
  /// shopping list back into a list. The entry's label says which, and it
  /// only exists on those two kinds.
  kindSwitch,

  /// Turn a plain note into a flashcard deck (#533).
  makeFlashcards,

  /// The kind's toggle: the raw editor, or in raw mode the kind's own view
  /// back — the pencil of the note bar on a window with room for it, and on
  /// the phone, whose bar keeps only the eye and the notes' button, this entry.
  kindToggle,

  /// Write the note out as a file (#24).
  convert,

  /// The Markdown cheatsheet (#265).
  cheatsheet,

  /// Browse and restore past versions.
  history,

  /// Keep the note as it is now under a name (#1467).
  keepVersion,

  /// Recognize a PDF's or a picture's text into a note beside it (#594).
  recognizeText,

  /// Read the note aloud (#1476).
  readAloud,

  /// Rename the note.
  rename,

  /// Move the note to another folder.
  move,

  /// Delete the note (into the trash while it is on).
  delete,
}

/// What the note's ⋮ says about its kind (#309), when the note is one
/// half of the shopping-list pair.
enum NoteKindSwitch {
  /// A `list` note: the entry turns it into a shopping list.
  toShoppingList,

  /// A `shopping-list` note: the entry turns it back into a checklist.
  toChecklist,
}

/// The open note's ⋮ menu (mockup H2), next to the view controls on the
/// note's bar: what is done with the note, in groups, the file's own actions
/// — History, Rename, Move, Delete — last.
final class NoteMenuButton extends StatelessWidget {
  /// A menu reporting the picked action to [onSelected]; [typewriter]
  /// says which way its typewriter entry reads.
  const new({
    required this.onSelected,
    this.typewriter = false,
    this.palette = false,
    this.textNote = true,
    bool? versions,
    this.tidy = true,
    this.recognize = false,
    this.kindSwitch,
    this.slides = false,
    this.presenterView = false,
    this.deck = false,
    this.studyEnabled = false,
    this.makeFlashcards = false,
    this.tasks = false,
    this.readsAloud = false,
    this.kindToggle,
    super.key,
  }) : versions = versions ?? textNote;

  /// The kind's toggle as an entry at the head of the menu, or null.
  final ({IconData icon, String label})? kindToggle;

  /// Whether the platform reads aloud, so the menu offers it (#1476).
  final bool readsAloud;

  /// Whether the Todo feature is on, so the note has a task list (#1152):
  /// the menu offers *Tasks for this note*.
  final bool tasks;

  /// Whether the note on screen is a plain note, of no `type`: its menu
  /// offers to make it a deck (#533).
  final bool makeFlashcards;

  /// Whether the note on screen is a deck shown as its cards (#533): the
  /// deck's entries lead the menu, the editor's step aside, and the note's
  /// own (rename, move, history, export, delete) follow in the order of
  /// the mockup.
  final bool deck;

  /// Whether a study session can be started: the deck's Study entry is
  /// there either way, and grey while it cannot.
  final bool studyEnabled;

  /// Whether the note on screen is a deck shown as slides (#534): the
  /// slide entries lead the menu, and the editor's ones step aside.
  final bool slides;

  /// Whether the slides entries include the presenter view: the desktop's.
  final bool presenterView;

  /// Called with the action picked.
  final ValueChanged<NoteMenuAction> onSelected;

  /// Which way the kind entry reads, or null when the note is neither a
  /// list nor a shopping list (there is nothing to turn).
  final NoteKindSwitch? kindSwitch;

  /// Whether the file on screen is a PDF or a picture whose text can be
  /// recognized (#594).
  final bool recognize;

  /// Whether typewriter mode is on.
  final bool typewriter;

  /// Whether to offer the command palette (#206): the phone, where no
  /// key opens it.
  final bool palette;

  /// Whether the note is text. A picture, a PDF or a book has no
  /// headings, tags, Markdown or versions to offer: its menu keeps the
  /// file's own actions, and the palette where it is offered.
  final bool textNote;

  /// Whether the file keeps its past versions: as [textNote] unless said, a
  /// whiteboard being no text but having a history.
  final bool versions;

  /// Whether *Tidy the Markdown* may be offered (#227, #840): false for a
  /// kind whose body is not prose (an audio note's clip document), the way
  /// a slides deck never offers it.
  final bool tidy;

  @override
  Widget build(BuildContext context) {
    if (deck) {
      return PopupMenuButton<NoteMenuAction>(
        key: const Key('note-menu'),
        tooltip: AppStrings.noteMenuTooltip,
        icon: const Icon(Icons.more_vert),
        onSelected: onSelected,
        itemBuilder: _deckItems,
      );
    }
    return PopupMenuButton<NoteMenuAction>(
      key: const Key('note-menu'),
      tooltip: AppStrings.noteMenuTooltip,
      icon: const Icon(Icons.more_vert),
      onSelected: onSelected,
      itemBuilder: _noteItems,
    );
  }

  /// The note's menu, a group for each thing a reader opens it for: how its
  /// kind is shown, what is around the note, reading and writing it, making
  /// something else of it, its file — and *Delete* alone at the end. A group
  /// with nothing to offer takes its divider with it.
  List<PopupMenuEntry<NoteMenuAction>> _noteItems(BuildContext context) {
    final groups = <List<PopupMenuEntry<NoteMenuAction>>>[
      _kindItems(context),
      if (textNote) _aroundItems(context),
      _writingItems(context),
      _makingItems(context),
      _fileItems(context),
      [
        _item(
          context,
          NoteMenuAction.delete,
          Icons.delete_outline,
          AppStrings.actionDelete,
          destructive: true,
        ),
      ],
    ].where((group) => group.isNotEmpty);
    return [
      for (final (index, group) in groups.indexed) ...[
        if (index > 0) menuDivider(context),
        ...group,
      ],
    ];
  }

  /// How the note's kind is shown: its toggle, and a deck of slides' own.
  List<PopupMenuEntry<NoteMenuAction>> _kindItems(BuildContext context) => [
    if (kindToggle case final toggle?)
      _item(context, NoteMenuAction.kindToggle, toggle.icon, toggle.label),
    if (slides) ...[
      _item(
        context,
        NoteMenuAction.present,
        Icons.present_to_all_outlined,
        AppStrings.slidesPresent,
      ),
      if (presenterView)
        _item(
          context,
          NoteMenuAction.presenterView,
          Icons.speaker_notes_outlined,
          AppStrings.slidesPresenterView,
        ),
      _item(
        context,
        NoteMenuAction.markdownPreview,
        Icons.visibility_outlined,
        AppStrings.slidesMarkdownPreview,
      ),
      _item(
        context,
        NoteMenuAction.exportSlides,
        Icons.picture_as_pdf_outlined,
        AppStrings.slidesExportPdf,
      ),
    ],
  ];

  /// What is around the note: its headings, its tags, its links, its tasks.
  List<PopupMenuEntry<NoteMenuAction>> _aroundItems(BuildContext context) => [
    _item(
      context,
      NoteMenuAction.outline,
      Icons.toc,
      AppStrings.outlineTooltip,
    ),
    _item(
      context,
      NoteMenuAction.tags,
      Icons.sell_outlined,
      AppStrings.tagsTitle,
    ),
    _item(
      context,
      NoteMenuAction.links,
      Icons.link_outlined,
      AppStrings.linksToNoteTitle,
    ),
    if (tasks) ...[
      _item(
        context,
        NoteMenuAction.tasks,
        Icons.check_box_outlined,
        AppStrings.tasksForNoteTitle,
      ),
      _item(
        context,
        NoteMenuAction.newTask,
        Icons.add_task_outlined,
        AppStrings.tasksForNoteNew,
      ),
    ],
  ];

  /// Reading the note and writing in it, and the way to every command.
  List<PopupMenuEntry<NoteMenuAction>> _writingItems(BuildContext context) => [
    if (textNote && readsAloud)
      _item(
        context,
        NoteMenuAction.readAloud,
        Icons.record_voice_over_outlined,
        AppStrings.readAloud,
      ),
    if (textNote && !slides) ...[
      _item(
        context,
        NoteMenuAction.typewriter,
        Icons.vertical_align_center,
        typewriter ? AppStrings.typewriterOff : AppStrings.typewriterOn,
      ),
      _item(
        context,
        NoteMenuAction.cheatsheet,
        Icons.menu_book_outlined,
        AppStrings.cheatsheetTitle,
      ),
    ],
    if (palette)
      _item(
        context,
        NoteMenuAction.palette,
        Icons.bolt_outlined,
        AppStrings.commandPaletteTitle,
      ),
  ];

  /// What the note's text can be made into.
  List<PopupMenuEntry<NoteMenuAction>> _makingItems(BuildContext context) => [
    if (textNote) ...[
      if (!slides && tidy)
        _item(
          context,
          NoteMenuAction.format,
          Icons.cleaning_services_outlined,
          AppStrings.formatNoteTitle,
        ),
      if (kindSwitch case final kind?)
        _item(
          context,
          NoteMenuAction.kindSwitch,
          kind == NoteKindSwitch.toShoppingList
              ? Icons.shopping_cart_outlined
              : Icons.checklist,
          kind == NoteKindSwitch.toShoppingList
              ? AppStrings.shoppingListName
              : AppStrings.checklistName,
        ),
      if (makeFlashcards)
        _item(
          context,
          NoteMenuAction.makeFlashcards,
          Icons.style_outlined,
          '${AppStrings.makeFlashcardsTitle}…',
        ),
      _item(
        context,
        NoteMenuAction.convert,
        Icons.transform_outlined,
        AppStrings.convertCommand,
      ),
    ],
    if (recognize)
      _item(
        context,
        NoteMenuAction.recognizeText,
        Icons.document_scanner_outlined,
        AppStrings.ocrRecognizeAction,
      ),
  ];

  /// The note's file: its past versions, its name and its place.
  List<PopupMenuEntry<NoteMenuAction>> _fileItems(BuildContext context) => [
    if (versions) ...[
      _item(
        context,
        NoteMenuAction.history,
        Icons.history,
        AppStrings.noteHistoryTitle,
      ),
      _item(
        context,
        NoteMenuAction.keepVersion,
        Icons.bookmark_border,
        AppStrings.historyKeepAction,
      ),
    ],
    _item(
      context,
      NoteMenuAction.rename,
      Icons.edit_outlined,
      AppStrings.actionRename,
    ),
    _item(
      context,
      NoteMenuAction.move,
      Icons.drive_folder_upload_outlined,
      AppStrings.actionMove,
    ),
  ];

  /// The deck's menu (mockup D5): its own entries, then the note's.
  List<PopupMenuEntry<NoteMenuAction>> _deckItems(BuildContext context) => [
    _item(
      context,
      NoteMenuAction.studyDeck,
      Icons.style_outlined,
      AppStrings.flashcardsStudyDeck,
      enabled: studyEnabled,
    ),
    _item(
      context,
      NoteMenuAction.editMarkdown,
      Icons.edit_outlined,
      AppStrings.flashcardsEditMarkdown,
    ),
    _item(
      context,
      NoteMenuAction.deckColumns,
      Icons.view_column_outlined,
      '${AppStrings.flashcardsColumnsTitle}…',
    ),
    _item(
      context,
      NoteMenuAction.deckReset,
      Icons.restart_alt,
      '${AppStrings.flashcardsResetAction}…',
    ),
    if (palette)
      _item(
        context,
        NoteMenuAction.palette,
        Icons.bolt_outlined,
        AppStrings.commandPaletteTitle,
      ),
    menuDivider(context),
    _item(
      context,
      NoteMenuAction.rename,
      Icons.edit_outlined,
      AppStrings.actionRename,
    ),
    _item(
      context,
      NoteMenuAction.move,
      Icons.drive_folder_upload_outlined,
      AppStrings.actionMove,
    ),
    _item(
      context,
      NoteMenuAction.history,
      Icons.history,
      AppStrings.noteHistoryTitle,
    ),
    _item(
      context,
      NoteMenuAction.keepVersion,
      Icons.bookmark_border,
      AppStrings.historyKeepAction,
    ),
    _item(
      context,
      NoteMenuAction.convert,
      Icons.transform_outlined,
      AppStrings.convertCommand,
    ),
    menuDivider(context),
    _item(
      context,
      NoteMenuAction.delete,
      Icons.delete_outline,
      AppStrings.actionDelete,
      destructive: true,
    ),
  ];

  PopupMenuItem<NoteMenuAction> _item(
    BuildContext context,
    NoteMenuAction action,
    IconData icon,
    String label, {
    bool enabled = true,
    bool destructive = false,
  }) {
    return menuItem(
      context,
      key: Key('note-menu-${action.name}'),
      value: action,
      enabled: enabled,
      child: MenuRow(
        icon: icon,
        label: label,
        color: destructive ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }
}
