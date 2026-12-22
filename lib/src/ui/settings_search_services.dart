import 'package:niman/src/ocr/ocr_installation.dart';
import 'package:niman/src/transcription/transcription_models.dart';
import 'package:niman/src/ui/ocr/ocr_settings_section.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_search_row.dart';
import 'package:niman/src/ui/settings_search_scope.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/sync/sync_labels.dart';
import 'package:niman/src/ui/transcription/transcription_settings_section.dart';

/// The settings search's rows of Reminders, Text recognition,
/// Transcription and Sync (#104), in the order the search lists them:
/// text recognition's only with an [ocr], transcription's only with
/// [transcription] models, and sync's only when the library syncs.
List<SettingsSearchRow> serviceSearchRows(
  SettingsSearchScope scope, {
  required OcrInstallation? ocr,
  required TranscriptionModels? transcription,
}) {
  final controller = scope.controller;
  return [
    SettingsSearchRow(
      title: AppStrings.reminderShowTokensTitle,
      rowKey: SettingsKeys.reminderShowTokens,
      value: () async =>
          scope.onOff(on: await controller.librarySettings.reminderShowTokens),
      areaId: SettingsAreaId.reminders,
    ),
    if (ocr case final ocr?) ...[
      SettingsSearchRow(
        title: AppStrings.ocrQualityTitle,
        rowKey: SettingsKeys.ocrQuality,
        value: () async => ocrQualityLabel(ocr.settings.quality),
        areaId: SettingsAreaId.textRecognition,
      ),
      SettingsSearchRow(
        title: AppStrings.ocrLanguageTitle,
        rowKey: SettingsKeys.ocrLanguage,
        value: () async => ocr.defaultLanguage().native,
        areaId: SettingsAreaId.textRecognition,
      ),
      SettingsSearchRow(
        title: AppStrings.ocrAlsoTitle,
        rowKey: SettingsKeys.ocrAlso,
        value: () async => ocr.alsoLanguage()?.native ?? AppStrings.ocrAlsoNone,
        areaId: SettingsAreaId.textRecognition,
      ),
    ],
    if (transcription case final models?) ...[
      SettingsSearchRow(
        title: AppStrings.transcriptionModelTitle,
        rowKey: SettingsKeys.transcriptionModel,
        value: () async {
          final model = models.defaultModel;
          return model == null
              ? AppStrings.transcriptionModelNone
              : AppStrings.transcriptionModelName(model);
        },
        areaId: SettingsAreaId.transcription,
      ),
      SettingsSearchRow(
        title: AppStrings.transcriptionLanguageTitle,
        areaId: SettingsAreaId.transcription,
        rowKey: SettingsKeys.transcriptionLanguage,
        value: () async => TranscriptionSettingsSection.languageLabel(
          models.settings.language,
        ),
      ),
    ],
    // The rows of the sync page once the library has its server; until then
    // the page is the form, which the area itself answers for.
    if (controller.sync case final sync?)
      if (sync.status.destination case final destination?) ...[
        SettingsSearchRow(
          title: AppStrings.syncAutoTitle,
          areaId: SettingsAreaId.sync,
          rowKey: SettingsKeys.syncAuto,
          value: () async => scope.onOff(on: destination.autoSync),
        ),
        SettingsSearchRow(
          title: AppStrings.syncIntervalTitle,
          areaId: SettingsAreaId.sync,
          rowKey: SettingsKeys.syncInterval,
          value: () async => syncIntervalLabel(destination.intervalSeconds),
        ),
        if (sync.offersWifiOnly)
          SettingsSearchRow(
            title: AppStrings.syncWifiOnlyTitle,
            areaId: SettingsAreaId.sync,
            rowKey: SettingsKeys.syncWifiOnly,
            value: () async => scope.onOff(on: destination.wifiOnly),
          ),
        SettingsSearchRow(
          title: AppStrings.syncServerRow,
          areaId: SettingsAreaId.sync,
          rowKey: SettingsKeys.syncServer,
        ),
        SettingsSearchRow(
          title: AppStrings.syncRetestTitle,
          areaId: SettingsAreaId.sync,
          rowKey: SettingsKeys.syncRetest,
        ),
        if (destination.trustedCertFingerprint != null)
          SettingsSearchRow(
            title: AppStrings.syncCertTrustedTitle,
            areaId: SettingsAreaId.sync,
            rowKey: SettingsKeys.syncForgetCertificate,
          ),
        SettingsSearchRow(
          title: AppStrings.syncDisconnectTitle,
          areaId: SettingsAreaId.sync,
          rowKey: SettingsKeys.syncDisconnect,
        ),
      ],
  ];
}
