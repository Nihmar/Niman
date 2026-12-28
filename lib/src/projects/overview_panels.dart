/// The text of an Overview as the panels it is made of (#1600): each a `view`
/// or a `todo` block with the title over it, or the text between two of them.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/editor/note_fence.dart';
import 'package:niman/src/frontmatter/parser.dart' show frontmatterBlock;
import 'package:niman/src/views/view_block.dart';
import 'package:niman/src/views/view_draft.dart';

/// One panel: some lines of the note.
@immutable
final class OverviewPanel {
  /// The panel [text] of the lines from [start]. [fence] is the one it is of,
  /// null for one of text.
  const new({required this.text, this.title = '', this.fence, this.start = 0});

  /// A panel of [text], read as a note's would be.
  factory of(String text) => OverviewPanels.of(text).panels.first;

  /// A panel that shows the block [source], under [title] when it has one.
  factory view(String source, {String title = ''}) => OverviewPanel.of(
    '${title.isEmpty ? '' : '## $title\n\n'}```view\n$source\n```',
  );

  /// The lines, as written, without the blank ones around them.
  final String text;

  /// The title right over the block; empty for none.
  final String title;

  /// The block, its lines counted in [text].
  final NoteFence? fence;

  /// The line of the body it starts on.
  final int start;

  /// Whether it is a view.
  bool get isView => fence?.language == 'view';

  /// Whether it is the project's tasks.
  bool get isTasks => fence?.language == 'todo';

  /// The view it shows; null for any other panel.
  ViewBlock? get view => isView ? ViewBlock.parse(fence!.body) : null;

  /// Whether it takes half the width where there are two columns.
  bool get half => view?.half ?? false;

  /// This panel with [source] in its block.
  OverviewPanel withSource(String source) {
    final lines = text.split('\n');
    final fence = this.fence!;
    return OverviewPanel.of(
      [
        ...lines.take(fence.bodyStart),
        if (source.isNotEmpty) source,
        ...lines.skip(fence.bodyEnd(lines.length)),
      ].join('\n'),
    );
  }

  /// This panel under [title], or under none for an empty one.
  OverviewPanel titled(String title) => OverviewPanel.of(
    [
      if (title.isNotEmpty) '## $title\n',
      ...text.split('\n').skip(fence!.open),
    ].join('\n'),
  );

  /// This panel, [half] as wide or whole. One with a wrong line is as it is:
  /// the line would be lost.
  OverviewPanel sized({required bool half}) =>
      !isView || view!.errors.isNotEmpty
      ? this
      : withSource(
          ViewDraft.read(fence!.body).set('width', half ? 'half' : null).source,
        );
}

/// The text of a project note, or of the template of one, taken apart.
@immutable
final class OverviewPanels {
  const new _(this.head, this.body, this.panels);

  /// Takes [note] apart.
  factory of(String note) {
    final text = note.replaceAll('\r\n', '\n');
    final lines = text.split('\n');
    var body = (frontmatterBlock(text)?.endLine ?? -1) + 1;
    while (body < lines.length && lines[body].trim().isEmpty) {
      body++;
    }
    final head = lines.take(body).join('\n');
    lines.removeRange(0, body);
    final rest = lines.join('\n');
    final panels = <OverviewPanel>[];
    void add(int from, int to, {NoteFence? fence, String title = ''}) {
      var (start, end) = (from, to);
      while (start < end && lines[start].trim().isEmpty) {
        start++;
      }
      while (end > start && lines[end - 1].trim().isEmpty) {
        end--;
      }
      if (start == end) return;
      panels.add(
        OverviewPanel(
          text: lines.sublist(start, end).join('\n'),
          title: title,
          start: start,
          fence: fence == null
              ? null
              : NoteFence(
                  open: fence.open - start,
                  close: fence.close == null ? null : fence.close! - start,
                  body: fence.body,
                  language: fence.language,
                ),
        ),
      );
    }

    var from = 0;
    for (var at = 0; at < lines.length; at++) {
      final fence = noteFenceAt((line) => lines[line], lines.length, at);
      if (fence == null) continue;
      final end = fence.close == null ? lines.length : fence.close! + 1;
      if (const {'view', 'todo'}.contains(fence.language)) {
        var over = at - 1;
        while (over >= from && lines[over].trim().isEmpty) {
          over--;
        }
        final title = over < from
            ? null
            : RegExp(r'^ {0,3}#{1,6}\s+(.*?)(?:\s+#+)?\s*$')
                  .firstMatch(lines[over])
                  ?.group(1);
        final start = title == null ? at : over;
        add(from, start);
        add(start, end, fence: fence, title: title ?? '');
        from = end;
      }
      at = end - 1;
    }
    add(from, lines.length);
    return OverviewPanels._(head, rest, panels);
  }

  /// What is before the panels: the properties.
  final String head;

  /// What is after it, which the lines of the panels are counted in.
  final String body;

  /// The panels, in order.
  final List<OverviewPanel> panels;

  /// The note with [panels] in the place of its own.
  String withPanels(List<OverviewPanel> panels) => [
    if (head.isNotEmpty) head,
    if (panels.isNotEmpty)
      '${[for (final panel in panels) panel.text].join('\n\n')}\n'
    else if (head.isNotEmpty)
      '',
  ].join('\n');

  /// The note with [source] in the view [panel], the one at [at] when its note
  /// was read: there if it still is, else in the first that is the same. Null
  /// when it is gone.
  String? withView(OverviewPanel panel, int at, String source) {
    final to = at < panels.length && panels[at].text == panel.text
        ? at
        : panels.indexWhere((it) => it.text == panel.text);
    return to < 0
        ? null
        : withPanels([...panels]..[to] = panels[to].withSource(source));
  }

  /// The note with its text alone, which is what the standard Overview is
  /// under.
  String get standard => withPanels([
    for (final panel in panels)
      if (panel.fence == null) panel,
  ]);

  /// [panels] as they are laid out where there are two columns: one that is
  /// whole alone, and those half as wide that follow one another together.
  static List<List<OverviewPanel>> rows(List<OverviewPanel> panels) {
    final rows = <List<OverviewPanel>>[];
    for (final panel in panels) {
      if (panel.half && (rows.lastOrNull?.last.half ?? false)) {
        rows.last.add(panel);
      } else {
        rows.add([panel]);
      }
    }
    return rows;
  }
}
