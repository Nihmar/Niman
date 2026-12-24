/// Choosing between two texts a merge kept (#1616): this one, the other or
/// both, with what was merged by itself under them.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/diff/line_diff.dart';
import 'package:niman/src/ui/history/whiteboard_compare_view.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_node_words.dart';
import 'package:niman/src/whiteboard/whiteboard_compare.dart';
import 'package:niman/src/whiteboard/whiteboard_merges.dart';
import 'package:niman/src/whiteboard/whiteboard_twice.dart';
import 'package:niman/src/whiteboard/whiteboard_versions.dart';

/// Asks what to keep of the texts [twice]; [merged] is the merge that kept
/// them, when it is known. Answers the choices made, by the copy's id, or
/// null when they are left for later.
Future<Map<String, WhiteboardTextChoice>?> showWhiteboardTextChooser(
  BuildContext context, {
  required List<WhiteboardTextTwice> twice,
  WhiteboardMerged? merged,
}) => showDialog<Map<String, WhiteboardTextChoice>>(
  context: context,
  builder: (_) => WhiteboardTextChooser(twice: twice, merged: merged),
);

/// The question, over the whole of a phone's screen.
final class WhiteboardTextChooser extends StatefulWidget {
  /// Asks about [twice].
  const new({required this.twice, this.merged, super.key});

  /// The texts kept twice.
  final List<WhiteboardTextTwice> twice;

  /// The merge that kept them, or null.
  final WhiteboardMerged? merged;

  @override
  State<WhiteboardTextChooser> createState() => _WhiteboardTextChooserState();
}

final class _WhiteboardTextChooserState extends State<WhiteboardTextChooser> {
  /// Narrower than this the two texts are one under the other.
  static const double _wide = 600;

  final Map<String, WhiteboardTextChoice> _choices = {};

