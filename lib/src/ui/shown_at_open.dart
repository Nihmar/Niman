/// A row of a list that opens with it in sight.
library;

import 'package:flutter/widgets.dart';

/// [child], scrolled into view once, as its list opens, when [shown]: the
/// value picked now, in a list longer than its menu.
final class ShownAtOpen extends StatefulWidget {
  /// Wraps [child].
  const new({required this.shown, required this.child, super.key});

  /// Whether the list opens on this row.
  final bool shown;

  /// The row.
  final Widget child;

  @override
  State<ShownAtOpen> createState() => _ShownAtOpenState();
}

final class _ShownAtOpenState extends State<ShownAtOpen> {
  @override
  void initState() {
    super.initState();
    if (!widget.shown) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(context, alignment: 0.5);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
