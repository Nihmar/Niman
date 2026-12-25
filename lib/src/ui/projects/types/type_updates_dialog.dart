import 'package:flutter/material.dart';
import 'package:niman/src/projects/type_updates.dart';
import 'package:niman/src/ui/projects/types/field_text.dart';
import 'package:niman/src/ui/strings.dart';

/// Asks which of [additions] go in the library's copy of a type (#1601);
/// [kindName] is what a `type:` is called. Null when it is given up.
Future<List<TypeAddition>?> showTypeUpdates(
  BuildContext context, {
  required List<TypeAddition> additions,
  required String Function(String type) kindName,
}) => showDialog<List<TypeAddition>>(
  context: context,
  builder: (context) =>
      TypeUpdatesDialog(additions: additions, kindName: kindName),
);

/// The question, everything ticked to begin with.
final class TypeUpdatesDialog extends StatefulWidget {
  /// Asks about [additions].
  const new({required this.additions, required this.kindName, super.key});

  /// What the app's type has more.
  final List<TypeAddition> additions;

  /// What a `type:` is called.
  final String Function(String type) kindName;

  @override
  State<TypeUpdatesDialog> createState() => _TypeUpdatesDialogState();
}

final class _TypeUpdatesDialogState extends State<TypeUpdatesDialog> {
  late final Set<TypeAddition> _wanted = {...widget.additions};

  @override
  Widget build(BuildContext context) => AlertDialog(
    key: const Key('type-updates'),
    title: Text(AppStrings.projectTypeNews),
    scrollable: true,
    content: SizedBox(
      width: 480,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(AppStrings.projectTypeNewsAbout),
          const SizedBox(height: 8),
          for (final (at, addition) in widget.additions.indexed)
            CheckboxListTile(
              key: Key('type-update-$at'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _wanted.contains(addition),
              title: Text([addition.name, ?addition.field?.label].join(': ')),
              subtitle: switch (addition.field) {
                final field? => Text(fieldAbout(field, widget.kindName)),
                null => Text(AppStrings.projectKindAdd),
              },
              onChanged: (wanted) => setState(
                () =>
                    wanted! ? _wanted.add(addition) : _wanted.remove(addition),
              ),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
      ),
      FilledButton(
        key: const Key('type-updates-add'),
        onPressed: _wanted.isEmpty
            ? null
            : () => Navigator.pop(context, [
                for (final it in widget.additions)
                  if (_wanted.contains(it)) it,
              ]),
        child: Text(AppStrings.catalogAdd),
      ),
    ],
  );
}