  /// What each side changed, but for the texts to choose between.
  List<(String, WhiteboardComparison)> _merged = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_compare());
  }

  Future<void> _compare() async {
    final merged = widget.merged;
    if (merged == null) return;
    final asked = {for (final twice in merged.twice) twice.nodeId};
    final sides = <(String, WhiteboardComparison)>[];
    for (final (name, text) in [
      (AppStrings.syncMergeFromLocal, merged.ours),
      (AppStrings.whiteboardFromElsewhere, merged.theirs),
    ]) {
      final versions = await WhiteboardVersions.read(merged.base, text);
      final all = versions.comparison;
      if (all == null) continue;
      final rest = WhiteboardComparison(
        cards: [
          for (final change in all.cards)
            if (!asked.contains(change.id)) change,
        ],
        edges: all.edges,
        names: all.names,
      );
      if (!rest.identical) sides.add((name, rest));
    }
    if (mounted) setState(() => _merged = sides);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= _wide;
    final body = _body(context, wide: wide);
    return wide
        ? Dialog(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760, maxHeight: 640),
              child: body,
            ),
          )
        : Dialog.fullscreen(child: SafeArea(child: body));
  }

  Widget _body(BuildContext context, {required bool wide}) {
    final theme = Theme.of(context);
    // Built as they are scrolled to: a merge can have thousands of changes.
    final rows = <Widget Function()>[
      for (final twice in widget.twice) () => _question(theme, twice, wide),
      if (_merged.isNotEmpty)
        () => _heading(theme, AppStrings.whiteboardMergedAlready),
      for (final (side, comparison) in _merged) ...[
        () => Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Text(side, style: theme.textTheme.labelLarge),
        ),
        for (final row in whiteboardChangeRows(theme, comparison))
          () => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: row(),
          ),
      ],
    ];
    return Column(
      key: const Key('whiteboard-text-chooser'),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              AppStrings.whiteboardChooseText,
              style: theme.textTheme.titleLarge,
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
            itemCount: rows.length,
            itemBuilder: (context, index) => rows[index](),
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(12),
          child: OverflowBar(
            alignment: MainAxisAlignment.end,
            spacing: 8,
            children: [
              TextButton(
                key: const Key('whiteboard-texts-later'),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(AppStrings.updateLater),
              ),
              FilledButton(
                key: const Key('whiteboard-texts-save'),
                onPressed: _choices.isEmpty
                    ? null
                    : () => Navigator.of(context).pop(_choices),
                child: Text(AppStrings.actionSave),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _heading(ThemeData theme, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(text, style: theme.textTheme.titleMedium),
  );

  Widget _question(ThemeData theme, WhiteboardTextTwice twice, bool wide) {
    final (:card, :copy) = twice;
    final id = copy.id;
    final other = copy.text ?? '';
    // Since turned into a note, the card has a name and no text.
    final one = card.isText ? card.text ?? '' : whiteboardNodeTitle(card);
    final conflict = widget.merged?.twice
        .where((conflict) => conflict.copyId == id)
        .firstOrNull;
    final first = _option(
      theme,
      id,
      WhiteboardTextChoice.first,
      title: AppStrings.whiteboardFirstText,
      from: _from(conflict == null ? null : !conflict.copyIsOurs),
      text: _marked(theme, one, card.isText ? other : one),
    );
    final second = _option(
      theme,
      id,
      WhiteboardTextChoice.second,
      title: AppStrings.whiteboardSecondText,
      from: _from(conflict?.copyIsOurs),
      text: _marked(theme, other, card.isText ? one : other),
    );
    return Padding(
      key: Key('whiteboard-twice-$id'),
      padding: const EdgeInsets.only(bottom: 8),
      child: RadioGroup<WhiteboardTextChoice>(
        groupValue: _choices[id],
        onChanged: (choice) => setState(() {
          if (choice != null) _choices[id] = choice;
        }),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: first),
                  Expanded(child: second),
                ],
              )
            else ...[
              first,
              second,
            ],
            RadioListTile<WhiteboardTextChoice>(
              key: Key('whiteboard-twice-$id-both'),
              value: WhiteboardTextChoice.both,
              title: Text(AppStrings.syncMergeKeepBoth),
            ),
          ],
        ),
      ),
    );
  }

  /// Where a text came from, when it is known.
  static String? _from(bool? ours) => switch (ours) {
    null => null,
    true => AppStrings.syncMergeFromLocal,
    false => AppStrings.whiteboardFromElsewhere,
  };

  Widget _option(
    ThemeData theme,
    String id,
    WhiteboardTextChoice choice, {
    required String title,
    required String? from,
    required TextSpan text,
  }) => Card.outlined(
    margin: const EdgeInsets.all(8),
    clipBehavior: Clip.antiAlias,
    child: RadioListTile<WhiteboardTextChoice>(
      key: Key('whiteboard-twice-$id-${choice.name}'),
      value: choice,
      title: Text(from == null ? title : '$title · $from'),
      subtitle: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text.rich(text, style: theme.textTheme.bodyMedium),
      ),
    ),
  );
}

/// [text] with the words that [other] does not have marked.
TextSpan _marked(ThemeData theme, String text, String other) {
  final mark = TextStyle(
    fontWeight: FontWeight.w600,
    color: theme.colorScheme.onTertiaryContainer,
    backgroundColor: theme.colorScheme.tertiaryContainer,
  );
  return TextSpan(
    children: [
      // The line diff, a word to a line.
      for (final word in diffLines(_words(other), _words(text), maxEdits: 400))
        if (word.kind != DiffKind.removed)
          TextSpan(
            text: word.text.replaceAll(_break, '\n'),
            style: word.kind == DiffKind.added && word.text.trim().isNotEmpty
                ? mark
                : null,
          ),
    ],
  );
}

/// Stands for a line break inside a word's line.
const String _break = '\u0001';
final RegExp _word = RegExp(r'\s+|\S+');

String _words(String text) => _word
    .allMatches(text.replaceAll('\r\n', '\n'))
    .map((match) => match[0]!.replaceAll(RegExp('[\r\n]'), _break))
    .join('\n');
