/// What a conversion says when it is over (#1548): the short message of one
/// file that worked, or the report, with the way to the results.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/convert/convert_report.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/convert/convert_report_dialog.dart';
import 'package:niman/src/ui/export_delivery.dart';
import 'package:niman/src/ui/file_tree_context.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// Says how a run ended; true when the user asks to retry what did not work.
Future<bool> sayConvertReport(
  BuildContext context, {
  required ConvertReport report,
  required LibrarySession session,
  required String root,
  required ExportDelivery delivery,
  required void Function(String folder) reveal,
  required void Function(String note) open,
}) async {
  if (report.isSilent) return false;
  final stillOpen = session.root == root;
  if (stillOpen) _show(report, root: root, reveal: reveal, open: open);
  if (report.isPlainSuccess) {
    _plain(context, report, root: root, delivery: delivery);
    return false;
  }
  if (!context.mounted) return false;
  return await showConvertReport(
    context,
    report: report,
    place: (landing) => _place(landing, root),
    onShow: supportsTreeContextActions
        ? (landing) => runTreeContextAction(
            landing.path,
            TreeContextAction.openInFileManager,
          )
        : null,
  );
}

/// Where [landing] is for a person: inside the library by its own path, and
/// elsewhere as the system gave it.
String _place(ConvertLanding landing, String root) =>
    p.isWithin(root, landing.path)
    ? p.posix.joinAll(p.split(p.relative(landing.path, from: root)))
    : landing.path;

/// The tree shows the folder of what was made, and a converted book's first
/// note is opened.
void _show(
  ConvertReport report, {
  required String root,
  required void Function(String folder) reveal,
  required void Function(String note) open,
}) {
  for (final landing in report.landings) {
    if (!p.isWithin(root, landing.path)) continue;
    final relative = p.posix.joinAll(
      p.split(p.relative(landing.path, from: root)),
    );
    final folder = landing.isFolder ? relative : p.posix.dirname(relative);
    reveal(folder == '.' ? '' : folder);
  }
  final first = report.landings.map((landing) => landing.open).nonNulls;
  if (report.isPlainSuccess && first.isNotEmpty) open(first.first);
}

/// The short message of a single file that worked, as the exports it replaces
/// said it.
void _plain(
  BuildContext context,
  ConvertReport report, {
  required String root,
  required ExportDelivery delivery,
}) {
  final landing = report.landings.first;
  final result = report.outcomes.single.result;
  if (landing.made != null) {
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          AppStrings.convertDone(landing.made!, result.notes, result.pictures),
        ),
      ),
    );
    return;
  }
  delivery.showDone(
    context,
    _place(landing, root),
    picture: report.drawn,
    engineFailure: report.engineFailure,
    path: landing.path,
  );
}
