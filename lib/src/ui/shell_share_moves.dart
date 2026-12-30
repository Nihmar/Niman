/// What a move does to those a folder is shared with, said before it is made.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/sync/server/server_sync.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/sync/server/server_dialogs.dart';
import 'package:path/path.dart' as p;

/// Whether [paths] may go in [folder] (`''` for the root) of a library on
/// [server], or on none: asked when that takes them out of a shared folder or
/// brings them into one, and refused where a shared one would end in another.
Future<bool> confirmSharedMove(
  BuildContext context,
  ServerSync? server,
  List<String> paths,
  String folder,
) async {
  if (server?.connection == null) return true;
  final SharedCrossing crossing;
  try {
    crossing = await server!.crossingOf(paths, folder);
  } on Object catch (error) {
    // The files are here and the move is the user's: only the word is lost.
    const AppLogger(name: 'shell')
        .warning('cannot say what the move does to a shared folder: $error');
    return true;
  }
  if (!context.mounted) return false;
  if (crossing.nested) {
    ScaffoldMessenger.maybeOf(
      context,
    )?.showSnackBar(SnackBar(content: Text(AppStrings.srvErrorSharedAlready)));
    return false;
  }
  final said = [
    for (final from in crossing.outOf)
      AppStrings.srvMoveOut(p.posix.basename(from)),
    if (crossing.into case final into?)
      AppStrings.srvMoveIn(p.posix.basename(into)),
  ];
  if (said.isEmpty) return true;
  return await confirmServerChange(
    context,
    title: AppStrings.moveTitle(
      paths.length == 1
          ? p.posix.basename(paths.single)
          : AppStrings.treeMarkedCount(paths.length),
    ),
    body: said.join('\n\n'),
    action: AppStrings.actionMove,
  );
}
