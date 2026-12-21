/// A part of the journal that follows a [Listenable] only while the journal
/// is on screen.
library;

import 'package:flutter/widgets.dart';

/// Builds with [builder] and builds again when [listenable] fires.
///
/// While the journal is not on screen ([isShown] says no) a change only
/// marks the part stale: the build it asks for waits for the moment the
/// journal is shown, when [shownChanges] fires. A journal that never leaves
/// the screen — the dock's — gives neither.
final class JournalLive extends StatefulWidget {
  /// A part that follows [listenable], when there is one.
  const new({
    required this.listenable,
    required this.builder,
    this.isShown,
    this.shownChanges,
    super.key,
  });

  /// What the part follows; null follows nothing.
  final Listenable? listenable;

  /// Whether the journal is on screen; null means it always is.
  final bool Function()? isShown;

  /// Fires when the journal may have been shown or hidden.
  final Listenable? shownChanges;

  /// Builds the part.
  final WidgetBuilder builder;

  @override
  State<JournalLive> createState() => _JournalLiveState();
}

final class _JournalLiveState extends State<JournalLive> {
  bool _stale = false;

  bool get _shown => widget.isShown?.call() ?? true;

  @override
  void initState() {
    super.initState();
    widget.listenable?.addListener(_changed);
    widget.shownChanges?.addListener(_shownChanged);
  }

  @override
  void didUpdateWidget(covariant JournalLive oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listenable != widget.listenable) {
      oldWidget.listenable?.removeListener(_changed);
      widget.listenable?.addListener(_changed);
    }
    if (oldWidget.shownChanges != widget.shownChanges) {
      oldWidget.shownChanges?.removeListener(_shownChanged);
      widget.shownChanges?.addListener(_shownChanged);
    }
  }

  @override
  void dispose() {
    widget.listenable?.removeListener(_changed);
    widget.shownChanges?.removeListener(_shownChanged);
    super.dispose();
  }

  void _changed() {
    if (!_shown) {
      _stale = true;
      return;
    }
    setState(() {});
  }

  void _shownChanged() {
    if (!_stale || !_shown) return;
    _stale = false;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    _stale = false;
    return widget.builder(context);
  }
}
