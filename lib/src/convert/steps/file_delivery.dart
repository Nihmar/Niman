/// Where the file of a single note, or of a web page, goes (#1548).
library;

import 'package:niman/src/convert/convert_delivery.dart';
import 'package:niman/src/convert/convert_env.dart';
import 'package:niman/src/convert/convert_options.dart';
import 'package:niman/src/convert/convert_report.dart';
import 'package:niman/src/export/export_note.dart';
import 'package:path/path.dart' as p;

/// Writes [payload] where [where] says: the system's save dialog when the
/// file is alone outside the app, the folder picked for the run when it is
/// [oneOfSeveral], or the library folder [folder]. Null when the dialog was
/// dismissed.
///
/// The folder is the user's, with files of their own: a file takes a name
/// that is free there, and nothing but that file is written or removed.
Future<ConvertLanding?> deliverFile(
  ConvertEnv env,
  ExportPayload payload, {
  required ConvertWhere where,
  required String folder,
  bool oneOfSeveral = false,
}) {
  final delivery = ConvertDelivery(env);
  if (where == ConvertWhere.outside) {
    return oneOfSeveral
        ? delivery.into(env.outsideFolder!, payload)
        : delivery.saveOutside(payload);
  }
  final directory = folder.isEmpty
      ? env.root
      : p.joinAll([env.root, ...folder.split('/')]);
  return delivery.into(directory, payload);
}
