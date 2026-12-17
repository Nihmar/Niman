/// Where the file of a single note, or of a web page, goes (#1548).
library;

import 'package:niman/src/convert/convert_delivery.dart';
import 'package:niman/src/convert/convert_env.dart';
import 'package:niman/src/convert/convert_options.dart';
import 'package:niman/src/convert/convert_report.dart';
import 'package:niman/src/export/export_note.dart';
import 'package:path/path.dart' as p;

/// Writes [payload] where [where] says: the system's save dialog when the
/// file is alone outside the app, a folder made for the run when it is one of
/// several, or the library folder [folder]. Null when the dialog was dismissed.
///
/// [shared] is the run's folder for several files; [inFolder] says this file
/// is one of them.
Future<ConvertLanding?> deliverFile(
  ConvertEnv env,
  ExportPayload payload, {
  required ConvertWhere where,
  required String folder,
  required bool inFolder,
  ConvertSharedFolder? shared,
}) {
  final delivery = ConvertDelivery(env);
  if (inFolder && shared != null) {
    return shared.path.then((directory) => delivery.into(directory, payload));
  }
  if (where == ConvertWhere.outside) return delivery.saveOutside(payload);
  final directory = folder.isEmpty
      ? env.root
      : p.joinAll([env.root, ...folder.split('/')]);
  return delivery.into(directory, payload);
}
