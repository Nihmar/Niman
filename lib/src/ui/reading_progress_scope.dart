/// How far through a file the reader was, shown without opening it (#1473):
/// the library's `ReadingProgress`, given to the rows under it, and the mark a
/// row of a book, a comic or a PDF wears.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/reading/reading_progress.dart';

/// How far a file was read is "finished" from here.
const double readingFinished = 0.98;

/// Reads the progress of the library at [root] for what is under it.
final class ReadingProgressScope extends StatefulWidget {
  /// The scope over [child] for the library at [root]; with no library it
  /// gives none, and no row is marked.
  const new({required this.root, required this.child, super.key});

  /// The library's absolute path, when one is open.
  final String? root;

  /// What shows the progress.
  final Widget child;

  /// The progress given to [context], or null where there is none.
  static ReadingProgress? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Provided>()?.notifier;

  @override
  State<ReadingProgressScope> createState() => _ReadingProgressScopeState();
}

final class _ReadingProgressScopeState extends State<ReadingProgressScope> {
  ReadingProgress? _progress;

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(ReadingProgressScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.root != widget.root) _follow();
  }

  void _follow() {
    _progress?.dispose();
    _progress = switch (widget.root) {
      final root? => ReadingProgress(ReadingPositions(root)),
      null => null,
    };
  }

  @override
  void dispose() {
    _progress?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _Provided(notifier: _progress, child: widget.child);
}

final class _Provided extends InheritedNotifier<ReadingProgress> {
  const new({required super.notifier, required super.child});
}

/// The mark at the end of a row: a ring filled to how far the file at [path]
/// (library-relative) was read, a check once it was read through, nothing for
/// a file never read.
final class ReadingProgressMark extends StatelessWidget {
  /// The mark of the file at [path].
  const new({required this.path, super.key});

  /// The file, library-relative.
  final String path;

  @override
  Widget build(BuildContext context) {
    final progress = ReadingProgressScope.maybeOf(context)?.of(path);
    if (progress == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final percent = (progress * 100).round();
    return Padding(
      key: Key('reading-progress-$path'),
      padding: const EdgeInsets.only(left: 8, right: 8),
      child: Semantics(
        label: '$percent%',
        child: progress >= readingFinished
            ? Icon(
                Icons.check_circle_outline,
                size: 14,
                color: theme.colorScheme.primary,
              )
            : SizedBox.square(
                dimension: 14,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 2,
                  backgroundColor: theme.colorScheme.outlineVariant,
                ),
              ),
      ),
    );
  }
}
