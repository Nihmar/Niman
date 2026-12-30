import 'package:flutter/foundation.dart' show Key;
import 'package:niman/src/activity/activity_choice.dart';
import 'package:niman/src/core/sealed/device_folders.dart';
import 'package:niman/src/core/settings/books_switch.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/library/new_item_folder.dart';
import 'package:niman/src/ui/feature_names.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_search_row.dart';
import 'package:niman/src/ui/settings_search_scope.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/statistics/statistics_labels.dart';
import 'package:niman/src/ui/strings.dart';

/// The settings search's rows of the library's own areas (#104):
/// Folders, Navigation, Features, Journal and calendar, Trash and history,
/// Index and search, Study and Catalogs, in the order the search lists them.
List<SettingsSearchRow> librarySearchRows(SettingsSearchScope scope) {
  final controller = scope.controller;
  final ops = controller.ops;
  return [
    SettingsSearchRow(
      title: AppStrings.newItemLocationTitle,
      rowKey: SettingsKeys.newItemLocation,
      value: () async =>
          switch (await controller.librarySettings.newItemLocation) {
            NewItemLocation.libraryRoot => AppStrings.newItemLocationRoot,
            NewItemLocation.openNoteFolder =>
              AppStrings.newItemLocationOpenNote,
          },
      areaId: SettingsAreaId.folders,
    ),
    SettingsSearchRow(
      title: AppStrings.listFolderTitle,
      rowKey: SettingsKeys.listFolder,
      value: () async => ops == null ? null : await ops.listNoteFolder,
      areaId: SettingsAreaId.folders,
    ),
    SettingsSearchRow(
      title: AppStrings.templateFolderTitle,
      rowKey: SettingsKeys.templateFolder,
      value: () async => ops == null ? null : await ops.templateFolder,
      areaId: SettingsAreaId.folders,
    ),
    SettingsSearchRow(
      title: AppStrings.templateHelpTitle,
      rowKey: SettingsKeys.templateHelp,
      areaId: SettingsAreaId.folders,
    ),
    SettingsSearchRow(
      title: AppStrings.attachmentsFolderTitle,
      rowKey: SettingsKeys.attachmentsFolder,
      value: () async => ops == null ? null : await ops.attachmentsFolder,
      areaId: SettingsAreaId.folders,
    ),
    if (scope.managesAttachments)
      SettingsSearchRow(
        title: AppStrings.attachmentsManage,
        rowKey: SettingsKeys.attachmentsManage,
        areaId: SettingsAreaId.folders,
      ),
    SettingsSearchRow(
      title: AppStrings.annotationsFolderTitle,
      rowKey: SettingsKeys.annotationsFolder,
      value: () async => ops == null ? null : await ops.annotationsFolder,
      areaId: SettingsAreaId.folders,
    ),
    SettingsSearchRow(
      title: AppStrings.captureFolderTitle,
      rowKey: SettingsKeys.captureFolder,
      value: () async => ops == null ? null : await ops.captureFolder,
      areaId: SettingsAreaId.folders,
    ),
    SettingsSearchRow(
      title: AppStrings.projectsFolderTitle,
      rowKey: SettingsKeys.projectsFolder,
      value: () async => ops == null ? null : await ops.projectsFolder,
      areaId: SettingsAreaId.folders,
    ),
    SettingsSearchRow(
      title: AppStrings.exportOpensInTitle,
      rowKey: SettingsKeys.exportFolder,
      value: () async => AppStrings.exportFolderName(
        await scope.controller.librarySettings.exportFolder,
      ),
      areaId: SettingsAreaId.folders,
    ),
    SettingsSearchRow(
      title: AppStrings.quickNoteTitle,
      rowKey: SettingsKeys.quickNote,
      value: () async => ops == null
          ? null
          : (await ops.quickNotePath) ?? AppStrings.quickNoteUnset,
      areaId: SettingsAreaId.folders,
    ),
    SettingsSearchRow(
      title: AppStrings.libraryPathTitle,
      areaId: SettingsAreaId.folders,
      rowKey: SettingsKeys.libraryPath,
      value: () async => controller.root,
    ),
    SettingsSearchRow(
      title: AppStrings.navigationScopeDevice,
      rowKey: SettingsKeys.navigationScope,
      value: () async => ops == null
          ? null
          : scope.onOff(on: (await ops.navigation).device != null),
      areaId: SettingsAreaId.navigation,
    ),
    SettingsSearchRow(
      title: AppStrings.navigationStart,
      rowKey: SettingsKeys.navigationStart,
      value: () async {
        if (ops == null) return null;
        final navigation = await ops.navigation;
        return startLabel(
          navigation.device ?? navigation.library ?? const NavigationLayout(),
        );
      },
      areaId: SettingsAreaId.navigation,
    ),
    SettingsSearchRow(
      title: AppStrings.navigationPhoneBar,
      rowKey: SettingsKeys.navigationPhoneBar,
      areaId: SettingsAreaId.navigation,
    ),
    for (final (title, key) in [
      (AppStrings.sealKeep, 'seal-keep'),
      if (DeviceFolders.sealedLibrary != null) ...[
        (AppStrings.sealLock, 'seal-lock'),
        (AppStrings.sealChange, 'seal-change'),
        (AppStrings.sealStop, 'seal-stop'),
      ],
    ])
      SettingsSearchRow(
        title: title,
        rowKey: Key(key),
        areaId: SettingsAreaId.encryption,
      ),
    // The switches of Features (#1109): found by their names, and opened
    // with their row flashed. The value is what the library does, so a
    // child whose parent is off reads Off.
    for (final feature in LibraryFeature.values)
      SettingsSearchRow(
        title: featureName(feature),
        rowKey: SettingsKeys.featureRow(feature),
        value: () async => scope.onOff(
          on: controller.librarySettings.features.value.isOn(feature),
        ),
        areaId: SettingsAreaId.features,
      ),
    SettingsSearchRow(
      title: AppStrings.journalFolderTitle,
      rowKey: SettingsKeys.journalFolder,
      value: () async => ops == null ? null : (await ops.journal).folder,
      areaId: SettingsAreaId.journal,
    ),
    SettingsSearchRow(
      title: AppStrings.journalEntryNameTitle,
      rowKey: SettingsKeys.journalEntryName,
      value: () async => ops == null ? null : (await ops.journal).entryName,
      areaId: SettingsAreaId.journal,
    ),
    SettingsSearchRow(
      title: AppStrings.journalTemplateTitle,
      rowKey: SettingsKeys.journalTemplate,
      value: () async => ops == null
          ? null
          : (await ops.journal).template ?? AppStrings.journalTemplateNone,
      areaId: SettingsAreaId.journal,
    ),
    SettingsSearchRow(
      title: AppStrings.journalDayStartTitle,
      rowKey: SettingsKeys.journalDayStart,
      areaId: SettingsAreaId.journal,
    ),
    SettingsSearchRow(
      title: AppStrings.journalCalendarNewTabTitle,
      rowKey: SettingsKeys.journalCalendarNewTab,
      value: () async => ops == null
          ? null
          : scope.onOff(on: (await ops.journal).calendarNewTab),
      areaId: SettingsAreaId.journal,
    ),
    SettingsSearchRow(
      title: AppStrings.journalEventTimesTitle,
      rowKey: SettingsKeys.journalEventTimes,
      value: () async => ops == null
          ? null
          : (await ops.journal).clockTimes
          ? AppStrings.journalEventTimesClock
          : AppStrings.journalEventTimesWritten,
      areaId: SettingsAreaId.journal,
    ),
    SettingsSearchRow(
      title: AppStrings.icsImportTitle,
      keywords: 'ICS',
      rowKey: SettingsKeys.icsImport,
      areaId: SettingsAreaId.journal,
    ),
    SettingsSearchRow(
      title: AppStrings.icsExportTitle,
      keywords: 'ICS',
      rowKey: SettingsKeys.icsExport,
      areaId: SettingsAreaId.journal,
    ),
    SettingsSearchRow(
      title: AppStrings.reminderShowTokensTitle,
      keywords:
          '${AppStrings.settingsSectionReminders}, '
          '${AppStrings.settingsWordsReminders}',
      rowKey: SettingsKeys.reminderShowTokens,
      value: () async =>
          scope.onOff(on: await controller.librarySettings.reminderShowTokens),
      areaId: SettingsAreaId.journal,
    ),
    SettingsSearchRow(
      title: AppStrings.trashUseTitle,
      rowKey: SettingsKeys.trash,
      value: () async =>
          ops == null ? null : scope.onOff(on: await ops.trashEnabled),
      areaId: SettingsAreaId.trashHistory,
    ),
    SettingsSearchRow(
      title: AppStrings.trashAutoEmptyTitle,
      rowKey: SettingsKeys.trashAutoEmpty,
      value: () async => AppStrings.trashAutoEmptyValue(
        await controller.librarySettings.trashAutoEmptyDays,
      ),
      areaId: SettingsAreaId.trashHistory,
    ),
    SettingsSearchRow(
      title: AppStrings.searchBooksTitle,
      keywords: 'PDF, EPUB',
      rowKey: SettingsKeys.searchBooks,
      value: () async => scope.onOff(
        on: controller.librarySettings.searchBooks.value == BooksSwitch.on,
      ),
      areaId: SettingsAreaId.searchIndex,
    ),
    SettingsSearchRow(
      title: AppStrings.reindexTitle,
      keywords: AppStrings.settingsWordsIndex,
      rowKey: SettingsKeys.reindex,
      areaId: SettingsAreaId.searchIndex,
    ),
    SettingsSearchRow(
      title: AppStrings.rebuildIndexTitle,
      keywords: AppStrings.settingsWordsIndex,
      rowKey: SettingsKeys.rebuildIndex,
      areaId: SettingsAreaId.searchIndex,
    ),
    SettingsSearchRow(
      title: AppStrings.catalogDownloadFolderTitle,
      rowKey: SettingsKeys.booksFolder,
      value: () async {
        final folder =
            await controller.librarySettings.books?.downloads.folder
                .current() ??
            '';
        return folder.isEmpty ? AppStrings.booksFolderDefault : folder;
      },
      areaId: SettingsAreaId.catalogs,
    ),
    SettingsSearchRow(
      title: AppStrings.shelfAddCatalog,
      rowKey: SettingsKeys.catalogs,
      areaId: SettingsAreaId.catalogs,
    ),
    SettingsSearchRow(
      title: AppStrings.settingsNewCardsPerDay,
      rowKey: SettingsKeys.newCardsPerDay,
      value: () async => '${await controller.librarySettings.newCardsPerDay}',
      areaId: SettingsAreaId.study,
    ),
    SettingsSearchRow(
      title: AppStrings.settingsSuspendLeeches,
      rowKey: SettingsKeys.suspendLeeches,
      value: () async =>
          scope.onOff(on: await controller.librarySettings.suspendLeeches),
      areaId: SettingsAreaId.study,
    ),
    SettingsSearchRow(
      title: AppStrings.settingsResetAllReviews,
      rowKey: SettingsKeys.resetAllReviews,
      areaId: SettingsAreaId.study,
    ),
    for (final kind in ActivityKind.values)
      SettingsSearchRow(
        title: activityKindText(kind).$1,
        rowKey: SettingsKeys.recorded(kind),
        value: () async => scope.onOff(
          on:
              controller.librarySettings.activity?.rules.value.choice?.on
                  .contains(kind) ??
              false,
        ),
        areaId: SettingsAreaId.statistics,
      ),
    SettingsSearchRow(
      title: AppStrings.statisticsGoalBooks,
      rowKey: SettingsKeys.goalBooks,
      areaId: SettingsAreaId.statistics,
    ),
    SettingsSearchRow(
      title: AppStrings.statisticsGoalMinutes,
      rowKey: SettingsKeys.goalMinutes,
      areaId: SettingsAreaId.statistics,
    ),
    SettingsSearchRow(
      title: AppStrings.historyVersionsTitle,
      rowKey: SettingsKeys.historyVersions,
      value: () async => AppStrings.historyVersionsValue(
        await controller.librarySettings.historyVersions,
      ),
      areaId: SettingsAreaId.trashHistory,
    ),
    SettingsSearchRow(
      title: AppStrings.historyIntervalTitle,
      areaId: SettingsAreaId.trashHistory,
      rowKey: SettingsKeys.historyInterval,
      value: () async => AppStrings.historyIntervalValue(
        await controller.librarySettings.historyIntervalMinutes,
      ),
    ),
    // The way into the trash, where what is in it is deleted for good.
    SettingsSearchRow(
      title: AppStrings.trashOpenTitle,
      areaId: SettingsAreaId.trashHistory,
      rowKey: SettingsKeys.openTrash,
      keywords:
          '${AppStrings.trashDeletePermanently}, '
          '${AppStrings.trashEmptyAction}',
    ),
  ];
}
