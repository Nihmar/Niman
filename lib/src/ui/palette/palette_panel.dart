import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/ui/palette/command_palette.dart';

/// The palette's panel (#155) around a mode of its own — Go to heading, Go to
/// line (#1395): the field on top, what it lists below, the footer's line
/// under it, and `Esc` to give up.
final class PalettePanel extends StatelessWidget {
  /// A panel with [field] over [body], and [footer] when there is one.
  const new({required this.field, required this.body, this.footer, super.key});

  /// The field the writer types in.
  final Widget field;

  /// What the field filters or says.
  final Widget body;

  /// The line under the list.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 64, 16, 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: CommandPalette.width,
              maxHeight: 480,
            ),
            child: CallbackShortcuts(
              bindings: <ShortcutActivator, VoidCallback>{
                const SingleActivator(LogicalKeyboardKey.escape): () =>
                    Navigator.of(context).maybePop(),
              },
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(10),
                clipBehavior: Clip.antiAlias,
                color: scheme.surfaceContainerHigh,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ColoredBox(
                      color: scheme.surfaceContainerHighest,
                      child: field,
                    ),
                    const Divider(height: 1),
                    Flexible(child: body),
                    if (footer case final footer?) ...[
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        child: footer,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
