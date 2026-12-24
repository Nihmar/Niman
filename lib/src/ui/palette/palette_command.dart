/// The command palette's commands (#155): the app's own [AppCommand]s,
/// named the way Obsidian and VS Code both name theirs — `Group: Verb`,
/// so an alphabetical list groups itself — and ending in `…` when they
/// ask something before they act.
///
/// A new feature is reached by adding an [AppCommand] and its handler;
/// the palette lists it with no chrome of its own.
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/key_map.dart';
import 'package:niman/src/ui/strings.dart';

/// The group a command's name starts with.
enum PaletteGroup {
  /// The note: new ones, and the one on screen.
  note,

  /// How the note is edited and shown.
  editor,

  /// The window: panes, tabs, panels.
  view,

  /// The library as a whole.
  library,

  /// The journal (#7).
  journal,

  /// The app's places.
  goTo,
}

/// The group [command] belongs to; null for the ones named on their own
/// (the palette and Go to note, whose names say it already).
PaletteGroup? paletteGroup(AppCommand command) => switch (command) {
  AppCommand.newNote ||
  AppCommand.newListNote ||
  AppCommand.newAudioNote ||
  AppCommand.newSlides ||
  AppCommand.newFlashcards ||
  AppCommand.newKanban ||
  AppCommand.newWhiteboard ||
  AppCommand.newTodo ||
  AppCommand.newTaskForNote ||
  AppCommand.captureWebPage ||
  AppCommand.quickNote ||
  AppCommand.renameNote ||
  AppCommand.moveNote ||
  AppCommand.deleteNote ||
  AppCommand.noteHistory ||
  AppCommand.openFile ||
  AppCommand.exportNote ||
  AppCommand.recognizeText ||
  AppCommand.readAloud ||
  AppCommand.closeTab ||
  AppCommand.reopenClosedTab => PaletteGroup.note,
  AppCommand.togglePreview ||
  AppCommand.presentSlides ||
  AppCommand.presenterView ||
  AppCommand.studyDeck ||
  AppCommand.deckColumns ||
  AppCommand.deckReset ||
  AppCommand.makeFlashcards ||
  AppCommand.switchEditor ||
  AppCommand.typewriterMode ||
  AppCommand.formatNote ||
  AppCommand.formatPanel ||
  AppCommand.expandSelection ||
  AppCommand.shrinkSelection ||
  AppCommand.goToHeading ||
  AppCommand.goToLine ||
  AppCommand.nextHeading ||
  AppCommand.previousHeading ||
  AppCommand.toggleFold ||
  AppCommand.foldAll ||
  AppCommand.unfoldAll ||
  AppCommand.insertDiagram ||
  AppCommand.editDiagram ||
  AppCommand.insertMindMap ||
  AppCommand.insertColumns ||
  AppCommand.insertEisenhower ||
  AppCommand.convertListToMindMap ||
  AppCommand.moveToTasks ||
  AppCommand.pasteAsMarkdown ||
  AppCommand.insertTemplate ||
  AppCommand.markdownCheck ||
  AppCommand.moveLineUp ||
  AppCommand.moveLineDown ||
  AppCommand.duplicateLineUp ||
  AppCommand.duplicateLineDown ||
  AppCommand.deleteLine ||
  AppCommand.insertLineBelow ||
  AppCommand.insertLineAbove ||
  AppCommand.selectLine ||
  AppCommand.goToMatchingBracket ||
  AppCommand.formatTable ||
  AppCommand.toggleComment ||
  AppCommand.joinLines ||
  AppCommand.changeToUpperCase ||
  AppCommand.changeToLowerCase ||
  AppCommand.changeToTitleCase ||
  AppCommand.sortLinesAscending ||
  AppCommand.sortLinesDescending ||
  AppCommand.markdownCheatsheet => PaletteGroup.editor,
  AppCommand.toggleSidebar ||
  AppCommand.toggleDock ||
  AppCommand.splitRight ||
  AppCommand.splitDown ||
  AppCommand.searchNextHit ||
  AppCommand.searchPreviousHit ||
  AppCommand.zenMode ||
  AppCommand.zoomIn ||
  AppCommand.zoomOut ||
  AppCommand.zoomReset ||
  AppCommand.nextTab ||
  AppCommand.previousTab ||
  AppCommand.noteBack ||
  AppCommand.noteForward ||
  AppCommand.revealInTree => PaletteGroup.view,
  AppCommand.reindexLibrary ||
  AppCommand.exportLibrary ||
  AppCommand.convertEpub ||
  AppCommand.convertHtml ||
  AppCommand.highlightCards ||
  AppCommand.manageAttachments ||
  AppCommand.renameTag ||
  AppCommand.addCatalog ||
  AppCommand.switchLibrary => PaletteGroup.library,
  AppCommand.journalToday ||
  AppCommand.journalPrevious ||
  AppCommand.journalNext ||
  AppCommand.journalCalendar => PaletteGroup.journal,
  AppCommand.focusSearch ||
  AppCommand.tabFiles ||
  AppCommand.tabTodo ||
  AppCommand.tabSearch ||
  AppCommand.tabQuickNote ||
  AppCommand.tabSettings ||
  AppCommand.tabHome ||
  AppCommand.tabStudy ||
  AppCommand.tabShelf ||
  AppCommand.tabJournal ||
  AppCommand.tabStatistics ||
  AppCommand.tabProjects => PaletteGroup.goTo,
  AppCommand.openPalette ||
  AppCommand.goToNote ||
  AppCommand.welcomeTour ||
  AppCommand.welcomeDeck => null,
};

