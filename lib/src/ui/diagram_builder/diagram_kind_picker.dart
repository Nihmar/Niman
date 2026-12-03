import 'package:flutter/material.dart';
import 'package:niman/src/editor/diagram_kind.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/strings.dart';

/// The kinds of diagram to start from (#1415): the common ones first, as a
/// grid of rows, and every kind behind **All kinds**.
///
/// A row inserts a starter, marked with a trailing plus, or — for a kind
/// [builds] says has a builder — opens it, marked with a chevron. The picker
/// only reports the choice through [onChosen]; what happens next is the
/// caller's.
///
/// It fills the height it is given — a grid that scrolls under its header —
/// so a host puts it in a box of its own: the format panel's 300 dp, a
/// sheet's or a dialog's.
final class DiagramKindPicker extends StatefulWidget {
  /// A picker that reports the kind chosen to [onChosen].
  const new({
    required this.onChosen,
    this.builds = _never,
    this.showTitle = true,
    super.key,
  });

  static bool _never(DiagramKind kind) => false;

  /// Called with the kind a row was tapped for.
  final ValueChanged<DiagramKind> onChosen;

  /// Whether a kind opens a builder rather than inserting a starter.
  final bool Function(DiagramKind kind) builds;

  /// Whether the picker draws its own title, for a host that has none.
  final bool showTitle;

  @override
  State<DiagramKindPicker> createState() => _DiagramKindPickerState();
}

final class _DiagramKindPickerState extends State<DiagramKindPicker> {
  bool _all = false;

  void _toggle() => setState(() => _all = !_all);

  @override
  Widget build(BuildContext context) {
    final kinds = _all ? DiagramKind.values : DiagramKind.commonKinds;
    final scaler = MediaQuery.textScalerOf(context);
    final rowHeight = scaler.scale(36) + 16 < 52 ? 52.0 : scaler.scale(36) + 16;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
          child: Row(
            children: [
              if (widget.showTitle)
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      AppStrings.toolbarDiagram,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                )
              else
                const Spacer(),
              TextButton(
                key: const Key('diagram-kinds-all'),
                onPressed: _toggle,
                child: Text(
                  _all
                      ? AppStrings.diagramCommonKinds
                      : AppStrings.diagramAllKinds(DiagramKind.values.length),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            key: const Key('diagram-kind-grid'),
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: rowHeight,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
            ),
            itemCount: kinds.length,
            itemBuilder: (context, index) {
              final kind = kinds[index];
              return _KindRow(
                kind: kind,
                builds: widget.builds(kind),
                onTap: () => widget.onChosen(kind),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// One kind: its icon, name and hint, and what a tap does.
final class _KindRow extends StatelessWidget {
  const new({required this.kind, required this.builds, required this.onTap});

  final DiagramKind kind;
  final bool builds;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final label = builds
        ? AppStrings.diagramOpensBuilder(kind.label)
        : AppStrings.diagramInsertsStarter(kind.label);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: scheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        child: InkWell(
          key: Key('diagram-kind-${kind.name}'),
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.only(left: 10, right: 8),
            child: Row(
              children: [
                Icon(kind.icon, size: 22, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        kind.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelLarge?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      Text(
                        kind.hint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  builds ? Icons.chevron_right : Icons.add,
                  key: Key(builds ? 'diagram-opens-builder' : 'diagram-adds'),
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Asks which kind of diagram to make: a bottom sheet on a phone, a dialog
/// on the desktop. The kind chosen, or null when it was dismissed.
Future<DiagramKind?> showDiagramKindPicker(
  BuildContext context, {
  bool Function(DiagramKind kind) builds = _noBuilder,
}) {
  if (isPhone(context)) {
    return showModalBottomSheet<DiagramKind>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: SizedBox(
          key: const Key('diagram-kind-sheet'),
          height: (MediaQuery.sizeOf(sheet).height * 0.65).clamp(300, 560),
          child: DiagramKindPicker(
            builds: builds,
            onChosen: (kind) => Navigator.pop(sheet, kind),
          ),
        ),
      ),
    );
  }
  return showDialog<DiagramKind>(
    context: context,
    builder: (dialog) => Dialog(
      key: const Key('diagram-kind-dialog'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 440),
        child: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: DiagramKindPicker(
            builds: builds,
            onChosen: (kind) => Navigator.pop(dialog, kind),
          ),
        ),
      ),
    ),
  );
}

bool _noBuilder(DiagramKind kind) => false;
