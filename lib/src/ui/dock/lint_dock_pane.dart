import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/editor/markdown_format.dart';
import 'package:niman/src/library/library_preferences.dart';
import 'package:niman/src/lint/lint_issues.dart';
import 'package:niman/src/lint/lint_rule.dart';
import 'package:niman/src/ui/note_view_handle.dart';
import 'package:niman/src/ui/strings.dart';

/// The dock's Markdown check (#1464): what the tidy rules would change in the
/// open note, each place with **Fix** and a click to go to it, and **Fix
/// all**. It follows the note as it is edited.
///
/// The check reads the note's text and runs the tidy on a background isolate
/// — every rule, as the library has them — so a note longer than
/// [maxLines] lines is not checked here: the Tidy command is still there.
final class LintDockPane extends StatefulWidget {
  /// The check of [note] under the rules [settings] has; null [note] when no
  /// note is open.
  const new({required this.note, required this.settings, super.key});

  /// The note shown beside.
  final NoteViewHandle? note;

  /// Where the library's rules are read from.
  final LibraryPreferences settings;

  /// The longest note, in lines, the pane checks.
  static const int maxLines = 20000;

  @override
  State<LintDockPane> createState() => _LintDockPaneState();
}

/// One check: the text it read and what it found.
typedef _Check = ({String text, bool crlf, List<LintIssue> issues});

final class _LintDockPaneState extends State<LintDockPane> {
  _Check? _check;
  bool _tooLong = false;
  Timer? _later;
  int _turn = 0;

  /// How long the pane waits after the note stops changing.
  static const Duration _pause = Duration(milliseconds: 300);

  @override
  void initState() {
    super.initState();
    widget.note?.outline.addListener(_changed);
    unawaited(_run());
  }

  @override
  void didUpdateWidget(LintDockPane old) {
    super.didUpdateWidget(old);
    if (old.note != widget.note) {
      old.note?.outline.removeListener(_changed);
      widget.note?.outline.addListener(_changed);
      _changed();
    }
  }

  @override
  void dispose() {
    _later?.cancel();
    widget.note?.outline.removeListener(_changed);
    super.dispose();
  }

  /// The note changed: it is checked again once it rests.
  void _changed() {
    _later?.cancel();
    _later = Timer(_pause, () => unawaited(_run()));
  }

  /// The rules the library runs: every one but the ones it turned off.
  Future<Set<LintRule>> _rules() async {
    final off = await widget.settings.lintRulesOff;
    return <LintRule>{
      for (final rule in LintRule.values)
        if (!off.contains(rule.id)) rule,
    };
  }

  Future<void> _run() async {
    final note = widget.note;
    if (note == null || !note.canInsert) return;
    final turn = ++_turn;
    final lines = note.caretPlace?.lines ?? 0;
    if (lines > LintDockPane.maxLines) {
      if (mounted) setState(() => _tooLong = true);
      return;
    }
    final read = note.currentText;
    final crlf = read.contains('\r\n');
    final text = read.replaceAll('\r\n', '\n');
    final rules = await _rules();
    final issues = await _issuesApart(text, rules);
    if (!mounted || turn != _turn) return;
    setState(() {
      _tooLong = false;
      _check = (text: text, crlf: crlf, issues: issues);
    });
  }

  /// Writes `fixed`, the note as the check read it with a fix made: one
  /// undoable edit, then the note is checked again.
  void _write(String fixed, {required bool crlf}) {
    final note = widget.note;
    if (note == null) return;
    note.applyKindEdit(crlf ? fixed.replaceAll('\n', '\r\n') : fixed);
    unawaited(_run());
  }

  /// Whether the note is still the text [check] read: an edit since is a
  /// reason to check again, not to fix what is no longer there.
  bool _fresh(_Check check) {
    final note = widget.note;
    if (note == null) return false;
    final now = note.currentText.replaceAll('\r\n', '\n');
    if (now == check.text) return true;
    unawaited(_run());
    return false;
  }

  Future<void> _fix(_Check check, LintIssue issue) async {
    if (!_fresh(check)) return;
    final tidied = await tidiedOffUi(check.text, await _rules());
    if (!mounted || !_fresh(check)) return;
    _write(fixedIssue(check.text, issue, tidied: tidied), crlf: check.crlf);
  }

  Future<void> _fixAll(_Check check) async {
    if (!_fresh(check)) return;
    final tidied = await tidiedOffUi(check.text, await _rules());
    if (!mounted || !_fresh(check)) return;
    _write(tidied, crlf: check.crlf);
  }

  @override
  Widget build(BuildContext context) {
    final note = widget.note;
    if (note == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    if (_tooLong) return _message(AppStrings.lintTooLong, quiet);
    final check = _check;
    if (check == null) return const LinearProgressIndicator(minHeight: 2);
    if (check.issues.isEmpty) {
      return _message(AppStrings.formatNoteAlreadyTidy, quiet);
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 8, 0),
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              key: const Key('lint-fix-all'),
              onPressed: () => unawaited(_fixAll(check)),
              child: Text(AppStrings.lintFixAll),
            ),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.separated(
            key: const Key('dock-lint'),
            itemCount: check.issues.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) =>
                _tile(context, check, check.issues[index], note),
          ),
        ),
      ],
    );
  }

  Widget _message(String text, TextStyle? style) => Padding(
    padding: const EdgeInsets.all(16),
    child: Text(text, key: const Key('lint-message'), style: style),
  );

  Widget _tile(
    BuildContext context,
    _Check check,
    LintIssue issue,
    NoteViewHandle note,
  ) {
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final line = issue.line + 1;
    return InkWell(
      key: Key('lint-issue-${issue.line}'),
      onTap: () => note.goToLine((line: line, column: null)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppStrings.spellCheckLine(line), style: quiet),
                  if (issue.removed.isNotEmpty)
                    Text(
                      _shown(issue.removed.first),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        decoration: TextDecoration.lineThrough,
                        color: theme.colorScheme.error,
                      ),
                    ),
                  if (issue.added.isNotEmpty)
                    Text(
                      _shown(issue.added.first),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            TextButton(
              key: Key('lint-fix-${issue.line}'),
              onPressed: () => unawaited(_fix(check, issue)),
              child: Text(AppStrings.templateHintFixAction),
            ),
          ],
        ),
      ),
    );
  }

  /// A line as a row shows it: a blank one says so.
  static String _shown(String line) => line.trim().isEmpty ? '¶' : line;
}

/// The check, in an isolate of its own: out here, so that it is sent these
/// two and not the pane.
Future<List<LintIssue>> _issuesApart(String text, Set<LintRule> rules) =>
    runApart(() => lintIssues(text, rules));
