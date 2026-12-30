import 'package:flutter/material.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/sync/server/live_note.dart';
import 'package:niman/src/ui/note_live.dart';
import 'package:niman/src/ui/strings.dart';

/// A pane of a note with who else is in it over its corner, and, in the
/// editor, where each of them is writing.
final class NoteLiveFrame extends StatelessWidget {
  /// [child], a pane of the note [live] follows; [editor] is the source view
  /// in it, to draw the others' carets in, and [scroll] what moves it.
  const new({
    required this.live,
    required this.child,
    this.editor,
    this.scroll,
    super.key,
  });

  /// The note.
  final NoteLive live;

  /// The pane.
  final Widget child;

  /// The source view.
  final GlobalKey<MarkdownSourceViewState>? editor;

  /// Its scroll.
  final Listenable? scroll;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      child,
      if (editor case final editor?)
        Positioned.fill(
          child: IgnorePointer(
            child: ClipRect(
              child: CustomPaint(
                key: const Key('live-carets'),
                painter: _Carets(
                  live,
                  editor,
                  Theme.of(context).brightness,
                  Listenable.merge([live, live.moves, scroll]),
                ),
              ),
            ),
          ),
        ),
      PositionedDirectional(
        top: 8,
        end: 16,
        child: ListenableBuilder(
          listenable: live,
          builder: (context, _) => _Here(live),
        ),
      ),
    ],
  );
}

/// The colour [person] has on this screen, as long as they are there.
Color livePersonColor(LivePerson person, Brightness brightness) {
  const hues = [210.0, 25.0, 140.0, 320.0, 270.0, 50.0, 180.0, 0.0];
  final hue = hues[int.parse(person.id.substring(0, 6), radix: 16) % 8];
  return HSLColor.fromAHSL(
    1,
    hue,
    0.75,
    brightness == Brightness.dark ? 0.7 : 0.36,
  ).toColor();
}

/// Who is in the note, and whether it is only to be read.
final class _Here extends StatelessWidget {
  const new(this.live);

  final NoteLive live;

  static String _nameOf(LivePerson one) => one.name.isEmpty ? '…' : one.name;

  @override
  Widget build(BuildContext context) {
    final people = live.people;
    if (people.isEmpty && !live.readOnly) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    // Their name comes a moment after they do.
    final names = AppStrings.srvLiveWith(
      {for (final one in people) _nameOf(one)}.join(', '),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (live.readOnly)
          Tooltip(
            message: AppStrings.srvReadOnly,
            triggerMode: TooltipTriggerMode.tap,
            child: CircleAvatar(
              key: const Key('live-read-only'),
              radius: 14,
              backgroundColor: scheme.surfaceContainerHighest,
              foregroundColor: scheme.onSurfaceVariant,
              child: const Icon(Icons.edit_off_outlined, size: 16),
            ),
          ),
        if (people.isNotEmpty)
          Tooltip(
            message: names,
            triggerMode: TooltipTriggerMode.tap,
            child: Semantics(
              label: names,
              excludeSemantics: true,
              child: Row(
                key: const Key('live-people'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final one in people.take(4))
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 4),
                      child: CircleAvatar(
                        radius: 14,
                        backgroundColor: livePersonColor(one, brightness),
                        foregroundColor: scheme.surface,
                        child: Text(
                          _nameOf(one).characters.first.toUpperCase(),
                          textScaler: TextScaler.noScaling,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
                  if (people.length > 4) Text(' +${people.length - 4}'),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// The others' carets, where the text they are in is drawn.
final class _Carets extends CustomPainter {
  new(this.live, this.editor, this.brightness, Listenable moves)
    : super(repaint: moves);

  final NoteLive live;
  final GlobalKey<MarkdownSourceViewState> editor;
  final Brightness brightness;

  @override
  void paint(Canvas canvas, Size size) {
    final view = editor.currentState;
    final box = editor.currentContext?.findRenderObject();
    if (view == null || box is! RenderBox || !box.hasSize) return;
    for (final person in live.people) {
      final at = person.extent;
      if (at == null || at > view.widget.buffer.length) continue;
      // Null for a line out of the screen.
      final global = view.caretRectAt(at);
      if (global == null) continue;
      final rect = global.shift(-box.localToGlobal(Offset.zero));
      final paint = Paint()..color = livePersonColor(person, brightness);
      canvas
        ..drawRect(
          Rect.fromLTWH(rect.left - 1, rect.top, 2, rect.height),
          paint,
        )
        ..drawCircle(Offset(rect.left, rect.top), 3.5, paint);
    }
  }

  @override
  bool shouldRepaint(_Carets old) =>
      old.live != live || old.editor != editor || old.brightness != brightness;
}
