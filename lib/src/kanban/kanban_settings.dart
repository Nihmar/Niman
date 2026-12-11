import 'package:niman/src/frontmatter/parser.dart' show frontmatterBlock;
import 'package:yaml/yaml.dart';

/// The frontmatter key holding the card limit of each column (#1489).
const String kanbanLimitsKey = 'limits';

/// The frontmatter key listing the collapsed columns (#1489).
const String kanbanCollapsedKey = 'collapsed';

/// The settings a board keeps in its own frontmatter (#1489): a card limit
/// per column and the columns shown collapsed, both keyed by the column's
/// heading as written.
///
/// ```yaml
/// limits: {Doing: 3, "To do": 8}
/// collapsed: [Done]
/// ```
///
/// A setting naming a column the board does not have is ignored, and kept
/// in the file: the board never rewrites what it does not own.
final class KanbanSettings {
  /// Creates the settings of a board.
  const new({this.limits = const {}, this.collapsed = const {}});

  /// A board with no setting.
  static const KanbanSettings none = KanbanSettings();

  /// The card limit of each column that has one, by heading.
  final Map<String, int> limits;

  /// The headings of the collapsed columns.
  final Set<String> collapsed;

  /// The limit of column [name], or null when it has none.
  int? limitOf(String name) => limits[name];

  /// Whether column [name] is collapsed.
  bool isCollapsed(String name) => collapsed.contains(name);

  /// Whether column [name] holds more than its limit allows: a limit is a
  /// warning the board shows, never a refusal of a move.
  bool isOver(String name, int count) {
    final limit = limits[name];
    return limit != null && count > limit;
  }
}

/// The settings the frontmatter of [text] holds.
///
/// Read with the YAML parser, so the flow form the board writes and a block
/// mapping or list written by hand are the same. A limit that is not a
/// whole number above zero, and a block that does not parse, read as no
/// setting.
KanbanSettings readKanbanSettings(String text) {
  final block = frontmatterBlock(text);
  if (block == null ||
      !(block.text.contains(kanbanLimitsKey) ||
          block.text.contains(kanbanCollapsedKey))) {
    return KanbanSettings.none;
  }
  final Object? doc;
  try {
    doc = loadYaml(block.text);
  } on Object {
    return KanbanSettings.none;
  }
  if (doc is! Map) return KanbanSettings.none;
  return KanbanSettings(
    limits: _limitsOf(doc[kanbanLimitsKey]),
    collapsed: _namesOf(doc[kanbanCollapsedKey]),
  );
}

Map<String, int> _limitsOf(Object? raw) {
  final limits = <String, int>{};
  if (raw is! Map) return limits;
  for (final MapEntry(:key, :value) in raw.entries) {
    final limit = value is int ? value : int.tryParse('$value');
    if (limit != null && limit > 0) limits['$key'] = limit;
  }
  return limits;
}

Set<String> _namesOf(Object? raw) {
  if (raw is List) {
    return {
      for (final item in raw)
        if (item != null && '$item'.trim().isNotEmpty) '$item'.trim(),
    };
  }
  if (raw is String && raw.trim().isNotEmpty) return {raw.trim()};
  return const <String>{};
}
