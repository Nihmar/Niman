import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/kept_lines.dart';
import 'package:niman/src/diagrams/builder/rows_draft.dart';
import 'package:niman/src/ui/diagram_builder/builder_action_bar.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/draft_text_field.dart';
import 'package:niman/src/ui/diagram_builder/kept_lines_section.dart';
import 'package:niman/src/ui/diagram_builder/row_revealer.dart';
import 'package:niman/src/ui/strings.dart';

/// Runs an edit that adds a row, whose field then takes the focus.
typedef RowAdder = void Function(VoidCallback add);

/// The form of a draft that is one list (#1585): its title, its rows, what
/// is kept as written and, under them, the buttons that add to it.
final class RowsForm extends StatefulWidget {
  /// A form over [controller]'s draft, whose rows are parts by their [ids].
  const new({
    required this.controller,
    required this.ids,
    required this.row,
    required this.buttons,
    required this.kept,
    this.settings,
    super.key,
  });

  /// What is being built.
  final DiagramBuilderController controller;

  /// The ids of the rows, in order.
  final List<String> Function() ids;

  /// The row at an index; one just added takes the focus.
  final Widget Function(
    int index, {
    required bool isFresh,
    required RowAdder add,
  })
  row;

  /// The buttons under the list.
  final List<Widget> Function(RowAdder add) buttons;

  /// The lines kept as written that are no rows.
  final List<KeptLine> Function() kept;

  /// What is set for the whole diagram, after the rows, or null.
  final Widget Function(BuildContext context)? settings;

  @override
  State<RowsForm> createState() => _RowsFormState();
}

final class _RowsFormState extends State<RowsForm> {
  final RowRevealer _rows = RowRevealer();
  late int _seenReveal = _controller.revealTick;

  /// The row added from the form, whose field takes the focus.
  String? _fresh;

  DiagramBuilderController get _controller => widget.controller;

  RowsDraft get _draft => _controller.draft as RowsDraft;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onController);
  }

  @override
  void dispose() {
    _controller.removeListener(_onController);
    _rows.dispose();
    super.dispose();
  }

  void _onController() {
    final ids = widget.ids();
    _rows.keepOnly(ids);
    if (_controller.revealTick == _seenReveal) return;
    _seenReveal = _controller.revealTick;
    switch (_controller.part) {
      case DraftBox(:final id):
        _rows.reveal(ids, ids.indexOf(id));
      case DraftTitle():
        _rows.revealTop();
      case _:
    }
  }

  void _add(VoidCallback add) {
    add();
    setState(() => _fresh = _controller.selected);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) {
      final ids = widget.ids();
      final fresh = _fresh;
      _fresh = null;
      return Column(
        children: [
          Expanded(
            child: ReorderableListView.builder(
              key: const Key('builder-rows'),
              scrollController: _rows.scroll,
              buildDefaultDragHandles: false,
              padding: const EdgeInsets.symmetric(vertical: 8),
              header: _draft.hasTitle ? _title() : null,
              footer: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ?widget.settings?.call(context),
                  KeptLinesSection(
                    lines: widget.kept(),
                    controller: _controller,
                  ),
                ],
              ),
              itemCount: ids.length,
              onReorderItem: (from, to) =>
                  _controller.update(_draft.moveRow(from, to)),
              itemBuilder: (context, index) => KeyedSubtree(
                key: _rows.keyOf(ids[index]),
                child: widget.row(
                  index,
                  isFresh: fresh == ids[index],
                  add: _add,
                ),
              ),
            ),
          ),
          BuilderActionBar(children: widget.buttons(_add)),
        ],
      );
    },
  );

  Widget _title() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
    child: DraftTextField(
      fieldKey: const Key('rows-title'),
      value: _draft.title ?? '',
      label: AppStrings.diagramBuilderTitle,
      onFocus: () => _controller.select(const DraftTitle()),
      onChanged: (title) => _controller.update(
        _draft.withTitle(title),
        typing: const DraftTitle(),
      ),
    ),
  );
}
