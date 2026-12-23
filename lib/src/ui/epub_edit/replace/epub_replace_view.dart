/// The panel that replaces words in the whole book (#1537): what to find and
/// what to write, every hit with a tick to leave it out, and the button that
/// makes the ones chosen. Beside the book on a desktop, a page on a phone.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/editor/find_bar.dart';
import 'package:niman/src/editor/find_option_toggle.dart';
import 'package:niman/src/markdown/edit/find_options.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/epub_edit/epub_edit_words.dart';
import 'package:niman/src/ui/epub_edit/replace/epub_replace_controller.dart';
import 'package:niman/src/ui/epub_edit/replace/epub_replace_row.dart';
import 'package:niman/src/ui/epub_find_results.dart';
import 'package:niman/src/ui/strings.dart';

/// The panel over [controller].
final class EpubReplaceView extends StatefulWidget {
  /// Shows [controller]; [onReplace] makes the chosen hits.
  const new({
    required this.controller,
    required this.titleOf,
    required this.findFocus,
    required this.onReplace,
    required this.onClose,
    super.key,
  });

  /// The replace.
  final EpubReplaceController controller;

  /// A chapter's name, by its file.
  final String Function(String file) titleOf;

  /// The focus of the field with what to find: the one that opened the panel
  /// may ask for it again.
  final FocusNode findFocus;

  /// Replaces the chosen hits.
  final VoidCallback onReplace;

  /// Puts the panel away.
  final VoidCallback onClose;

  @override
  State<EpubReplaceView> createState() => _EpubReplaceViewState();
}

final class _EpubReplaceViewState extends State<EpubReplaceView> {
  late final TextEditingController _find = TextEditingController(
    text: widget.controller.query,
  );
  late final TextEditingController _replacement = TextEditingController(
    text: widget.controller.replacement,
  );
  final FocusNode _replacementFocus = FocusNode(
    debugLabel: 'epub replace with',
  );

  EpubReplaceController get _replace => widget.controller;

  @override
  void initState() {
    super.initState();
    // Opened on words to find, what is left to write is what replaces them.
    (_find.text.isEmpty ? widget.findFocus : _replacementFocus).requestFocus();
  }

  @override
  void dispose() {
    _find.dispose();
    _replacement.dispose();
    _replacementFocus.dispose();
    super.dispose();
  }

  void _toggleCase() => _replace.findWith(
    FindOptions(
      caseSensitive: !_replace.options.caseSensitive,
      wholeWord: _replace.options.wholeWord,
    ),
  );

