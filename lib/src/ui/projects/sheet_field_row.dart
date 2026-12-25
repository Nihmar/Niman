/// One declared field on a note's sheet (#1591): its label and its value, with
/// the way to set, change and clear a value of its kind.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/frontmatter/typed_fields.dart';
import 'package:niman/src/links/link_path.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/property_links.dart' show wholeLinkOf;
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/sheet_values.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/projects/story_date.dart';
import 'package:niman/src/ui/frontmatter_inline.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/name_dialog.dart';
import 'package:niman/src/ui/os_pickers.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/projects/sheet_actions.dart';
import 'package:niman/src/ui/projects/sheet_picture.dart';
import 'package:niman/src/ui/projects/sheet_row.dart';
import 'package:niman/src/ui/projects/story/story_date_dialog.dart';
import 'package:niman/src/ui/projects/story/story_text.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// What an empty value reads as.
const String sheetNothing = '—';

/// The row of [field], holding [value].
final class SheetFieldRow extends StatelessWidget {
  /// Creates the row; [value] is null when the note has no such property.
  const new({
    required this.field,
    required this.value,
    required this.actions,
    this.pictureHeight = 200,
    super.key,
  });

  /// The field, as declared.
  final ProjectField field;

  /// What the note has for it.
  final SheetValue? value;

  /// What the row does.
  final SheetActions actions;

  /// How tall a picture may be.
  final double pictureHeight;

  /// The key the note writes, which may be in other capitals than the
  /// declaration's.
  String get _key => value?.key ?? field.key;

  String get _text => value?.text ?? '';

