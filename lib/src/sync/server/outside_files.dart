/// The files a folder about to be shared needs and does not have in it.
library;

import 'package:niman/src/attachments/attachment_queries.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/library/session.dart';

/// The files the notes in [folder] use from elsewhere in the library, by path.
/// One in another of the [shared] folders is that one's, and is left out.
Future<List<String>> outsideFiles(
  AttachmentQueries queries,
  String folder,
  Iterable<String> shared,
) async => [
  for (final file in await queries.usedFromOutside(folder))
    if (!isUnderAny({...shared}, file)) file,
];

/// Moves [files] into the `attachments` of [folder]; the links to them follow,
/// whatever note they are in. [flushOpen] writes the open notes first.
Future<void> bringFilesIn(
  NoteOperations ops,
  List<String> files,
  String folder,
  Future<void> Function() flushOpen,
) async {
  final into = '$folder/attachments';
  if (await ops.find(into) == null) {
    await ops.createFolder(parentPath: folder, name: 'attachments');
  }
  for (final file in files) {
    await ops.move(
      file,
      into,
      confirmLinks: (_) async => true,
      flushOpen: flushOpen,
    );
    await ops.linkQuestion;
  }
}