  void _toggleWord() => _replace.findWith(
    FindOptions(
      caseSensitive: _replace.options.caseSensitive,
      wholeWord: !_replace.options.wholeWord,
    ),
  );

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.escape): widget.onClose,
      findInNoteKey(): widget.findFocus.requestFocus,
      FindBar.optionKey(LogicalKeyboardKey.keyC): _toggleCase,
      FindBar.optionKey(LogicalKeyboardKey.keyW): _toggleWord,
    },
    child: FocusTraversalGroup(
      child: ListenableBuilder(
        listenable: _replace,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _head(context),
            Expanded(
              child: CustomScrollView(
                key: const Key('epub-replace-list'),
                slivers: [
                  SliverToBoxAdapter(child: _fields()),
                  SliverToBoxAdapter(child: _count(context)),
                  SliverList.separated(
                    itemCount: _replace.hits.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, indent: 16, endIndent: 16),
                    itemBuilder: _row,
                  ),
                ],
              ),
            ),
            _foot(context),
          ],
        ),
      ),
    ),
  );

  Widget _head(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              AppStrings.epubReplaceTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        IconButton(
          key: const Key('epub-replace-close'),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          icon: const Icon(Icons.close),
          onPressed: widget.onClose,
        ),
      ],
    ),
  );

  Widget _fields() {
    final options = _replace.options;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const Key('epub-replace-find'),
            controller: _find,
            focusNode: widget.findFocus,
            enabled: !_replace.running,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              labelText: AppStrings.editorFindHint,
              border: const OutlineInputBorder(),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FindOptionToggle(
                    buttonKey: const Key('epub-replace-case'),
                    tooltip: AppStrings.editorFindCaseTooltip,
                    letter: 'C',
                    icon: Icons.text_fields,
                    active: options.caseSensitive,
                    onPressed: _toggleCase,
                  ),
                  FindOptionToggle(
                    buttonKey: const Key('epub-replace-word'),
                    tooltip: AppStrings.editorFindWholeWordTooltip,
                    letter: 'W',
                    icon: Icons.abc,
                    active: options.wholeWord,
                    onPressed: _toggleWord,
                  ),
                  const SizedBox(width: 4),
                ],
              ),
            ),
            onChanged: _replace.find,
            onEditingComplete: _replace.findNow,
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('epub-replace-with'),
            controller: _replacement,
            focusNode: _replacementFocus,
            enabled: !_replace.running,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: AppStrings.replaceWithLabel,
              border: const OutlineInputBorder(),
            ),
            onChanged: (text) => _replace.replacement = text,
          ),
        ],
      ),
    );
  }

  /// How many hits there are and how many are chosen, with the tick that
  /// chooses all or none, in line with the rows' own; and what is searched.
  Widget _count(BuildContext context) {
    final theme = Theme.of(context);
    final hits = _replace.hits;
    final words = _replace.query.isEmpty
        ? ''
        : hits.length == 0
        ? (_replace.searching ? '...' : AppStrings.searchNoMatches)
        : [
            AppStrings.epubReplaceFound(hits.length, hits.chapterCount),
            AppStrings.epubReplaceChosen(_replace.chosen),
          ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
          child: Row(
            children: [
              Checkbox(
                key: const Key('epub-replace-all'),
                semanticLabel: AppStrings.epubReplaceChooseAll,
                tristate: true,
                value: _replace.allChosen,
                onChanged: _replace.canChoose
                    ? (_) => _replace.chooseAll(on: _replace.allChosen != true)
                    : null,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    words,
                    key: const Key('epub-replace-count'),
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            AppStrings.epubReplaceScope,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, int index) {
    final hits = _replace.hits;
    final known = _replace.lockOf(index);
    return EpubReplaceRow(
      key: Key('epub-replace-hit-$index'),
      chapter: widget.titleOf(_replace.fileOf(index)),
      snippet: epubSnippetOf(
        _replace.paragraphOf(index),
        hits.starts[index],
        hits.ends[index],
      ),
      replacement: _replace.replacement,
      chosen: _replace.isChosen(index),
      locked: switch (known) {
        null => null,
        (:final lock, whole: true) => epubChapterLockWords(lock),
        (:final lock, whole: false) => epubLockWords(lock),
      },
      onChanged: known != null || _replace.running
          ? null
          : (on) => _replace.choose(index, on: on),
    );
  }

  Widget _foot(BuildContext context) {
    final theme = Theme.of(context);
    final message = _replace.message;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (message != null)
              Semantics(
                liveRegion: true,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    message,
                    key: const Key('epub-replace-message'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              ),
            if (_replace.running) _progress() else _button(),
          ],
        ),
      ),
    );
  }

  Widget _button() => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: FilledButton(
      key: const Key('epub-replace-run'),
      onPressed: _replace.canReplace ? widget.onReplace : null,
      child: Text(
        AppStrings.epubReplaceButton(_replace.chosen),
        textAlign: TextAlign.center,
      ),
    ),
  );

  Widget _progress() => Row(
    children: [
      Expanded(
        child: LinearProgressIndicator(
          value: _replace.total == 0 ? null : _replace.done / _replace.total,
        ),
      ),
      const SizedBox(width: 12),
      Text('${_replace.done} / ${_replace.total}'),
      const SizedBox(width: 8),
      TextButton(
        key: const Key('epub-replace-cancel'),
        onPressed: _replace.cancel,
        child: Text(AppStrings.actionCancel),
      ),
    ],
  );
}
