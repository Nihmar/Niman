import 'package:flutter/material.dart';
import 'package:niman/src/core/files.dart' show sanitizeName;
import 'package:niman/src/ui/app_switch_list_tile.dart';
import 'package:niman/src/ui/strings.dart';

/// A kind of note to be made (#1601): what one is called and what many are, and
/// whether they have a panel in the Overview of the type and in that of the
/// projects there are.
typedef NewKind = ({String one, String many, bool overview, bool projects});

/// Asks for a kind of note. [projects] is how many projects the type has.
/// Null when it is given up.
Future<NewKind?> showKindDialog(
  BuildContext context, {
  required int projects,
}) => showDialog<NewKind>(
  context: context,
  builder: (context) => _KindDialog(projects: projects),
);

final class _KindDialog extends StatefulWidget {
  const new({required this.projects});

  final int projects;

  @override
  State<_KindDialog> createState() => _KindDialogState();
}

final class _KindDialogState extends State<_KindDialog> {
  final TextEditingController _one = TextEditingController();
  final TextEditingController _many = TextEditingController();
  bool _overview = true;
  bool _projects = false;

  @override
  void dispose() {
    _one.dispose();
    _many.dispose();
    super.dispose();
  }

  /// What the answers make; null while they make none.
  NewKind? get _made {
    final one = sanitizeName(_one.text.trim(), fallback: '');
    if (one.isEmpty) return null;
    return (
      one: one,
      many: sanitizeName(_many.text.trim(), fallback: one),
      overview: _overview,
      projects: _projects,
    );
  }

  void _create() {
    if (_made case final made?) Navigator.pop(context, made);
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 12);
    return AlertDialog(
      key: const Key('kind-dialog'),
      title: Text(AppStrings.projectKindAdd),
      scrollable: true,
      content: SizedBox(
        width: 420,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppStrings.kindNewAbout),
            gap,
            TextField(
              key: const Key('kind-one'),
              controller: _one,
              autofocus: true,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: AppStrings.kindOne,
                helperText: AppStrings.kindOneHint,
                helperMaxLines: 3,
              ),
              onChanged: (_) => setState(() {}),
            ),
            gap,
            TextField(
              key: const Key('kind-many'),
              controller: _many,
              decoration: InputDecoration(
                labelText: AppStrings.kindMany,
                helperText: AppStrings.kindManyHint,
                helperMaxLines: 3,
              ),
              onSubmitted: (_) => _create(),
            ),
            gap,
            AppSwitchListTile(
              key: const Key('kind-overview'),
              contentPadding: EdgeInsets.zero,
              title: Text(AppStrings.kindInOverview),
              subtitle: Text(AppStrings.kindInOverviewHint),
              value: _overview,
              onChanged: (on) => setState(() => _overview = on),
            ),
            AppSwitchListTile(
              key: const Key('kind-projects'),
              contentPadding: EdgeInsets.zero,
              title: Text('${AppStrings.kindInProjects} (${widget.projects})'),
              subtitle: Text(AppStrings.kindInProjectsHint),
              value: _projects,
              onChanged: widget.projects == 0
                  ? null
                  : (on) => setState(() => _projects = on),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.actionCancel),
        ),
        FilledButton(
          key: const Key('kind-create'),
          onPressed: _made == null ? null : _create,
          child: Text(AppStrings.actionCreate),
        ),
      ],
    );
  }
}
