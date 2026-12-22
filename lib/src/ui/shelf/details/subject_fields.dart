import 'package:flutter/material.dart';
import 'package:niman/src/ui/shelf/details/details_draft.dart';
import 'package:niman/src/ui/strings.dart';

/// The subjects of the form: a chip for each, and a field for one more.
final class SubjectFields extends StatefulWidget {
  /// The subjects of [draft].
  const new({required this.draft, super.key});

  /// What is typed.
  final DetailsDraft draft;

  @override
  State<SubjectFields> createState() => _SubjectFieldsState();
}

final class _SubjectFieldsState extends State<SubjectFields> {
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _add() {
    widget.draft.addSubject();
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.epubDetailsSubjects,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        if (draft.subjects.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final subject in draft.subjects)
                InputChip(
                  key: Key('details-subject-$subject'),
                  label: Text(subject, overflow: TextOverflow.ellipsis),
                  onDeleted: () => draft.removeSubject(subject),
                  deleteButtonTooltipMessage: AppStrings.catalogRemove,
                ),
            ],
          ),
        const SizedBox(height: 4),
        TextField(
          key: const Key('details-subject'),
          controller: draft.subject,
          focusNode: _focus,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.sentences,
          // The field stays, for the next one.
          onEditingComplete: () {},
          onSubmitted: (_) => _add(),
          decoration: InputDecoration(
            labelText: AppStrings.epubDetailsAddSubject,
            suffixIcon: IconButton(
              key: const Key('details-subject-add'),
              tooltip: AppStrings.epubDetailsAddSubject,
              onPressed: draft.subject.text.trim().isEmpty ? null : _add,
              icon: const Icon(Icons.add),
            ),
          ),
        ),
      ],
    );
  }
}
