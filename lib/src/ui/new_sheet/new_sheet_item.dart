/// What the phone's **New** sheet offers: the six things done most as tiles,
/// the rest as rows, each with its icon and its name, and the ones whose
/// feature the library has off left out.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/ui/strings.dart';

/// One thing the sheet makes.
enum NewSheetItem {
  /// A plain note.
  note,

  /// A note from a template.
  template,

  /// A task.
  task,

  /// An event of the calendar.
  event,

  /// Today's journal entry.
  journal,

  /// The quick note.
  quickNote,

  /// A list note.
  list,

  /// A voice note.
  voice,

  /// A board.
  board,

  /// A whiteboard.
  whiteboard,

  /// A flashcard deck.
  flashcards,

  /// A slides note.
  slides,

  /// A web page captured as a note.
  webPage,

  /// A folder.
  folder,
}

/// One entry of the sheet.
typedef NewSheetEntry = ({
  NewSheetItem item,
  String key,
  IconData icon,
  String label,
  bool tile,
});

/// The key each entry has, the one the same entry has in the other create
/// menus.
const Map<NewSheetItem, String> _keys = {
  NewSheetItem.note: 'new-note-action',
  NewSheetItem.template: 'new-from-template-action',
  NewSheetItem.task: 'new-task-action',
  NewSheetItem.event: 'new-event-action',
  NewSheetItem.journal: 'journal-today-action',
  NewSheetItem.quickNote: 'new-quick-note-action',
  NewSheetItem.list: 'new-list-note-action',
  NewSheetItem.voice: 'new-audio-note-action',
  NewSheetItem.board: 'new-kanban-action',
  NewSheetItem.whiteboard: 'new-whiteboard-action',
  NewSheetItem.flashcards: 'new-flashcards-action',
  NewSheetItem.slides: 'new-slides-action',
  NewSheetItem.webPage: 'capture-web-page-action',
  NewSheetItem.folder: 'new-folder-action',
};

/// The sheet's entries for a library with [features], tiles first, in the
/// order they are drawn; what a feature that is off makes is not among them.
List<NewSheetEntry> newSheetEntries(Features features) {
  bool on(LibraryFeature feature) => features.isOn(feature);
  final entries = <NewSheetEntry>[
    (
      item: NewSheetItem.note,
      key: _keys[NewSheetItem.note]!,
      icon: Icons.note_add_outlined,
      label: AppStrings.newNoteTitle,
      tile: true,
    ),
    if (on(LibraryFeature.templates))
      (
        item: NewSheetItem.template,
        key: _keys[NewSheetItem.template]!,
        icon: Icons.file_copy_outlined,
        label: AppStrings.newFromTemplateTitle,
        tile: true,
      ),
    if (on(LibraryFeature.todo))
      (
        item: NewSheetItem.task,
        key: _keys[NewSheetItem.task]!,
        icon: Icons.check_box_outlined,
        label: AppStrings.todoAddTooltip,
        tile: true,
      ),
    if (on(LibraryFeature.calendar))
      (
        item: NewSheetItem.event,
        key: _keys[NewSheetItem.event]!,
        icon: Icons.calendar_today_outlined,
        label: AppStrings.calendarNewEvent,
        tile: true,
      ),
    if (on(LibraryFeature.journal))
      (
        item: NewSheetItem.journal,
        key: _keys[NewSheetItem.journal]!,
        icon: Icons.today_outlined,
        label: AppStrings.journalFabToday,
        tile: true,
      ),
    if (on(LibraryFeature.quickNote))
      (
        item: NewSheetItem.quickNote,
        key: _keys[NewSheetItem.quickNote]!,
        icon: Icons.edit_outlined,
        label: AppStrings.quickNoteTitle,
        tile: true,
      ),
    if (on(LibraryFeature.kindList))
      (
        item: NewSheetItem.list,
        key: _keys[NewSheetItem.list]!,
        icon: Icons.checklist_outlined,
        label: AppStrings.newListNoteTitle,
        tile: false,
      ),
    if (on(LibraryFeature.kindAudio))
      (
        item: NewSheetItem.voice,
        key: _keys[NewSheetItem.voice]!,
        icon: Icons.mic_outlined,
        label: AppStrings.newAudioNoteTitle,
        tile: false,
      ),
    if (on(LibraryFeature.kindKanban))
      (
        item: NewSheetItem.board,
        key: _keys[NewSheetItem.board]!,
        icon: Icons.view_kanban_outlined,
        label: AppStrings.newKanbanTitle,
        tile: false,
      ),
    if (on(LibraryFeature.whiteboards))
      (
        item: NewSheetItem.whiteboard,
        key: _keys[NewSheetItem.whiteboard]!,
        icon: Icons.dashboard_outlined,
        label: AppStrings.newWhiteboardTitle,
        tile: false,
      ),
    if (on(LibraryFeature.kindFlashcards))
      (
        item: NewSheetItem.flashcards,
        key: _keys[NewSheetItem.flashcards]!,
        icon: Icons.style_outlined,
        label: AppStrings.newFlashcardsTitle,
        tile: false,
      ),
    if (on(LibraryFeature.kindSlides))
      (
        item: NewSheetItem.slides,
        key: _keys[NewSheetItem.slides]!,
        icon: Icons.slideshow_outlined,
        label: AppStrings.newSlidesTitle,
        tile: false,
      ),
    if (on(LibraryFeature.capture))
      (
        item: NewSheetItem.webPage,
        key: _keys[NewSheetItem.webPage]!,
        icon: Icons.language_outlined,
        label: AppStrings.captureWebPage,
        tile: false,
      ),
    (
      item: NewSheetItem.folder,
      key: _keys[NewSheetItem.folder]!,
      icon: Icons.create_new_folder_outlined,
      label: AppStrings.newFolderTitle,
      tile: false,
    ),
  ];
  return entries;
}