/// Whether [command] asks something before it acts: its name ends in
/// `…`, a different promise from one that just runs.
bool paletteAsks(AppCommand command) => switch (command) {
  AppCommand.newNote ||
  AppCommand.newListNote ||
  AppCommand.newTodo ||
  AppCommand.newTaskForNote ||
  AppCommand.captureWebPage ||
  AppCommand.renameNote ||
  AppCommand.moveNote ||
  AppCommand.deleteNote ||
  AppCommand.exportNote ||
  AppCommand.recognizeText ||
  AppCommand.deckColumns ||
  AppCommand.deckReset ||
  AppCommand.exportLibrary ||
  AppCommand.convertEpub ||
  AppCommand.convertHtml ||
  AppCommand.highlightCards ||
  AppCommand.openFile ||
  AppCommand.goToHeading ||
  AppCommand.goToLine ||
  AppCommand.switchLibrary ||
  AppCommand.addCatalog ||
  AppCommand.insertDiagram => true,
  _ => false,
};

/// [group]'s name, as the palette's names start and the lists head it.
String paletteGroupName(PaletteGroup group) => switch (group) {
  PaletteGroup.note => AppStrings.paletteGroupNote,
  PaletteGroup.editor => AppStrings.paletteGroupEditor,
  PaletteGroup.view => AppStrings.paletteGroupView,
  PaletteGroup.library => AppStrings.paletteGroupLibrary,
  PaletteGroup.journal => AppStrings.paletteGroupJournal,
  PaletteGroup.goTo => AppStrings.paletteGroupGoTo,
};

/// One command as the palette lists it.
@immutable
final class PaletteCommand {
  /// [command], called [name], bound to [binding] when it has a key.
  const new({
    required this.command,
    required this.name,
    this.binding,
    this.keywords = '',
  });

  /// [command] with its palette name; [label] replaces the registry's
  /// own where the state words it better ("Show editor" while the
  /// preview is up).
  factory of(AppCommand command, {String? label}) {
    final group = paletteGroup(command);
    final verb = label ?? appCommandLabel(command);
    final name = group == null ? verb : '${paletteGroupName(group)}: $verb';
    final binding = AppKeyMap.current.value.bindingOf(command);
    return PaletteCommand(
      command: command,
      name: paletteAsks(command) ? '$name…' : name,
      binding: binding,
      keywords: paletteKeywords(command),
    );
  }

  /// What runs.
  final AppCommand command;

  /// What the palette calls it.
  final String name;

  /// Words that find it besides its name: what it was called when it was an
  /// export or a conversion into Markdown (#1548), which the stored shortcuts
  /// and pins still know it by.
  final String keywords;

  /// Its key, shown beside it; null when it has none.
  final ShortcutActivator? binding;
}

/// The old words of the commands Convert replaced, in the language of the app
/// and as the formats are written.
String paletteKeywords(AppCommand command) => switch (command) {
  AppCommand.exportNote || AppCommand.exportLibrary =>
    '${AppStrings.exportTitle} ${AppStrings.exportLibraryTitle} export '
        '${AppStrings.exportFormatMarkdown} ${AppStrings.exportFormatEpub} '
        '${AppStrings.exportFormatPdf} ${AppStrings.exportFormatHtml}',
  AppCommand.convertEpub =>
    '${AppStrings.epubConvertCommand} markdown epub '
        '${AppStrings.exportFormatMarkdown}',
  AppCommand.convertHtml =>
    '${AppStrings.htmlConvertCommand} html markdown epub pdf '
        '${AppStrings.exportFormatMarkdown}',
  _ => '',
};
