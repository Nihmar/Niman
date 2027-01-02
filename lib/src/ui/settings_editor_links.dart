import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/strings.dart';

/// The Editor area's Links section: whether a link previews its note (#846),
/// the format the link button inserts, and what a rename or a move does to
/// the links pointing at what moved (#848).
final class SettingsEditorLinks extends StatelessWidget {
  /// Creates the section for the current [linkPreview], [linkType] and
  /// [linkUpdate].
  const new({
    required this.linkPreview,
    required this.linkType,
    required this.linkUpdate,
    required this.onLinkPreview,
    required this.onLinkType,
    required this.onLinkUpdate,
    super.key,
  });

  /// Whether a link shows what it points at.
  final bool linkPreview;

  /// The link format the editor's link button inserts.
  final LinkType linkType;

  /// What a rename or a move does to the links pointing at what moved.
  final LinkUpdate linkUpdate;

  /// Persists link previews.
  final ValueChanged<bool> onLinkPreview;

  /// Persists the link format chosen.
  final ValueChanged<LinkType> onLinkType;

  /// Persists the link update chosen.
  final ValueChanged<LinkUpdate> onLinkUpdate;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsSection(AppStrings.cheatLinks, scope: SettingsScope.library),
        HighlightRow(
          key: SettingsKeys.linkPreview,
          child: SettingsSwitchRow(
            title: AppStrings.linkPreviewTitle,
            description: AppStrings.linkPreviewSubtitle,
            value: linkPreview,
            onChanged: onLinkPreview,
          ),
        ),
        HighlightRow(
          key: SettingsKeys.linkType,
          child: SettingsValueRow(
            title: AppStrings.linkTypeTitle,
            subtitle: AppStrings.linkTypeSubtitle,
            value: switch (linkType) {
              LinkType.wikilink => AppStrings.linkTypeWikilink,
              LinkType.markdown => AppStrings.linkTypeMarkdown,
            },
            choice: true,
            onTap: () => unawaited(_chooseLinkType(context)),
          ),
        ),
        HighlightRow(
          key: SettingsKeys.linkUpdate,
          child: SettingsValueRow(
            title: AppStrings.linkUpdateTitle,
            subtitle: AppStrings.linkUpdateSubtitle,
            value: switch (linkUpdate) {
              LinkUpdate.automatic => AppStrings.linkUpdateAutomatic,
              LinkUpdate.ask => AppStrings.linkUpdateAsk,
              LinkUpdate.never => AppStrings.linkUpdateNever,
            },
            choice: true,
            onTap: () => unawaited(_chooseLinkUpdate(context)),
          ),
        ),
      ],
    );
  }

  /// Asks for the link format the editor's link button inserts.
  Future<void> _chooseLinkType(BuildContext context) async {
    final type = await showSettingsChoice<LinkType>(
      context,
      dialogKey: const Key('link-type-dialog'),
      title: AppStrings.linkTypeTitle,
      subtitle: AppStrings.linkTypeSubtitle,
      current: linkType,
      options: [
        SettingsOption(LinkType.wikilink, AppStrings.linkTypeWikilink),
        SettingsOption(LinkType.markdown, AppStrings.linkTypeMarkdown),
      ],
    );
    if (type != null) onLinkType(type);
  }

  /// Asks what a rename or a move does to the links pointing at what
  /// moved (#848).
  Future<void> _chooseLinkUpdate(BuildContext context) async {
    final mode = await showSettingsChoice<LinkUpdate>(
      context,
      dialogKey: const Key('link-update-dialog'),
      title: AppStrings.linkUpdateTitle,
      subtitle: AppStrings.linkUpdateSubtitle,
      current: linkUpdate,
      options: [
        SettingsOption(LinkUpdate.automatic, AppStrings.linkUpdateAutomatic),
        SettingsOption(LinkUpdate.ask, AppStrings.linkUpdateAsk),
        SettingsOption(LinkUpdate.never, AppStrings.linkUpdateNever),
      ],
    );
    if (mode != null) onLinkUpdate(mode);
  }
}
