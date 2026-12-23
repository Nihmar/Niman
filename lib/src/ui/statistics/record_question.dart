import 'package:flutter/material.dart';
import 'package:niman/src/activity/activity_choice.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/statistics/statistics_labels.dart';
import 'package:niman/src/ui/strings.dart';

/// Asks what the library may record (#1576): a dialog on a wide window, a
/// sheet on a phone. With no [choice] yet it is the question of the page's
/// first opening, and *Not now* is an answer; with one, its switches again.
///
/// The kinds to record, or null when it was put away without an answer. A
/// kind whose feature is off in [features] is not offered, and stays as it is.
Future<Set<ActivityKind>?> askWhatToRecord(
  BuildContext context, {
  required ActivityChoice? choice,
  required Features features,
}) {
  final wide = isWideShell(context);
  final question = RecordQuestion(
    choice: choice,
    features: features,
    sheet: !wide,
  );
  return wide
      ? showDialog(context: context, builder: (context) => question)
      : showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          useRootNavigator: true,
          builder: (context) => question,
        );
}

/// The question, and the switches.
final class RecordQuestion extends StatefulWidget {
  /// Asks, starting from [choice].
  const new({
    required this.choice,
    required this.features,
    required this.sheet,
    super.key,
  });

  /// The answer so far, null for none.
  final ActivityChoice? choice;

  /// The library's features.
  final Features features;

  /// Whether it is a bottom sheet.
  final bool sheet;

  @override
  State<RecordQuestion> createState() => _RecordQuestionState();
}

final class _RecordQuestionState extends State<RecordQuestion> {
  late final List<ActivityKind> _offered = [
    for (final kind in ActivityKind.values)
      if (activityKindOffered(kind, widget.features)) kind,
  ];

  late final Set<ActivityKind> _on = {...widget.choice?.on ?? _offered};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final first = widget.choice == null;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final title = Text(
      first ? AppStrings.statisticsAskTitle : AppStrings.statisticsRecorded,
    );
    Widget text(String text, TextStyle? style) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Text(text, style: style),
    );
    final body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (first) ...[
          text(AppStrings.statisticsAskBody, muted),
          const SizedBox(height: 8),
        ],
        for (final kind in _offered)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: SettingsSwitchRow(
              key: Key('statistics-ask-${kind.name}'),
              title: activityKindText(kind).$1,
              description: activityKindText(kind).$2,
              value: _on.contains(kind),
              onChanged: (on) =>
                  setState(() => on ? _on.add(kind) : _on.remove(kind)),
            ),
          ),
        const SizedBox(height: 8),
        text(
          AppStrings.statisticsAskPrivacy,
          theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
    final actions = [
      TextButton(
        key: const Key('statistics-ask-no'),
        onPressed: () =>
            Navigator.pop(context, first ? const <ActivityKind>{} : null),
        child: Text(first ? AppStrings.tourOfferNo : AppStrings.actionCancel),
      ),
      FilledButton(
        key: const Key('statistics-ask-yes'),
        onPressed: () => Navigator.pop(context, _on),
        child: Text(
          first ? AppStrings.statisticsRecord : AppStrings.actionSave,
        ),
      ),
    ];
    if (!widget.sheet) {
      return AlertDialog(
        key: const Key('statistics-ask'),
        title: title,
        contentPadding: const EdgeInsets.fromLTRB(0, 16, 0, 16),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(child: body),
        ),
        actions: actions,
      );
    }
    return SingleChildScrollView(
      key: const Key('statistics-ask'),
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: DefaultTextStyle.merge(
              style: theme.textTheme.titleLarge,
              child: title,
            ),
          ),
          const SizedBox(height: 12),
          body,
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: OverflowBar(
              alignment: MainAxisAlignment.end,
              spacing: 8,
              children: actions,
            ),
          ),
        ],
      ),
    );
  }
}
