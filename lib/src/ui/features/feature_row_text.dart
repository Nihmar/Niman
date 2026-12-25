/// What the Features screen says about a row (#1109): its icon, the line
/// that tells what the feature does, and the one that tells what *off*
/// means.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/ui/strings.dart';

/// [feature]'s outline icon. The same ones the rest of the app draws it with:
/// a filled icon would say a state is on.
///
/// An exhaustive `switch`, like the classifiers: a feature added without an
/// icon does not compile.
IconData featureIcon(LibraryFeature feature) => switch (feature) {
  LibraryFeature.search => Icons.search,
  LibraryFeature.quickNote => Icons.edit_outlined,
  LibraryFeature.templates => Icons.library_books_outlined,
  LibraryFeature.capture => Icons.language_outlined,
  LibraryFeature.todo => Icons.check_box_outlined,
  LibraryFeature.journal => Icons.book_outlined,
  LibraryFeature.calendar => Icons.event_outlined,
  LibraryFeature.kindList => Icons.checklist_outlined,
  LibraryFeature.kindShopping => Icons.shopping_cart_outlined,
  LibraryFeature.kindAudio => Icons.mic_outlined,
  LibraryFeature.transcription => Icons.subtitles_outlined,
  LibraryFeature.kindSlides => Icons.slideshow_outlined,
  LibraryFeature.kindFlashcards => Icons.style_outlined,
  LibraryFeature.kindKanban => Icons.view_kanban_outlined,
  LibraryFeature.whiteboards => Icons.dashboard_outlined,
  LibraryFeature.projects => Icons.account_tree_outlined,
  LibraryFeature.readers => Icons.menu_book_outlined,
  LibraryFeature.annotations => Icons.border_color_outlined,
  LibraryFeature.catalogs => Icons.cloud_outlined,
  LibraryFeature.ocr => Icons.document_scanner_outlined,
  LibraryFeature.home => Icons.home_outlined,
  LibraryFeature.widgets => Icons.widgets_outlined,
  LibraryFeature.statistics => Icons.insert_chart_outlined,
};

/// What [feature] does, as the row says it under the name.
String featureAbout(LibraryFeature feature) => switch (feature) {
  LibraryFeature.search => AppStrings.featureAboutSearch,
  LibraryFeature.quickNote => AppStrings.featureAboutQuickNote,
  LibraryFeature.templates => AppStrings.featureAboutTemplates,
  LibraryFeature.capture => AppStrings.featureAboutCapture,
  LibraryFeature.todo => AppStrings.featureAboutTodo,
  LibraryFeature.journal => AppStrings.featureAboutJournal,
  LibraryFeature.calendar => AppStrings.featureAboutCalendar,
  LibraryFeature.kindList => AppStrings.featureAboutLists,
  LibraryFeature.kindShopping => AppStrings.featureAboutShopping,
  LibraryFeature.kindAudio => AppStrings.featureAboutAudio,
  LibraryFeature.transcription => AppStrings.featureAboutTranscription,
  LibraryFeature.kindSlides => AppStrings.featureAboutSlides,
  LibraryFeature.kindFlashcards => AppStrings.featureAboutFlashcards,
  LibraryFeature.kindKanban => AppStrings.featureAboutKanban,
  LibraryFeature.whiteboards => AppStrings.featureAboutWhiteboards,
  LibraryFeature.projects => AppStrings.featureAboutProjects,
  LibraryFeature.readers => AppStrings.featureAboutReaders,
  LibraryFeature.annotations => AppStrings.featureAboutAnnotations,
  LibraryFeature.catalogs => AppStrings.featureAboutCatalogs,
  LibraryFeature.ocr => AppStrings.featureAboutOcr,
  LibraryFeature.home => AppStrings.featureAboutHome,
  LibraryFeature.widgets => AppStrings.featureAboutWidgets,
  LibraryFeature.statistics => AppStrings.featureAboutStatistics,
};

/// What turning [feature] off means, as the row says it while it is off.
///
/// The note kinds say the same sentence: their notes open as ordinary ones.
String featureOffLine(LibraryFeature feature) => switch (feature) {
  LibraryFeature.search => AppStrings.featureOffSearch,
  LibraryFeature.quickNote => AppStrings.featureOffQuickNote,
  LibraryFeature.templates => AppStrings.featureOffTemplates,
  LibraryFeature.capture => AppStrings.featureOffCapture,
  LibraryFeature.todo => AppStrings.featureOffTodo,
  LibraryFeature.journal => AppStrings.featureOffJournal,
  LibraryFeature.calendar => AppStrings.featureOffCalendar,
  LibraryFeature.kindList ||
  LibraryFeature.kindShopping ||
  LibraryFeature.kindAudio ||
  LibraryFeature.kindSlides ||
  LibraryFeature.kindFlashcards ||
  LibraryFeature.kindKanban ||
  LibraryFeature.whiteboards ||
  LibraryFeature.projects => AppStrings.featureOffKind,
  LibraryFeature.transcription => AppStrings.featureOffTranscription,
  LibraryFeature.readers => AppStrings.featureOffReaders,
  LibraryFeature.annotations => AppStrings.featureOffAnnotations,
  LibraryFeature.catalogs => AppStrings.featureOffCatalogs,
  LibraryFeature.ocr => AppStrings.featureOffOcr,
  LibraryFeature.home => AppStrings.featureOffHome,
  LibraryFeature.widgets => AppStrings.featureOffWidgets,
  LibraryFeature.statistics => AppStrings.featureOffStatistics,
};
