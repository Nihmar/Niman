/// A title changed in place: in the element that holds it, and in as little
/// of it as says it.
library;

import 'package:niman/src/epub/contents/contents_lists.dart';
import 'package:niman/src/epub/edit/chapter_entities.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_splice.dart';

/// The edit of [source] that has [label] say [title].
///
/// Where the change is all in one run of its text (`<b>1.</b> Preface`, the
/// number as it was) only that run changes. Else the title takes the place of
/// what the innermost element that holds all of it has.
Splice titleEdit(String source, XEl label, String title) {
  if (label.selfClosed) {
    final open = source.substring(label.start, label.end - 2).trimRight();
    return Splice(
      label.start,
      label.end,
      '$open>${escapeText(title)}</${label.name}>',
    );
  }
  final runs = _runsOf(source, label);
  for (final (index, run) in runs.indexed) {
    final edit = _inRun(runs, index, run, title);
    if (edit != null) return edit;
  }
  final inner = _innermost(source, label);
  return Splice(inner.openEnd, inner.closeStart, escapeText(title));
}

/// A run of text: what it says, where it stands without the blanks round it,
/// and how many of those there are. The ones left, a `&nbsp;`, are in it.
typedef _Run = ({String text, int start, int end, int before, int after});

List<_Run> _runsOf(String source, XEl label) {
  final out = <_Run>[];
  void walk(XNode node) {
    switch (node) {
      case XText():
        final raw = source.substring(node.start, node.end);
        final before = raw.length - raw.trimLeft().length;
        final after = raw.length - raw.trimRight().length;
        if (before == raw.length) {
          out.add((
            text: raw,
            start: node.start,
            end: node.end,
            before: 0,
            after: 0,
          ));
        } else {
          out.add((
            text: decodeEntities(raw),
            start: node.start + before,
            end: node.end - after,
            before: before,
            after: after,
          ));
        }
      case XCdata():
        out.add((
          text: source.substring(node.start + 9, node.end - 3),
          start: node.start,
          end: node.end,
          before: 0,
          after: 0,
        ));
      case XOther():
        break;
      case XEl():
        node.children.forEach(walk);
    }
  }

  walk(label);
  return out;
}

/// The edit of [run] alone, number [index] of [runs], that has them all say
/// [title]; null when no words there do.
Splice? _inRun(List<_Run> runs, int index, _Run run, String title) {
  if (run.text.trim().isEmpty) return null;
  final before = [for (final run in runs.take(index)) run.text].join();
  final after = [for (final run in runs.skip(index + 1)) run.text].join();
  final lead = run.text.substring(
    0,
    run.text.length - run.text.trimLeft().length,
  );
  final trail = run.text.substring(run.text.trimRight().length);
  final first = _joined('$before$lead', opens: true);
  final last = _joined('$trail$after', opens: false);
  if (title.length <= first.length + last.length ||
      !title.startsWith(first) ||
      !title.endsWith(last)) {
    return null;
  }
  final words = title.substring(first.length, title.length - last.length);
  if (words.trim().isEmpty ||
      contentsTitle('$before$lead$words$trail$after') != title) {
    return null;
  }
  return Splice(
    run.start,
    run.end,
    escapeText(
      '${lead.substring(run.before)}$words'
      '${trail.substring(0, trail.length - run.after)}',
    ),
  );
}

/// [text] as it stands at the start of a title or at its end: its blanks one
/// each, and none outside.
String _joined(String text, {required bool opens}) {
  final one = text.replaceAll(RegExp(r'\s+'), ' ');
  return opens ? one.trimLeft() : one.trimRight();
}

/// The element of [label] that alone holds all its words, itself or one in
/// it.
XEl _innermost(String source, XEl label) {
  var at = label;
  while (true) {
    final said = [
      for (final node in at.children)
        if (node is! XOther &&
            !(node is XText &&
                source.substring(node.start, node.end).trim().isEmpty))
          node,
    ];
    if (said.length != 1) return at;
    final only = said.single;
    if (only is! XEl || only.selfClosed || only.children.isEmpty) return at;
    at = only;
  }
}
