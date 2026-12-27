/// What colours a flowchart draft's steps and groups, and how it is
/// changed (#1584).
library;

import 'dart:ui';

import 'package:niman/src/diagrams/builder/draft_colour.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_removal.dart';
import 'package:niman/src/diagrams/builder/look_draft.dart';
import 'package:niman/src/diagrams/css_color.dart';
import 'package:niman/src/diagrams/flow_node_style.dart';

/// The properties that are a part's colour; a width or a dash is not.
const List<String> _coloured = ['fill', 'stroke', 'color'];

/// Where a part's colour comes from.
///
/// It is one the builder offers (`ready`), one of the chart's own classes
/// (`className`), or written by hand when neither. `shown` is what it is
/// drawn in, null where that cannot be read.
typedef PartColour = ({DraftColour? ready, String? className, Color? shown});

/// The colours of a chart's steps and groups.
extension FlowchartColours on FlowchartDraft {
  /// The chart's own classes that give a colour, with it.
  Map<String, Color?> get colourClasses {
    final classes = <String, Color?>{};
    for (final look in looks) {
      if (look is! ClassDefDraft) continue;
      final own = _colours(look.look);
      if (own.isEmpty) continue;
      for (final name in look.names) {
        if (name != 'default') classes[name] = _shown(own) ?? classes[name];
      }
    }
    return classes;
  }

  /// What colours the step or group [id], or null when nothing does.
  PartColour? colourOf(String id) {
    final own = {
      for (final look in looks)
        if (look is StyleDraft && look.id == id) ..._colours(look.look),
    };
    if (own.isNotEmpty) {
      return (ready: _ready(own), className: null, shown: _shown(own));
    }
    final classes = colourClasses;
    for (final name in classesOf(id).reversed) {
      if (classes.containsKey(name)) {
        return (ready: null, className: name, shown: classes[name]);
      }
    }
    return null;
  }

  /// The classes the step or group [id] has, in the order it was given them.
  List<String> classesOf(String id) => [
    for (final leading in [true, false]) ...[
      for (final look in looks)
        if (look is ClassUseDraft &&
            look.leading == leading &&
            look.ids.contains(id))
          ...look.classes,
      if (leading) ?step(id)?.className,
    ],
  ];

  /// This chart with the step or group [id] in [colours], or in none when
  /// null: its own classes that colour it go, and what else its `style`
  /// says stays.
  FlowchartDraft withColour(String id, ColourSet? colours) {
    final plain = _withoutColour(id);
    if (colours == null) return plain;
    final text =
        'fill:${colours.fill},stroke:${colours.stroke},color:${colours.text}';
    final at = plain.looks.lastIndexWhere(
      (look) => look is StyleDraft && look.id == id,
    );
    if (at < 0) {
      return plain.copyWith(looks: [...plain.looks, StyleDraft(id, text)]);
    }
    final own = plain.looks[at] as StyleDraft;
    return plain.copyWith(
      looks: [...plain.looks]..[at] = own.withLook('$text,${own.look}'),
    );
  }

  /// This chart with a copy of step [id] at the end, in its group and with
  /// its look; not its arrows.
  FlowchartDraft duplicateStep(String id) {
    final step = this.step(id)!;
    final fresh = freshId;
    final next = addStep(
      label: step.label,
      shape: step.shape,
      group: step.group,
    );
    final copy = next.step(fresh)!;
    if (isState) return next;
    return next.copyWith(
      steps: [...steps, copy.withClass(step.className)],
      looks: [
        for (final look in looks)
          if (look is ClassUseDraft && look.ids.contains(id))
            look.withIds([...look.ids, copy.id])
          else
            look,
        for (final look in looks)
          if (look is StyleDraft && look.id == id)
            StyleDraft(copy.id, look.look),
      ],
    );
  }

  /// This chart with the step or group [id] coloured by the class [name]
  /// alone.
  FlowchartDraft withColourClass(String id, String name) {
    final plain = _withoutColour(id);
    if (plain.classesOf(id).contains(name)) return plain;
    if (plain.step(id) case final step? when step.className == null) {
      return plain.copyWith(
        steps: [
          for (final other in plain.steps)
            if (identical(other, step)) other.withClass(name) else other,
        ],
      );
    }
    return plain.copyWith(
      looks: [
        ...plain.looks,
        ClassUseDraft([id], [name]),
      ],
    );
  }

  FlowchartDraft _withoutColour(String id) {
    final colouring = colourClasses.keys.toSet();
    final emptied = <int>{};
    final looks = <LookDraft>[];
    for (final look in this.looks) {
      if (look is StyleDraft && look.id == id) {
        final rest = _properties(look.look)
          ..removeWhere((property) => _coloured.contains(property.name));
        if (rest.isEmpty) emptied.add(looks.length);
        final text = [for (final property in rest) property.text].join(',');
        looks.add(
          rest.isEmpty || _colours(look.look).isEmpty
              ? look
              : look.withLook(text),
        );
      } else if (look is ClassUseDraft &&
          look.ids.contains(id) &&
          look.classes.any(colouring.contains)) {
        final rest = [
          for (final name in look.classes)
            if (!colouring.contains(name)) name,
        ];
        final others = [
          for (final other in look.ids)
            if (other != id) other,
        ];
        if (others.isNotEmpty) looks.add(look.withIds(others));
        if (rest.isNotEmpty) {
          looks.add(
            ClassUseDraft(
              [id],
              rest,
              leading: look.leading,
              kept: others.isEmpty ? look.kept : const [],
            ),
          );
        } else if (others.isEmpty) {
          emptied.add(looks.length);
          looks.add(look);
        }
      } else {
        looks.add(look);
      }
    }
    return withoutParts(
      copyWith(
        looks: looks,
        steps: [
          for (final step in steps)
            if (step.id == id && colouring.contains(step.className))
              step.withClass(null)
            else
              step,
        ],
      ),
      looks: emptied,
    );
  }
}

List<({String name, String value, String text})> _properties(String look) => [
  for (final text in FlowNodeStyle.propertiesOf(look))
    if (text.trim().isNotEmpty)
      (
        name: text.split(':').first.trim().toLowerCase(),
        value: text.contains(':')
            ? text.substring(text.indexOf(':') + 1).trim()
            : '',
        text: text.trim(),
      ),
];

Map<String, String> _colours(String look) => {
  for (final (:name, :value, text: _) in _properties(look))
    if (_coloured.contains(name)) name: value,
};

Color? _shown(Map<String, String> colours) {
  for (final name in _coloured) {
    if (colours[name] case final value?) {
      if (parseCssColor(value) case final color?) return color;
    }
  }
  return null;
}

DraftColour? _ready(Map<String, String> colours) {
  for (final ready in DraftColour.values) {
    if (colours['fill'] == ready.fill &&
        colours['stroke'] == ready.stroke &&
        colours['color'] == ready.text) {
      return ready;
    }
  }
  return null;
}
