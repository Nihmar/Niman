import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/ui/attachments/attachment_row.dart';
import 'package:niman/src/ui/attachments/attachment_tile.dart';
import 'package:niman/src/ui/attachments/attachments_actions.dart';

/// The files of the attachment manager as rows or as tiles (#1580), built as
/// they come near the screen, and [onNearEnd] when the last of them is near.
///
/// A row or a tile is kept by its file's path: read again, one that is still
/// there keeps its picture and does not ask for it twice.
final class AttachmentsSliver extends StatelessWidget {
  /// The [files], drawn as [view] says.
  const new({
    required this.files,
    required this.view,
    required this.actions,
    this.onNearEnd,
    super.key,
  });

  /// The files, in order.
  final List<Attachment> files;

  /// Rows or tiles.
  final TreeView view;

  /// What they answer to.
  final AttachmentsActions actions;

  /// Asked for after the frame in which the end of [files] was built, while
  /// there may be more; null when there is no more.
  final VoidCallback? onNearEnd;

  /// The narrowest list with room for the uses beside the name.
  static const double wideRow = 600;

  static const double _margin = 16;
  static const double _spacing = 12;

  /// How many tiles go across a grid [width] wide: two on a phone, and as many
  /// as fit elsewhere.
  static int columnsFor(double width) =>
      width < 480 ? 2 : math.max(2, (width + _spacing) ~/ (168 + _spacing));

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) => view == TreeView.grid
        ? _grid(context, constraints.crossAxisExtent - 2 * _margin)
        : _list(context, wide: constraints.crossAxisExtent >= wideRow),
  );

  Widget _list(BuildContext context, {required bool wide}) =>
      SliverFixedExtentList(
        itemExtent: AttachmentRow.heightFor(context),
        delegate: _delegate(
          near: files.length - 20,
          build: (file) => AttachmentRow(
            key: ValueKey(file.path),
            file: file,
            actions: actions,
            wide: wide,
          ),
        ),
      );

  Widget _grid(BuildContext context, double width) {
    final columns = columnsFor(width);
    final tile = (width - _spacing * (columns - 1)) / columns;
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(_margin, 4, _margin, 0),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: _spacing,
          mainAxisSpacing: _spacing,
          mainAxisExtent: AttachmentTile.heightFor(context, tile),
        ),
        delegate: _delegate(
          near: files.length - columns * 3,
          build: (file) => AttachmentTile(
            key: ValueKey(file.path),
            file: file,
            actions: actions,
          ),
        ),
      ),
    );
  }

  SliverChildDelegate _delegate({
    required int near,
    required Widget Function(Attachment file) build,
  }) {
    // Where each file is, made once for all that ask.
    Map<String, int>? places;
    return SliverChildBuilderDelegate(
      (context, i) {
        if (i >= near && onNearEnd != null) {
          SchedulerBinding.instance.addPostFrameCallback(
            (_) => onNearEnd?.call(),
          );
        }
        return build(files[i]);
      },
      childCount: files.length,
      findChildIndexCallback: (key) => key is ValueKey<String>
          ? (places ??= {
              for (final (i, file) in files.indexed) file.path: i,
            })[key.value]
          : null,
    );
  }
}
