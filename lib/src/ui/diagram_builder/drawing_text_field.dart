import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/draft_part_text.dart';
import 'package:niman/src/diagrams/builder/rows_draft.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/draft_text_field.dart';
import 'package:niman/src/ui/diagram_builder/selection_actions.dart';

/// The field over the selected part's text on the drawing (#1583).
///
/// It edits the draft as it is typed, like the form's: what is on the
/// drawing is never behind it, and Save takes it as it is. Enter and a tap
/// elsewhere close it; Esc puts the text back.
final class DrawingTextField extends StatelessWidget {
  /// A field over [part]'s text; [onClosed] hears it closed by the person,
  /// and so where the focus goes back to.
  const new({
    required this.controller,
    required this.part,
    required this.onClosed,
    super.key,
  });

  /// What is being built.
  final DiagramBuilderController controller;

  /// The part being named.
  final DraftPart part;

  /// Called after the person closed it.
  final VoidCallback onClosed;

  /// Whether the person is in another window. The focus goes then, and is
  /// given back to this same field when they return.
  bool get _away => switch (WidgetsBinding.instance.lifecycleState) {
    null || AppLifecycleState.resumed => false,
    _ => true,
  };

  void _close({bool restore = false}) {
    controller.endText(restore: restore);
    onClosed();
  }

  @override
  Widget build(BuildContext context) {
    final part = this.part;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            _close(restore: true),
      },
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (has) {
          if (!has && !_away) controller.endText();
        },
        child: Material(
          color: Theme.of(context).colorScheme.surface,
          elevation: 3,
          borderRadius: BorderRadius.circular(4),
          child: Padding(
            // The field's name sits on its outline, half over it.
            padding: const EdgeInsets.fromLTRB(6, 10, 6, 6),
            child: DraftTextField(
              fieldKey: const Key('drawing-text'),
              value: draftPartText(controller.draft, part) ?? '',
              label: partTextName(controller.draft, part),
              // Only an id that is written is drawn for a box with no text.
              hint: part is DraftBox && controller.draft is! RowsDraft
                  ? part.id
                  : null,
              autofocus: true,
              onChanged: (text) => controller.update(
                withDraftPartText(controller.draft, part, text),
                typing: part,
              ),
              onSubmitted: _close,
              onTapOutside: _close,
            ),
          ),
        ),
      ),
    );
  }
}
