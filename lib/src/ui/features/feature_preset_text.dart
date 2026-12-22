/// How the presets are named on the Features screen (#1109): the chip with
/// its icon, and for a library being created the card with its line under
/// the name.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/feature_preset.dart';
import 'package:niman/src/ui/strings.dart';

/// [preset]'s name in the language in use.
String featurePresetName(FeaturePreset preset) => switch (preset) {
  FeaturePreset.everything => AppStrings.featurePresetEverything,
  FeaturePreset.writing => AppStrings.featurePresetWriting,
  FeaturePreset.notesOnly => AppStrings.featurePresetNotesOnly,
  FeaturePreset.tasksAndJournal => AppStrings.featurePresetTasks,
};

/// [preset]'s outline icon, which the check takes the place of while the
/// preset is the one selected.
IconData featurePresetIcon(FeaturePreset preset) => switch (preset) {
  FeaturePreset.everything => Icons.apps_outlined,
  FeaturePreset.writing => Icons.edit_outlined,
  FeaturePreset.notesOnly => Icons.description_outlined,
  FeaturePreset.tasksAndJournal => Icons.event_note_outlined,
};

/// What [preset] leaves on, in a few words: the line of its card.
String featurePresetHint(FeaturePreset preset) => switch (preset) {
  FeaturePreset.everything => AppStrings.featurePresetEverythingHint,
  FeaturePreset.writing => AppStrings.featurePresetWritingHint,
  FeaturePreset.notesOnly => AppStrings.featurePresetNotesOnlyHint,
  FeaturePreset.tasksAndJournal => AppStrings.featurePresetTasksHint,
};
