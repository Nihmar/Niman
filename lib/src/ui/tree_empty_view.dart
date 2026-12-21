/// What the notes' tree shows while it has no row at all.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/empty_library_invitation.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tree_create_row.dart';

/// The line saying there are no notes — or [invitation], once the library is
/// read — with the row of a note being named at the root above it.
final class TreeEmptyView extends StatelessWidget {
  /// The empty tree of [controller]'s library.
  const new({
    required this.controller,
    required this.creating,
    required this.invitation,
    super.key,
  });

  /// The library, whose index says when it is read.
  final LibrarySession controller;

  /// The row being made, its name a field.
  final TreeCreate? creating;

  /// What a library read and empty shows in place of the line, if anything.
  final Widget? Function()? invitation;

  @override
  Widget build(BuildContext context) {
    final invited = EmptyLibraryGate.settled(controller)
        ? invitation?.call()
        : null;
    final empty = invited ?? Center(child: Text(AppStrings.treeEmpty));
    // The first note, named in place, has its row here too.
    final making = creating;
    if (making == null || making.folder.isNotEmpty) return empty;
    return Column(
      children: [
        TreeCreateRow(creating: making, depth: 0),
        Expanded(child: empty),
      ],
    );
  }
}
