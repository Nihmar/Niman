/// How a fence that is a question is drawn as its answer: a `todo` fence as the
/// list of tasks it asks for (#1152), a `view` one as the notes (#1599).
///
/// The renderer knows the fence and nothing of tasks or notes: what draws the
/// answer is handed in by whoever owns them, through this scope, the way the
/// note's links are. A surface with no scope — a card's text, a preview — shows
/// the fence as the code it is on disk.
library;

import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/widgets.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';

/// Draws the fences of one name.
abstract interface class FenceBuilder {
  /// The answer to the fence whose body is [source], or null to leave the
  /// fence as the code it is.
  ///
  /// [onTapSource] is called with a line of the block's body (1-based) to
  /// show its source again: `live` puts the caret there. Null in the read
  /// view, which has no source to show. [fenceLine] is the line of the note the
  /// fence opens on, null where it is not known.
  Widget? build(
    BuildContext context, {
    required String source,
    required MarkdownTheme theme,
    void Function(int line)? onTapSource,
    int? fenceLine,
  });
}

/// The [FenceBuilder]s a note's surfaces draw its fences with.
final class FenceScope extends InheritedWidget {
  /// A scope over [child] drawing with [builders]; a fence it has none for is
  /// code.
  const new({required this.builders, required super.child, super.key});

  /// What draws the fences, by their name in lower case.
  final Map<String, FenceBuilder> builders;

  /// What the nearest scope draws the fences called [language] with, or null;
  /// the caller is rebuilt when it changes.
  static FenceBuilder? of(BuildContext context, String? language) => context
      .dependOnInheritedWidgetOfExactType<FenceScope>()
      ?.builders[language?.toLowerCase()];

  @override
  bool updateShouldNotify(FenceScope oldWidget) =>
      !mapEquals(builders, oldWidget.builders);
}
