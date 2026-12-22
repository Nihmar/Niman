import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/library/new_item_folder.dart';
import 'package:niman/src/lint/lint_rule.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_editor_writing.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_search_row.dart';
import 'package:niman/src/ui/settings_search_scope.dart';
import 'package:niman/src/ui/strings.dart';

/// The settings search's rows of Editor (#104), in the order the search
/// lists them: the spelling's only where [spellCheck] is offered.
List<SettingsSearchRow> editorSearchRows(
  SettingsSearchScope scope, {
  EditorSpellCheck? spellCheck,
}) {
  final settings = scope.controller.librarySettings;
  return [
    SettingsSearchRow(
      title: AppStrings.toolbarSettingsTitle,
      rowKey: SettingsKeys.toolbar,
      areaId: SettingsAreaId.editor,
    ),
    SettingsSearchRow(
      title: AppStrings.editorKindSource,
      areaId: SettingsAreaId.editor,
      rowKey: SettingsKeys.editorSource,
      value: () async => scope.onOff(
        on: (await settings.enabledEditors).contains(EditorKind.source),
      ),
    ),
    SettingsSearchRow(
      title: AppStrings.editorKindWysiwyg,
      areaId: SettingsAreaId.editor,
      rowKey: SettingsKeys.editorWysiwyg,
      value: () async => scope.onOff(
        on: (await settings.enabledEditors).contains(EditorKind.wysiwyg),
      ),
    ),
    SettingsSearchRow(
      title: AppStrings.lineNumbersTitle,
      rowKey: SettingsKeys.lineNumbers,
      value: () async => scope.onOff(on: await settings.lineNumbersEnabled),
      areaId: SettingsAreaId.editor,
    ),
    SettingsSearchRow(
      title: AppStrings.readableLineLengthTitle,
      rowKey: SettingsKeys.readableLineLength,
      value: () async => scope.onOff(on: await settings.readableLineLength),
      areaId: SettingsAreaId.editor,
    ),
    SettingsSearchRow(
      title: AppStrings.noteColumnWidthTitle,
      areaId: SettingsAreaId.editor,
      rowKey: SettingsKeys.noteColumnWidth,
      value: () async =>
          AppStrings.noteColumnWidthValue(await settings.noteColumnWidth),
    ),
    SettingsSearchRow(
      title: AppStrings.typewriterTitle,
      rowKey: SettingsKeys.typewriter,
      value: () async => scope.onOff(on: await settings.typewriter),
      areaId: SettingsAreaId.editor,
    ),
    SettingsSearchRow(
      title: AppStrings.cascadeChecklistTitle,
      rowKey: SettingsKeys.cascadeChecklist,
      value: () async => scope.onOff(on: await settings.cascadeChecklist),
      areaId: SettingsAreaId.editor,
    ),
    SettingsSearchRow(
      title: AppStrings.linkPreviewTitle,
      rowKey: SettingsKeys.linkPreview,
      value: () async => scope.onOff(on: await settings.linkPreview),
      areaId: SettingsAreaId.editor,
    ),
    SettingsSearchRow(
      title: AppStrings.frontmatterPanelTitle,
      keywords: 'frontmatter, YAML, ${AppStrings.settingsWordsProperties}',
      areaId: SettingsAreaId.editor,
      rowKey: SettingsKeys.frontmatterPanel,
      value: () async => scope.onOff(on: await settings.frontmatterPanel),
    ),
    SettingsSearchRow(
      title: AppStrings.convertHtmlOnPasteTitle,
      rowKey: SettingsKeys.convertHtmlOnPaste,
      value: () async => scope.onOff(on: await settings.convertHtmlOnPaste),
      areaId: SettingsAreaId.editor,
    ),
    SettingsSearchRow(
      title: AppStrings.smartTypographyTitle,
      rowKey: SettingsKeys.smartTypography,
      value: () async => scope.onOff(on: await settings.smartTypography),
      areaId: SettingsAreaId.editor,
    ),
    if (offersKeyboardOnOpen)
      SettingsSearchRow(
        title: AppStrings.keyboardOnOpenTitle,
        areaId: SettingsAreaId.editor,
        rowKey: SettingsKeys.keyboardOnOpen,
        value: () async =>
            scope.onOff(on: await settings.editorAutofocusEnabled),
      ),
    SettingsSearchRow(
      title: AppStrings.linkTypeTitle,
      rowKey: SettingsKeys.linkType,
      value: () async => switch (await settings.linkType) {
        LinkType.wikilink => AppStrings.linkTypeWikilink,
        LinkType.markdown => AppStrings.linkTypeMarkdown,
      },
      areaId: SettingsAreaId.editor,
    ),
    SettingsSearchRow(
      title: AppStrings.linkUpdateTitle,
      rowKey: SettingsKeys.linkUpdate,
      value: () async => switch (await settings.linkUpdate) {
        LinkUpdate.automatic => AppStrings.linkUpdateAutomatic,
        LinkUpdate.ask => AppStrings.linkUpdateAsk,
        LinkUpdate.never => AppStrings.linkUpdateNever,
      },
      areaId: SettingsAreaId.editor,
    ),
    SettingsSearchRow(
      title: AppStrings.newItemLocationTitle,
      rowKey: SettingsKeys.newItemLocation,
      value: () async => switch (await settings.newItemLocation) {
        NewItemLocation.libraryRoot => AppStrings.newItemLocationRoot,
        NewItemLocation.openNoteFolder => AppStrings.newItemLocationOpenNote,
      },
      areaId: SettingsAreaId.editor,
    ),
    SettingsSearchRow(
      title: AppStrings.noteTextScaleTitle,
      keywords: AppStrings.settingsWordsTextSize,
      rowKey: SettingsKeys.noteTextScale,
      value: () async =>
          AppStrings.textScaleValue(await settings.noteTextScale),
      areaId: SettingsAreaId.editor,
    ),
    SettingsSearchRow(
      title: AppStrings.sourceFontTitle,
      keywords: [
        'font',
        AppStrings.sourceFontMonospace,
        AppStrings.sourceFontSansSerif,
        AppStrings.sourceFontSerif,
      ].join(', '),
      rowKey: SettingsKeys.sourceFont,
      value: () async => switch (await settings.sourceFont) {
        SourceFont.monospace => AppStrings.sourceFontMonospace,
        SourceFont.sansSerif => AppStrings.sourceFontSansSerif,
        SourceFont.serif => AppStrings.sourceFontSerif,
      },
      areaId: SettingsAreaId.editor,
    ),
    SettingsSearchRow(
      title: AppStrings.indentWidthTitle,
      rowKey: SettingsKeys.indentWidth,
      value: () async =>
          AppStrings.indentWidthValue(await settings.indentWidth),
      areaId: SettingsAreaId.editor,
    ),
    SettingsSearchRow(
      title: AppStrings.tidyOnCloseTitle,
      rowKey: SettingsKeys.tidyOnClose,
      value: () async => scope.onOff(on: await settings.tidyOnClose),
      areaId: SettingsAreaId.editor,
    ),
    SettingsSearchRow(
      title: AppStrings.lintRulesTitle,
      keywords: 'lint',
      rowKey: SettingsKeys.lintRules,
      value: () async {
        final off = await settings.lintRulesOff;
        return AppStrings.lintRulesValue(
          LintRule.values.length - off.length,
          LintRule.values.length,
        );
      },
      areaId: SettingsAreaId.editor,
    ),
    if (spellCheck case final spell? when spell.offered) ...[
      SettingsSearchRow(
        title: AppStrings.settingsSpellCheckTitle,
        keywords: AppStrings.settingsWordsSpelling,
        areaId: SettingsAreaId.editor,
        rowKey: SettingsKeys.spellCheck,
        value: () async => scope.onOff(on: spell.enabled),
      ),
      SettingsSearchRow(
        title: AppStrings.spellCheckDictionaryTitle,
        keywords: AppStrings.settingsWordsSpelling,
        areaId: SettingsAreaId.editor,
        rowKey: SettingsKeys.spellDictionary,
        value: () async {
          final dictionaries = await settings.spellDictionaries;
          return dictionaries.isEmpty
              ? AppStrings.spellCheckDictionarySystem
              : dictionaries.join(', ');
        },
      ),
    ],
  ];
}
