import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/kept_lines.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/builder_heading.dart';
import 'package:niman/src/ui/diagram_builder/kept_line_row.dart';
import 'package:niman/src/ui/strings.dart';

/// The kept [lines] of one of a form's lists, after its rows (#1584):
/// nothing where there are none.
final class KeptLinesSection extends StatelessWidget {
  /// The section of [lines], deleted through [controller].
  const new({required this.lines, required this.controller, super.key});

  /// The lines.
  final List<KeptLine> lines;

  /// What is being built.
  final DiagramBuilderController controller;

  @override
  Widget build(BuildContext context) {
    if (lines.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BuilderHeading(text: AppStrings.diagramBuilderKept),
        for (final (i, line) in lines.indexed)
          KeptLineRow(
            key: Key('kept-line-$i'),
            text: line.text,
            detail: switch (line.after) {
              null => AppStrings.diagramBuilderKeptAtStart,
              '' => AppStrings.diagramBuilderKeptAfter(
                AppStrings.diagramBuilderBox,
              ),
              final after => AppStrings.diagramBuilderKeptAfter(after),
            },
            onDelete: () => controller.update(line.without()),
          ),
      ],
    );
  }
}
