import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/sequence_words.dart';
import 'package:niman/src/ui/strings.dart';

/// The name a person knows a block's [kind] by, with Mermaid's word, which
/// is what the drawing shows.
String blockKindLabel(BlockKind kind) => switch (kind) {
  BlockKind.alt => '${AppStrings.diagramBuilderBlockAlt} (alt)',
  BlockKind.opt => '${AppStrings.diagramBuilderBlockOpt} (opt)',
  BlockKind.loop => '${AppStrings.diagramBuilderBlockLoop} (loop)',
  BlockKind.par => '${AppStrings.diagramBuilderBlockPar} (par)',
  BlockKind.critical => '${AppStrings.diagramBuilderBlockCritical} (critical)',
  BlockKind.breakOut => '${AppStrings.diagramBuilderBlockBreak} (break)',
  BlockKind.rect => AppStrings.diagramBuilderBlockRect,
};

/// The picture of a block's [kind].
IconData blockKindIcon(BlockKind kind) => switch (kind) {
  BlockKind.alt => Icons.call_split,
  BlockKind.opt => Icons.help_outline,
  BlockKind.loop => Icons.repeat,
  BlockKind.par => Icons.density_medium,
  BlockKind.critical => Icons.priority_high,
  BlockKind.breakOut => Icons.logout,
  BlockKind.rect => Icons.format_color_fill,
};
