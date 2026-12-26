import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// What a project type is made of (#1601): open for who has changed none yet,
/// a line to press for who has.
final class TypeIntro extends StatelessWidget {
  /// Says it, [open] or folded.
  const new({required this.open, super.key});

  /// Whether it starts open.
  final bool open;

  @override
  Widget build(BuildContext context) => Card.outlined(
    margin: const EdgeInsets.only(bottom: 8),
    clipBehavior: Clip.antiAlias,
    child: ExpansionTile(
      key: const Key('type-intro'),
      initiallyExpanded: open,
      shape: const Border(),
      title: Text(AppStrings.typeIntro),
      children: [
        for (final (icon, name, says) in [
          (
            Icons.dashboard_outlined,
            AppStrings.projectOverview,
            AppStrings.typeIntroOverview,
          ),
          (
            Icons.description_outlined,
            AppStrings.typeIntroKinds,
            AppStrings.typeIntroKindsHint,
          ),
          (
            Icons.list_alt_outlined,
            AppStrings.frontmatterTitle,
            AppStrings.typeIntroFieldsHint,
          ),
        ])
          ListTile(
            dense: true,
            leading: Icon(icon),
            title: Text(name),
            subtitle: Text(says),
          ),
      ],
    ),
  );
}
