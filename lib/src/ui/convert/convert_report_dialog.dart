/// What a conversion says when it is over (#1548): how many were converted
/// and where, which were not and why in plain words, what a stop did not
/// reach, and Retry for those alone. The lists are lazy, however long.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/convert/convert_places.dart';
import 'package:niman/src/convert/convert_report.dart';
import 'package:niman/src/ui/convert/convert_problems.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// Shows [report]; true when the user asks to retry.
///
/// [place] names where a landing is for a person; [onShow] shows it in the
/// file manager, and is null where the platform has none.
Future<bool> showConvertReport(
  BuildContext context, {
  required ConvertReport report,
  required String Function(ConvertLanding landing) place,
  void Function(ConvertLanding landing)? onShow,
}) async {
  final retry = await showDialog<bool>(
    context: context,
    builder: (context) =>
        ConvertReportDialog(report: report, place: place, onShow: onShow),
  );
  return retry ?? false;
}

/// The report.
final class ConvertReportDialog extends StatelessWidget {
  /// Reports [report].
  const new({
    required this.report,
    required this.place,
    this.onShow,
    super.key,
  });

  /// What the run did.
  final ConvertReport report;

  /// Where a landing is, for a person.
  final String Function(ConvertLanding landing) place;

  /// Shows a landing in the file manager; null offers no way.
  final void Function(ConvertLanding landing)? onShow;

  List<Widget Function(BuildContext)> _rows() => [
    (context) => _Line(
      icon: Icons.check_circle_outline,
      text: AppStrings.convertReportConverted(report.converted),
    ),
    // What went wrong comes before where what worked is: that is what a person
    // came to the report to read.
    if (report.failures.isNotEmpty)
      (context) => _Line(
        icon: Icons.error_outline,
        text: AppStrings.convertReportFailed(report.failures.length),
        error: true,
      ),
    for (final failure in report.failures)
      (context) => ListTile(
        key: const Key('convert-failure'),
        dense: true,
        contentPadding: const EdgeInsets.only(left: 32),
        title: Text(
          p.posix.basename(failure.name.replaceAll(r'\', '/')),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(convertReasonText(failure)),
      ),
    if (report.end == ConvertRunEnd.diskFull)
      (context) => _Line(
        icon: Icons.warning_amber,
        text: AppStrings.convertReportDiskFull,
      ),
    if (report.end == ConvertRunEnd.noEngine)
      (context) => _Line(
        icon: Icons.warning_amber,
        text: AppStrings.convertReportNoEngine,
      ),
    if (report.notReachedCount > 0)
      (context) => _Line(
        icon: Icons.pause_circle_outline,
        text: AppStrings.convertReportNotReached(report.notReachedCount),
      ),
    for (final name in report.notReached)
      (context) => ListTile(
        dense: true,
        contentPadding: const EdgeInsets.only(left: 32),
        title: Text(
          p.posix.basename(name.replaceAll(r'\', '/')),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    for (final landing in convertPlaces(report.landings))
      (context) => Padding(
        padding: const EdgeInsets.only(left: 32, bottom: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.convertReportIn(place(landing))),
            if (onShow != null)
              TextButton(
                onPressed: () => onShow!(landing),
                child: Text(AppStrings.openInFileManager),
              ),
          ],
        ),
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final rows = _rows();
    final limit = MediaQuery.sizeOf(context).height * 0.5;
    return AlertDialog(
      key: const Key('convert-report'),
      title: Text(convertReportTitle(report)),
      content: SizedBox(
        width: 440,
        height: (rows.length * 56.0).clamp(56.0, limit),
        child: ListView.builder(
          itemCount: rows.length,
          itemBuilder: (context, at) => rows[at](context),
        ),
      ),
      actions: [
        if (report.retries.isNotEmpty)
          TextButton(
            key: const Key('convert-retry'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(AppStrings.actionRetry),
          ),
        FilledButton(
          key: const Key('convert-close'),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(AppStrings.convertClose),
        ),
      ],
    );
  }
}

final class _Line extends StatelessWidget {
  const new({required this.icon, required this.text, this.error = false});

  final IconData icon;
  final String text;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: error ? theme.colorScheme.error : null),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

/// How the run of [report] went, in a few words.
String convertReportTitle(ConvertReport report) {
  if (report.end == ConvertRunEnd.stopped) {
    return AppStrings.convertReportStopped;
  }
  if (report.converted == 0 && report.failures.isNotEmpty) {
    return AppStrings.convertReportNone;
  }
  if (report.failures.isNotEmpty || report.notReachedCount > 0) {
    return AppStrings.convertReportProblems;
  }
  return AppStrings.convertReportDone;
}
