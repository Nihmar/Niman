/// Reads a flowchart's `classDef`, `class` and `style` statements for the
/// builder (#1584).
library;

import 'package:niman/src/diagrams/builder/draft_issue.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/look_draft.dart';
import 'package:niman/src/diagrams/flow_looks.dart';
import 'package:niman/src/diagrams/flow_statements.dart';

/// Gathers the look statements while a chart is read. Whether the chart has
/// what one names is known only at its end.
final class FlowchartLookReader {
  final List<_Look> _looks = [];

  /// The ids the statements read so far name.
  Set<String> get named => {
    for (final look in _looks)
      ...switch (look.draft) {
        ClassUseDraft(:final ids) => ids,
        StyleDraft(:final id) => [id],
        ClassDefDraft() => const <String>[],
      },
  };

  /// Reads the statement [keyword] with its [rest] at diagram line
  /// [number], [leading] when it comes before every step. [after] holds the
  /// lines kept after the statement before it; what is returned holds those
  /// kept after this one.
  List<String> read(
    int number,
    String keyword,
    String rest, {
    required bool leading,
    required List<String> after,
  }) {
    final (what, gives) = FlowLooks.split(rest, keyword, number);
    final look = _Look(
      switch (keyword) {
        'classDef' => ClassDefDraft(
          [...FlowLooks.list(what)],
          gives,
          leading: leading,
        ),
        'class' => ClassUseDraft(
          [...FlowLooks.list(what)],
          [...FlowLooks.list(gives)],
          leading: leading,
        ),
        _ => StyleDraft(what, gives, leading: leading),
      },
      after,
      number,
    );
    _looks.add(look);
    return look.kept;
  }

  /// Whether a statement after the first step gives [id] a class.
  bool usesFor(String id) => _looks.any(
    (look) =>
        !look.draft.leading &&
        switch (look.draft) {
          ClassUseDraft(:final ids) => ids.contains(id),
          _ => false,
        },
  );

  /// Gives [id] the class [name] after every statement read so far: a
  /// `:::name` that comes too late to stand by its step.
  void use(String id, String name) =>
      _looks.add(_Look(ClassUseDraft([id], [name]), const [], 0));

  /// Gives [id] the class [name] before every statement that is not a
  /// leading one: a `:::name` on a group an arrow names.
  void useFirst(String id, String name) {
    final at = _looks.indexWhere((look) => !look.draft.leading);
    _looks.insert(
      at < 0 ? _looks.length : at,
      _Look(ClassUseDraft([id], [name]), const [], 0),
    );
  }

  /// The statements that name one of [ids], under the ids [renamed] gives
  /// them. One that names nothing the chart has is kept as it is written,
  /// after the statement before it.
  ///
  /// Throws a [DraftUnsupported] when it cannot be.
  List<LookDraft> finish({
    required Set<String> ids,
    required Map<String, String> renamed,
  }) {
    String idOf(String id) => renamed[id] ?? id;
    final stay = <(LookDraft, List<String>)>[];
    // Where the lines after a statement kept as written went.
    final moved = Map<List<String>, List<String>>.identity();
    for (final _Look(:draft, :kept, :after, :number) in _looks) {
      final (LookDraft? own, String? line) = switch (draft) {
        ClassDefDraft() => (draft, null),
        StyleDraft(:final id) when ids.contains(id) => (
          StyleDraft(idOf(id), draft.look, leading: draft.leading),
          null,
        ),
        StyleDraft() => (null, draft.text),
        ClassUseDraft() => _shared(draft, ids, idOf),
      };
      if (line != null) {
        // Alone, what is left of the list may be no statement at all.
        if (flowDirective(line) == null) {
          throw DraftUnsupported(number, DraftIssue.styling, line);
        }
        kept.insert(0, line);
      }
      if (own != null) {
        stay.add((own, kept));
      } else {
        moved[kept] = (moved[after] ?? after)..addAll(kept);
      }
    }
    return [
      for (final (draft, kept) in stay) draft.withKept(List.unmodifiable(kept)),
    ];
  }

  /// [use] for those of its ids that are in [ids], and as a line for the
  /// others.
  static (LookDraft?, String?) _shared(
    ClassUseDraft use,
    Set<String> ids,
    String Function(String) idOf,
  ) {
    final here = [
      for (final id in use.ids)
        if (ids.contains(id)) idOf(id),
    ];
    final gone = [
      for (final id in use.ids)
        if (!ids.contains(id)) id,
    ];
    return (
      here.isEmpty ? null : use.withIds(here),
      gone.isEmpty ? null : use.withIds(gone).text,
    );
  }
}

final class _Look {
  new(this.draft, this.after, this.number);

  final LookDraft draft;
  final List<String> after;
  final int number;
  final List<String> kept = [];
}