  void _set(String text) => actions.onSet(_key, sheetYaml(field.kind, text));

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    final fixed = value != null && !value.editableAs(field.kind);
    return SheetRow(
      key: Key('sheet-field-${field.key}'),
      label: field.label,
      actions: fixed ? [_clear(enabled: true)] : _actions(context),
      child: fixed ? _asWritten(context, value.written) : _value(context),
    );
  }

  Widget _asWritten(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
  );

  List<Widget> _actions(BuildContext context) => switch (field.kind) {
    ProjectFieldKind.picture => [
      SheetRowButton(
        key: Key('sheet-pick-${field.key}'),
        icon: Icons.image_outlined,
        tooltip: AppStrings.epubCoverChoose,
        onPressed: () => unawaited(_pickPicture()),
      ),
      _clear(enabled: _text.isNotEmpty),
    ],
    ProjectFieldKind.date ||
    ProjectFieldKind.storyDate => [_clear(enabled: _text.isNotEmpty)],
    ProjectFieldKind.link ||
    ProjectFieldKind.links ||
    ProjectFieldKind.file => [
      SheetRowButton(
        key: Key('sheet-pick-${field.key}'),
        icon: field.kind != ProjectFieldKind.links && _text.isNotEmpty
            ? Icons.edit_outlined
            : Icons.add,
        tooltip: AppStrings.actionChoose,
        onPressed: () => unawaited(_pickLink(context)),
      ),
    ],
    _ => const [],
  };

  Widget _clear({required bool enabled}) => SheetRowButton(
    key: Key('sheet-clear-${field.key}'),
    icon: Icons.close,
    tooltip: AppStrings.actionClear,
    onPressed: enabled ? () => actions.onSet(_key, '') : null,
  );

  Widget _value(BuildContext context) {
    switch (field.kind) {
      case ProjectFieldKind.boolean:
        return _boolean(context);
      case ProjectFieldKind.choice:
        return _choice();
      case ProjectFieldKind.link:
      case ProjectFieldKind.links:
      case ProjectFieldKind.file:
        return _links(context);
      case ProjectFieldKind.picture:
        return _text.isEmpty
            ? _asWritten(context, sheetNothing)
            : Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SheetPicture(
                    value: _text,
                    find: actions.findPicture,
                    height: pictureHeight,
                  ),
                ),
              );
      case ProjectFieldKind.storyDate:
        return _storyDate(context);
      case ProjectFieldKind.date:
      case ProjectFieldKind.text:
      case ProjectFieldKind.number:
        return _written(context, date: field.kind == ProjectFieldKind.date);
    }
  }

  /// A value that is typed, or a day that is picked: where it is under a
  /// pointer, in a dialog of its own under a thumb.
  Widget _written(BuildContext context, {required bool date}) {
    if (pointerDense(Theme.of(context))) {
      return FrontmatterInlineValue(
        key: Key('sheet-value-${field.key}'),
        value: _text,
        date: date,
        maxLines: null,
        nothing: sheetNothing,
        onCommit: _set,
      );
    }
    return InkWell(
      key: Key('sheet-value-${field.key}'),
      onTap: () => unawaited(date ? _pickDay(context) : _type(context)),
      child: _asWritten(context, _text.isEmpty ? sheetNothing : _text),
    );
  }

  Future<void> _type(BuildContext context) async {
    final typed = await showNameDialog(
      context,
      title: field.label,
      initial: _text,
    );
    if (typed != null && typed != _text) _set(typed);
  }

  Future<void> _pickDay(BuildContext context) async {
    final day = await showDayPicker(
      context,
      initialDate: DateTime.tryParse(_text) ?? DateTime.now(),
      firstDate: DateTime(1),
      lastDate: DateTime(9999),
    );
    if (day != null) _set(day.toIso8601String().substring(0, 10));
  }

  ProjectCalendars get _calendars => actions.calendars ?? ProjectCalendars();

  /// A day of the story: by the names of its calendar, and picked in a dialog.
  Widget _storyDate(BuildContext context) => InkWell(
    key: Key('sheet-value-${field.key}'),
    onTap: () => unawaited(_pickStoryDate(context)),
    child: _asWritten(
      context,
      _text.isEmpty
          ? sheetNothing
          : storyFieldText(_calendars.main, field, _text),
    ),
  );

  Future<void> _pickStoryDate(BuildContext context) async {
    final day = await showStoryDateDialog(
      context,
      title: field.label,
      calendars: _calendars,
      initial: StoryDate.tryParse(_text),
      onNewCalendar: actions.onNewCalendar,
    );
    if (day != null && '$day' != _text) _set('$day');
  }

  Widget _boolean(BuildContext context) {
    final value = bool.tryParse(_text, caseSensitive: false);
    // What is written there and is neither is shown, not read as no.
    if (value == null && _text.isNotEmpty) {
      return Row(
        children: [
          _checkbox(null),
          Expanded(child: _asWritten(context, _text)),
        ],
      );
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: _checkbox(value),
    );
  }

  /// Yes, no and nothing, in turn.
  Widget _checkbox(bool? value) => Checkbox(
    key: Key('sheet-value-${field.key}'),
    tristate: true,
    value: value,
    onChanged: (value) => _set(value == null ? '' : '$value'),
  );

  Widget _choice() {
    final chosen = field.choices
        .where((choice) => choice.toLowerCase() == _text.toLowerCase())
        .firstOrNull;
    final value = chosen ?? _text;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: MenuChoiceButton<String>(
        key: Key('sheet-value-${field.key}'),
        value: value,
        options: [
          ('', sheetNothing),
          for (final choice in field.choices) (choice, choice),
          // One the type does not offer is still what the note says.
          if (chosen == null && _text.isNotEmpty) (_text, _text),
        ],
        itemKey: (value) => Key('sheet-choice-${field.key}-$value'),
        onChanged: (picked) {
          if (picked != value) _set(picked);
        },
      ),
    );
  }

  Widget _links(BuildContext context) {
    final texts = value?.texts ?? const <String>[];
    if (texts.isEmpty) return _asWritten(context, sheetNothing);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        children: [
          for (final (index, text) in texts.indexed)
            InputChip(
              key: Key('sheet-link-${field.key}-$index'),
              label: Text(
                sheetLinkName(text),
                style: TextStyle(
                  color: _isDead(text)
                      ? theme.colorScheme.outline
                      : _linkOf(text) == null
                      ? null
                      : theme.colorScheme.primary,
                ),
              ),
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              onPressed: switch (_linkOf(text)) {
                final link? => () => actions.onOpenLink(context, link),
                null => null,
              },
              deleteButtonTooltipMessage: AppStrings.actionClear,
              onDeleted: () => _removeLink(index),
            ),
        ],
      ),
    );
  }

  /// The link that [text] is. The name of a file and an address, written in a
  /// field of a file by hand, stand for the links to them; null for any other
  /// words.
  String? _linkOf(String text) {
    if (wholeLinkOf(text) != null) return text;
    if (field.kind != ProjectFieldKind.file) return null;
    if (LinkPaths.hasScheme(text)) return '[$text](<$text>)';
    return p.posix.extension(text).isEmpty ? null : '[[$text]]';
  }

  bool _isDead(String text) => switch (wholeLinkOf(text)) {
    WikiLink(:final ref) => actions.deadLinks.wikiIsDead(ref),
    MarkdownLink(:final href) => actions.deadLinks.hrefIsDead(href),
    null => false,
  };

  void _removeLink(int index) {
    final items = [...value!.items]..removeAt(index);
    actions.onSet(_key, items.isEmpty ? '' : frontmatterListYaml(items));
  }

  Future<void> _pickLink(BuildContext context) async {
    final link = field.kind == ProjectFieldKind.file
        ? await actions.pickFile(context, field)
        : await actions.pickLink(context, field);
    if (link == null) return;
    if (field.kind != ProjectFieldKind.links) return _set(link);
    // One that is there already is not written twice.
    if (value?.texts.contains(link) ?? false) return;
    actions.onSet(
      _key,
      frontmatterListYaml([...?value?.items, frontmatterFlowItem(link)]),
    );
  }

  Future<void> _pickPicture() async {
    final path = await actions.pickPicture();
    if (path != null) _set(path);
  }
}

/// What the link [text] is called: the words it is written with, else the name
/// of what it names; the text itself when it is no link.
String sheetLinkName(String text) => switch (wholeLinkOf(text)) {
  WikiLink(:final ref) => ref.alias ?? p.posix.basename(ref.target),
  _ => text,
};
