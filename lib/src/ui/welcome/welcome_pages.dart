/// The welcome deck's pages (#266): title, body, drawing and what each one
/// names, in one table so the order and the copy are reviewable here.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/ui/features/feature_row_text.dart';
import 'package:niman/src/ui/strings.dart';

/// Something a page names under its prose, as the app calls it.
typedef WelcomePoint = ({IconData icon, String label});

/// One page of the deck.
final class WelcomePage {
  /// Creates a page.
  const new({
    required this.drawing,
    required this.title,
    required this.body,
    required this.points,
  });

  /// The asset of the page's drawing: no words in it, so none to translate.
  /// Drawn from `docs/design/welcome/drawings/`.
  final String drawing;

  /// The page's heading.
  final String title;

  /// The page's prose.
  final String body;

  /// The features the page is about. They wear the names they have
  /// elsewhere in the app, which is what makes them findable later.
  final List<WelcomePoint> points;
}

/// The pages, in order, grouped by what one does with the app and the same
/// on every platform. The question is not here: it is not prose.
List<WelcomePage> welcomePages() => [
  WelcomePage(
    drawing: 'assets/welcome/files.webp',
    title: AppStrings.welcomeNotesTitle,
    body: AppStrings.welcomeNotesBody,
    points: [
      (
        icon: featureIcon(LibraryFeature.search),
        label: AppStrings.featureNameSearch,
      ),
      (icon: Icons.sync, label: AppStrings.settingsSectionSync),
      (icon: Icons.import_export, label: AppStrings.settingsAreaTransfer),
    ],
  ),
  WelcomePage(
    drawing: 'assets/welcome/write.webp',
    title: AppStrings.welcomeModesTitle,
    body: AppStrings.welcomeModesBody,
    points: [
      (icon: Icons.schema_outlined, label: AppStrings.toolbarDiagram),
      (
        icon: featureIcon(LibraryFeature.templates),
        label: AppStrings.featureNameTemplates,
      ),
      (
        icon: featureIcon(LibraryFeature.kindAudio),
        label: AppStrings.featureNameAudio,
      ),
    ],
  ),
  WelcomePage(
    drawing: 'assets/welcome/kinds.webp',
    title: AppStrings.welcomeKindsTitle,
    body: AppStrings.welcomeKindsBody,
    points: [
      (
        icon: featureIcon(LibraryFeature.kindList),
        label: AppStrings.featureNameLists,
      ),
      (
        icon: featureIcon(LibraryFeature.kindKanban),
        label: AppStrings.featureNameKanban,
      ),
      (
        icon: featureIcon(LibraryFeature.kindFlashcards),
        label: AppStrings.flashcardsName,
      ),
      (
        icon: featureIcon(LibraryFeature.kindSlides),
        label: AppStrings.featureNameSlides,
      ),
    ],
  ),
  WelcomePage(
    drawing: 'assets/welcome/work.webp',
    title: AppStrings.welcomeWorkTitle,
    body: AppStrings.welcomeWorkBody,
    points: [
      (
        icon: featureIcon(LibraryFeature.projects),
        label: AppStrings.featureNameProjects,
      ),
      (
        icon: featureIcon(LibraryFeature.whiteboards),
        label: AppStrings.featureNameWhiteboards,
      ),
      (icon: Icons.menu_book_outlined, label: AppStrings.novelManuscript),
      (icon: Icons.timeline, label: AppStrings.timelineTitle),
    ],
  ),
  WelcomePage(
    drawing: 'assets/welcome/read.webp',
    title: AppStrings.welcomeReadTitle,
    body: AppStrings.welcomeReadBody,
    points: [
      (icon: Icons.collections_bookmark_outlined, label: AppStrings.tabShelf),
      (
        icon: featureIcon(LibraryFeature.annotations),
        label: AppStrings.featureNameAnnotations,
      ),
      (
        icon: featureIcon(LibraryFeature.kindFlashcards),
        label: AppStrings.tabStudy,
      ),
      (icon: featureIcon(LibraryFeature.ocr), label: AppStrings.featureNameOcr),
    ],
  ),
  WelcomePage(
    drawing: 'assets/welcome/days.webp',
    title: AppStrings.welcomeDaysTitle,
    body: AppStrings.welcomeDaysBody,
    points: [
      (icon: featureIcon(LibraryFeature.todo), label: AppStrings.todoTitle),
      (
        icon: featureIcon(LibraryFeature.journal),
        label: AppStrings.featureNameJournal,
      ),
      (icon: featureIcon(LibraryFeature.home), label: AppStrings.tabHome),
      (
        icon: featureIcon(LibraryFeature.statistics),
        label: AppStrings.studyStatsTitle,
      ),
    ],
  ),
];
