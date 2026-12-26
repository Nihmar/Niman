import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/views/view_block.dart';
import 'package:niman/src/views/view_find.dart';

/// What a way of showing the notes is called.
String viewShowName(ViewShow show) => switch (show) {
  ViewShow.table => AppStrings.toolbarTable,
  ViewShow.cards => AppStrings.whiteboardCards,
  ViewShow.columns => AppStrings.toolbarColumns,
  ViewShow.counts => AppStrings.viewCounts,
  ViewShow.progress => AppStrings.courseProgress,
  ViewShow.projects => AppStrings.featureNameProjects,
  ViewShow.chapters => AppStrings.shelfSortChapters,
  ViewShow.timeline => AppStrings.timelineTitle,
  ViewShow.checks => AppStrings.overviewChecks,
};

/// What it shows, in a line.
String viewShowHint(ViewShow show) => switch (show) {
  ViewShow.table => AppStrings.viewHintTable,
  ViewShow.cards => AppStrings.viewHintCards,
  ViewShow.columns => AppStrings.viewHintColumns,
  ViewShow.counts => AppStrings.viewHintCounts,
  ViewShow.progress => AppStrings.viewHintProgress,
  ViewShow.projects => AppStrings.viewHintProjects,
  ViewShow.chapters => AppStrings.viewHintChapters,
  ViewShow.timeline => AppStrings.viewHintTimeline,
  ViewShow.checks => AppStrings.viewHintChecks,
};

/// What a condition says between the property and the value.
String viewTestName(ViewTest test) => switch (test) {
  ViewTest.equals => AppStrings.viewIs,
  ViewTest.differs => AppStrings.viewIsNot,
  ViewTest.has => AppStrings.viewHas,
  ViewTest.lacks => AppStrings.viewLacks,
};
