import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/projects/overview_blocks.dart';
import 'package:niman/src/projects/overview_panels.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/ui/name_dialog.dart';
import 'package:niman/src/ui/projects/overview/overview_add_dialog.dart';
import 'package:niman/src/ui/projects/overview/overview_panel_card.dart';
import 'package:niman/src/ui/projects/overview/overview_text_dialog.dart';
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/views/editor/view_editor.dart';

/// An Overview while it is changed (#1600): its panels as cards, to be moved,
/// made wider, changed, taken off, and others to add. Every change is the text
/// of the note written again, and the last ones can be undone.
final class OverviewEditor extends StatefulWidget {
  /// Changes the Overview of the note, or of the template, [text], whose
  /// standard parts are [standard].
  const new({
    required this.text,
    required this.standard,
    required this.kinds,
    required this.sheets,
    required this.notePath,
    required this.onChanged,
    this.templates,
    this.onDone,
    super.key,
  });

  /// The full text.
  final String text;

  /// The parts of the standard Overview, which it shows until it has its own.
  final List<ReadyPanel> standard;

  /// The panels that list the notes of a kind.
  final List<ReadyPanel> kinds;

  /// The library.
  final ProjectSheets sheets;

  /// The project note the panels are shown for; null for none.
  final String? notePath;

  /// The templates of the type a view is made for, where there is no project.
  final List<ProjectTemplate>? templates;

  /// Takes the text as it is after a change.
  final ValueChanged<String> onChanged;

  /// Goes back to the Overview; null where there is none to go back to.
  final VoidCallback? onDone;

  @override
  State<OverviewEditor> createState() => _OverviewEditorState();
}

final class _OverviewEditorState extends State<OverviewEditor> {
  /// The texts before each change made here, the last one last.
  final List<String> _before = [];

  /// The text this wrote last.
  String? _wrote;

  @override
  void didUpdateWidget(OverviewEditor old) {
    super.didUpdateWidget(old);
    // Changed by something else: going back would undo that too.
    if (old.text != widget.text && widget.text != _wrote) _before.clear();
  }

  OverviewPanels get _now =>
      OverviewPanels.of(withOwnOverview(widget.text, widget.standard));

  void _write(String text) {
    if (text == widget.text) return;
    _before.add(widget.text);
    _wrote = text;
    widget.onChanged(text);
    setState(() {});
  }

  void _undo() {
    final text = _wrote = _before.removeLast();
    widget.onChanged(text);
    setState(() {});
  }

  void _edit(void Function(List<OverviewPanel> panels) change) {
    final now = _now;
    final panels = [...now.panels];
    change(panels);
    _write(now.withPanels(panels));
  }

  void _move(int from, int to) =>
      _edit((panels) => panels.insert(to, panels.removeAt(from)));

  Future<String?> _askView([String? source]) => showViewEditor(
    context,
    sheets: widget.sheets,
    notePath: widget.notePath ?? '',
    templates: widget.templates,
    source: source,
  );

  Future<void> _change(int at) async {
    final panel = _now.panels[at];
    final made = panel.isView
        ? await _askView(panel.fence!.body)
        : await showOverviewText(context, text: panel.text);
    if (made == null || !mounted) return;
    _edit((panels) {
      // It is where it was, or it was changed behind the editor.
      if (at >= panels.length || panels[at].text != panel.text) return;
      if (panel.isView) {
        panels[at] = panel.withSource(made);
      } else {
        panels.replaceRange(at, at + 1, OverviewPanels.of('\n$made').panels);
      }
    });
  }

  Future<void> _rename(int at) async {
    final panel = _now.panels[at];
    final title = await showNameDialog(
      context,
      title: AppStrings.shelfSortTitle,
      initial: panel.title,
    );
    if (title == null || !mounted) return;
    _edit((panels) {
      if (at < panels.length && panels[at].text == panel.text) {
        panels[at] = panel.titled(title);
      }
    });
  }

  Future<void> _add() async {
    final addition = await showOverviewAdd(
      context,
      panels: _now.panels,
      ready: [
        ...widget.standard,
        (
          name: AppStrings.timelineTitle,
          panel: OverviewPanel.view('show: timeline\nlimit: 5\nwidth: half'),
        ),
      ],
      kinds: widget.kinds,
    );
    if (addition == null || !mounted) return;
    final text = await switch (addition) {
      AddReadyPanel(:final panel) => Future<String?>.value(panel.text),
      AddOwnView() => _askView().then(
        (source) => source == null ? null : OverviewPanel.view(source).text,
      ),
      AddOwnText() => showOverviewText(context),
    };
    if (text == null || text.trim().isEmpty || !mounted) return;
    _edit((panels) => panels.addAll(OverviewPanels.of('\n$text').panels));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 600;
      final panels = _now.panels;
      final right = <int>{};
      for (final (at, panel) in panels.indexed) {
        if (at > 0 &&
            panel.half &&
            panels[at - 1].half &&
            !right.contains(at - 1)) {
          right.add(at);
        }
      }
      // Two may be alike.
      final seen = <String, int>{};
      final keys = [
        for (final OverviewPanel(:text) in panels)
          ValueKey(
            '${seen.update(text, (n) => n + 1, ifAbsent: () => 0)} $text',
          ),
      ];
      return Column(
        key: const Key('overview-editor'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 4,
            children: [
              TextButton.icon(
                key: const Key('overview-undo'),
                icon: const Icon(Icons.undo, size: 18),
                label: Text(AppStrings.actionUndo),
                onPressed: _before.isEmpty ? null : _undo,
              ),
              TextButton(
                key: const Key('overview-standard'),
                onPressed: hasOwnOverview(widget.text)
                    ? () => _write(OverviewPanels.of(widget.text).standard)
                    : null,
                child: Text(AppStrings.overviewStandard),
              ),
              if (widget.onDone case final onDone?)
                FilledButton(
                  key: const Key('overview-done'),
                  onPressed: onDone,
                  child: Text(AppStrings.homeEditDone),
                ),
            ],
          ),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: panels.length,
            onReorderItem: _move,
            itemBuilder: (context, at) {
              final panel = panels[at];
              return FractionallySizedBox(
                key: keys[at],
                widthFactor: wide && panel.half ? 0.5 : 1,
                // On the side it will be on.
                alignment: right.contains(at)
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                child: OverviewPanelCard(
                  panel: panel,
                  index: at,
                  sheets: widget.sheets,
                  notePath: widget.notePath,
                  wide: wide,
                  onUp: at == 0 ? null : () => _move(at, at - 1),
                  onDown: at == panels.length - 1
                      ? null
                      : () => _move(at, at + 1),
                  onSize: panel.view?.errors.isEmpty ?? false
                      ? () => _edit(
                          (all) => all[at] = panel.sized(half: !panel.half),
                        )
                      : null,
                  onRename: panel.fence == null
                      ? null
                      : () => unawaited(_rename(at)),
                  onEdit: () => unawaited(_change(at)),
                  onRemove: () => _edit((all) => all.removeAt(at)),
                ),
              );
            },
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const Key('overview-add'),
              icon: const Icon(Icons.add),
              label: Text(AppStrings.overviewAddPanel),
              onPressed: () => unawaited(_add()),
            ),
          ),
        ],
      );
    },
  );
}
