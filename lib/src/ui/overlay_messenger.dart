/// A place for the snack bars of what is drawn over the shell.
library;

import 'package:flutter/material.dart';

/// [child], drawn over the shell — a reader that has the whole window, a
/// sheet — with a messenger of its own: the shell's shows its snack bars in
/// the shell, which is behind it, and an *Undo* there is never seen.
final class OverlayMessenger extends StatelessWidget {
  /// Gives [child] its snack bars.
  const new({required this.child, super.key});

  /// What says something, from a context inside it.
  final Widget child;

  @override
  Widget build(BuildContext context) => ScaffoldMessenger(
    child: Scaffold(
      backgroundColor: Colors.transparent,
      // The keyboard is the child's to make room for, as without this.
      resizeToAvoidBottomInset: false,
      body: child,
    ),
  );
}
