import 'package:flutter/material.dart';
import 'package:niman/src/epub/contents/contents_chapter.dart';
import 'package:niman/src/epub/contents/contents_find.dart';
import 'package:niman/src/ui/strings.dart';

/// Shows [chapters], the headings the text has and the contents do not, for
/// the ones to put in to be picked; answers those, or null when it was left.
/// A [page] or a dialog, as the editor is. [titleOf] names a chapter.
Future<List<ContentsSpot>?> showContentsHeadings(
  BuildContext context, {
  required List<ChapterHeadings> chapters,
  required String Function(String file) titleOf,
  required bool page,
}) {
  Widget view(BuildContext context) =>
      ContentsHeadingsView(chapters: chapters, titleOf: titleOf, page: page);
  if (!page) {
    return showDialog<List<ContentsSpot>>(context: context, builder: view);
  }
  return Navigator.of(context).push<List<ContentsSpot>>(
    MaterialPageRoute(builder: view, fullscreenDialog: true),
  );
}

/// The headings of a book's text, to pick from: all are picked at first.
final class ContentsHeadingsView extends StatefulWidget {
  /// The headings of [chapters].
  const new({
    required this.chapters,
    required this.titleOf,
    required this.page,
    super.key,
  });

  /// The headings, chapter by chapter.
  final List<ChapterHeadings> chapters;

  /// What a chapter is called.
  final String Function(String file) titleOf;

  /// Whether it is a page.
  final bool page;

  @override
  State<ContentsHeadingsView> createState() => _ContentsHeadingsViewState();
}

final class _ContentsHeadingsViewState extends State<ContentsHeadingsView> {
  late final List<ContentsSpot> _all = [
    for (final chapter in widget.chapters) ...chapter.headings,
  ];
  late final Set<ContentsSpot> _picked = _all.toSet();

  /// The rows: a chapter's name, and its headings.
  late final List<Object> _rows = [
    for (final chapter in widget.chapters) ...[chapter, ...chapter.headings],
  ];

  void _done() => Navigator.pop(context, _all.where(_picked.contains).toList());

  void _pickAll() => setState(() {
    _picked.length == _all.length ? _picked.clear() : _picked.addAll(_all);
  });

  void _pick(ContentsSpot spot) => setState(() {
    if (!_picked.remove(spot)) _picked.add(spot);
  });

  @override
  Widget build(BuildContext context) => widget.page
      ? Scaffold(
          key: const Key('contents-headings-page'),
          appBar: AppBar(
            leading: const CloseButton(),
            title: Text(AppStrings.epubContentsFind),
            actions: [
              TextButton(
                key: const Key('contents-headings-add'),
                onPressed: _picked.isEmpty ? null : _done,
                child: Text(AppStrings.calendarAdd),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SafeArea(top: false, child: _body(context)),
        )
      : AlertDialog(
          key: const Key('contents-headings-dialog'),
          title: Text(AppStrings.epubContentsFind),
          contentPadding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
          content: SizedBox(width: 520, height: 480, child: _body(context)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppStrings.actionCancel),
            ),
            FilledButton(
              key: const Key('contents-headings-add'),
              onPressed: _picked.isEmpty ? null : _done,
              child: Text(AppStrings.calendarAdd),
            ),
          ],
        );

  Widget _body(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckboxListTile(
          key: const Key('contents-headings-all'),
          controlAffinity: ListTileControlAffinity.leading,
          tristate: true,
          value: _picked.isEmpty
              ? false
              : _picked.length == _all.length
              ? true
              : null,
          title: Text(AppStrings.lintRulesValue(_picked.length, _all.length)),
          onChanged: (_) => _pickAll(),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            key: const Key('contents-headings-list'),
            itemCount: _rows.length,
            itemBuilder: (context, index) => switch (_rows[index]) {
              final ContentsSpot spot => _heading(spot),
              final ChapterHeadings chapter => _chapter(context, chapter),
              _ => const SizedBox.shrink(),
            },
          ),
        ),
      ],
    ),
  );

  Widget _chapter(BuildContext context, ChapterHeadings chapter) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              widget.titleOf(chapter.file),
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (chapter.onlyStart)
            Text(
              AppStrings.epubContentsOnlyStart,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }

  Widget _heading(ContentsSpot spot) => CheckboxListTile(
    key: ValueKey(spot),
    controlAffinity: ListTileControlAffinity.leading,
    dense: true,
    contentPadding: EdgeInsetsDirectional.only(
      start: 16.0 + 16 * ((spot.rank ?? 1) - 1),
      end: 16,
    ),
    value: _picked.contains(spot),
    title: Text(spot.title, style: Theme.of(context).textTheme.bodyMedium),
    onChanged: (_) => _pick(spot),
  );
}
