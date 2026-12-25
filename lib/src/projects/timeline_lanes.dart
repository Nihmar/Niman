/// The timeline of a project by who is in it (#1597): a row for each character,
/// or for each place, with what happens to it.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/frontmatter/typed_note.dart';
import 'package:niman/src/links/link_query.dart';
import 'package:niman/src/links/property_links.dart' show wholeLinkOf;
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/timeline.dart';

/// The property of a project note that names the rows of its timeline, in their
/// order; the kinds it names none of have them all.
const String projectLanesKey = 'lanes';

/// A kind of note the timeline can have a row for each of.
typedef LaneKind = ({
  /// The kind.
  String type,

  /// What the field that names several of them calls them, or the one that
  /// names one.
  String label,

  /// What the field that names one calls it: the point of view.
  String? lead,

  /// Whether a scene names several: what can be in a scene with others cannot
  /// be in two at once, as a place can.
  bool many,
});

/// One row.
@immutable
final class TimelineLane {
  /// The row of [note]; null for what names none.
  const new({required this.items, this.note, this.leads = const {}});

  /// Whose it is.
  final TypedNote? note;

  /// What happens to it, in the order it does.
  final List<TimelineItem> items;

  /// Those of [items] that name it alone: told from its point of view.
  final Set<TimelineItem> leads;

  /// The scenes of one day with nothing that says which is first: it is in two
  /// at once, as far as the dates say.
  List<(TimelineItem, TimelineItem)> get clashes {
    final out = <(TimelineItem, TimelineItem)>[];
    final scenes = [
      for (final item in items)
        if (item.isScene) item,
    ];
    for (var at = 1; at < scenes.length; at++) {
      final (one, two) = (scenes[at - 1], scenes[at]);
      if (one.day != two.day) continue;
      final (first, second) = (one.date!.minutes, two.date!.minutes);
      if (first == null || second == null || first == second) {
        out.add((one, two));
      }
    }
    return out;
  }
}

/// The rows of a timeline for one kind of note.
@immutable
final class TimelineLanes {
  /// Creates them.
  const new({
    required this.kind,
    required this.lanes,
    required this.all,
    required this.crossing,
    this.others = const [],
  });

  /// The kind each row is one of.
  final LaneKind kind;

  /// The rows, those [projectLanesKey] names or else all that have something,
  /// the fullest first; at last one for what names none.
  final List<TimelineLane> lanes;

  /// Every note of [kind], with what happens to it, the fullest first.
  final List<TimelineLane> all;

  /// The events that name none: they happen to everyone.
  final List<TimelineItem> crossing;

  /// What [projectLanesKey] says of rows of other kinds, as written.
  final List<String> others;

  /// The rows with two scenes at once.
  List<(TimelineLane, (TimelineItem, TimelineItem))> get clashes => [
    if (kind.many)
      for (final lane in lanes)
        if (lane.note != null)
          for (final clash in lane.clashes) (lane, clash),
  ];
}

/// The kinds of note [timeline] can have rows of: those the fields of what
/// happens link to.
///
/// A link to a note of the same kind, the decision another takes the place of,
/// says which comes after which, not who is in it: it makes no rows (#1604).
List<LaneKind> laneKindsOf(ProjectTimeline timeline) {
  final many = <String, String>{};
  final one = <String, String>{};
  for (final MapEntry(key: type, value: fields) in timeline.fields.entries) {
    if (!timeline.happening.containsKey(type)) continue;
    for (final field in fields) {
      if (field.linksTo case final linked? when linked != type) {
        final to = field.kind == ProjectFieldKind.links ? many : one;
        to[linked] ??= field.label;
      }
    }
  }
  return [
    for (final type in {...many.keys, ...one.keys})
      (
        type: type,
        label: many[type] ?? one[type]!,
        lead: many.containsKey(type) ? one[type] : null,
        many: many.containsKey(type),
      ),
  ];
}

/// Reads the rows of [timeline] for [kind] among [notes], the project's, by
/// what their properties link to: the same links the sheet of a character lists
/// its scenes by.
Future<TimelineLanes> readLanes(
  ProjectTimeline timeline,
  LaneKind kind,
  List<TypedNote> notes,
  QueryResolver links,
) async {
  final alone = <String, Set<String>>{
    for (final MapEntry(key: type, value: fields) in timeline.fields.entries)
      type: {
        for (final field in fields)
          if (field.kind == ProjectFieldKind.link) field.key.toLowerCase(),
      },
  };
  LinkQuery? queryOf(String value, TypedNote note) {
    final link = wholeLinkOf(value);
    return link == null ? null : linkQueryOf(link, note.path);
  }

  final happens = [
    for (final item in timeline.dated)
      if (item.happens) item,
  ];
  final project = notes
      .where((note) => note.path == timeline.project.notePath)
      .firstOrNull;
  final asked = {
    for (final item in happens)
      item: [
        for (final MapEntry(:key, value: values) in item.note.fields.entries)
          for (final value in values)
            if (queryOf(value, item.note) case final query?)
              (
                query: query,
                alone: alone[item.note.type]?.contains(key) ?? false,
              ),
      ],
  };
  final written = <String, LinkQuery>{
    if (project != null)
      for (final value in project.fields[projectLanesKey] ?? const <String>[])
        value: ?queryOf(value, project),
  };
  final found = await links.resolveQueries([
    for (final queries in asked.values)
      for (final one in queries) one.query,
    ...written.values,
  ]);
  String? pathOf(LinkQuery query) => switch (found[query]) {
    ResolvedNote(:final note) => note.path,
    _ => null,
  };
  final items = <String, List<TimelineItem>>{
    for (final note in notes)
      if (note.type == kind.type) note.path: [],
  };
  final leads = <String, Set<TimelineItem>>{};
  final nobody = <TimelineItem>[];
  final crossing = <TimelineItem>[];
  for (final MapEntry(key: item, value: queries) in asked.entries) {
    var named = false;
    for (final (:query, :alone) in queries) {
      final path = pathOf(query);
      final lane = items[path];
      if (lane == null || path == item.note.path) continue;
      named = true;
      if (lane.lastOrNull != item) lane.add(item);
      if (alone) (leads[path!] ??= {}).add(item);
    }
    if (!named) (timeline.isEvent(item) ? crossing : nobody).add(item);
  }
  final all =
      [
        for (final note in notes)
          if (items[note.path] case final own?)
            TimelineLane(note: note, items: own, leads: leads[note.path] ?? {}),
      ]..sort((a, b) {
        final fuller = b.items.length.compareTo(a.items.length);
        return fuller != 0
            ? fuller
            : a.note!.name.toLowerCase().compareTo(b.note!.name.toLowerCase());
      });
  final byPath = {for (final lane in all) lane.note!.path: lane};
  final chosen = {for (final query in written.values) ?byPath[pathOf(query)]};
  return TimelineLanes(
    kind: kind,
    all: all,
    crossing: crossing,
    others: [
      for (final MapEntry(key: value, value: query) in written.entries)
        if (!byPath.containsKey(pathOf(query))) value,
    ],
    lanes: [
      if (chosen.isNotEmpty)
        ...chosen
      else
        for (final lane in all)
          if (lane.items.isNotEmpty) lane,
      if (nobody.isNotEmpty) TimelineLane(items: nobody),
    ],
  );
}
