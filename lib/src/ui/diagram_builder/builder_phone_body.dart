import 'package:flutter/material.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/selection_actions.dart';
import 'package:niman/src/ui/diagram_builder/selection_bar.dart';
import 'package:niman/src/ui/strings.dart';

/// The builder's page on a phone (#1583): the drawing, or the forms under
/// **List**, each with the whole page, and along the bottom of the drawing
/// what can be done to the selected part.
final class BuilderPhoneBody extends StatefulWidget {
  /// The page of [preview] and [form], for [controller]'s draft.
  const new({
    required this.controller,
    required this.preview,
    required this.form,
    required this.typing,
    super.key,
  });

  /// What is being built.
  final DiagramBuilderController controller;

  /// The drawing.
  final Widget preview;

  /// The forms.
  final Widget form;

  /// Whether the keyboard is up. It leaves little of the page: the drawing
  /// with the field over it, or the form, gets it all.
  final bool typing;

  @override
  State<BuilderPhoneBody> createState() => _BuilderPhoneBodyState();
}

final class _BuilderPhoneBodyState extends State<BuilderPhoneBody> {
  bool _list = false;

  void _show({required bool list}) {
    widget.controller.endText();
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _list = list);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: IndexedStack(
            index: _list ? 1 : 0,
            sizing: StackFit.expand,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                child: widget.preview,
              ),
              // The system's bar is under the switch, not under the form.
              MediaQuery.removePadding(
                context: context,
                removeBottom: true,
                child: widget.form,
              ),
            ],
          ),
        ),
        if (!widget.typing) ...[
          SafeArea(
            top: false,
            // The bar under it, with the drawing, has the room itself.
            bottom: _list,
            minimum: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                key: const Key('builder-views'),
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text(AppStrings.diagramBuilderDrawingTab),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text(AppStrings.diagramBuilderListTab),
                  ),
                ],
                selected: {_list},
                onSelectionChanged: (set) => _show(list: set.first),
              ),
            ),
          ),
          if (!_list)
            ListenableBuilder(
              listenable: widget.controller,
              builder: (context, _) => SelectionBar(
                wide: true,
                actions: selectionActions(context, widget.controller),
              ),
            ),
        ],
      ],
    );
  }
}
