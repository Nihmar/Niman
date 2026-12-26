import 'package:flutter/material.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/type_edits.dart';
import 'package:niman/src/ui/guide_button.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/projects/types/field_choices.dart';
import 'package:niman/src/ui/projects/types/field_example.dart';
import 'package:niman/src/ui/projects/types/field_text.dart';
import 'package:niman/src/ui/strings.dart';

/// Asks what [field] is, or a new field for none (#1601): what it is called,
/// its property, its kind and where it shows. [taken] are the properties the
/// other fields have, [kinds] the kinds of note a link can go to: the `type:`
/// and the name. Null when it is given up.
Future<ProjectField?> showFieldDialog(
  BuildContext context, {
  required Set<String> taken,
  required List<(String, String)> kinds,
  ProjectField? field,
}) => showDialog<ProjectField>(
  context: context,
  builder: (context) => _FieldDialog(field: field, taken: taken, kinds: kinds),
);

final class _FieldDialog extends StatefulWidget {
  const new({required this.field, required this.taken, required this.kinds});

  final ProjectField? field;
  final Set<String> taken;
  final List<(String, String)> kinds;

  @override
  State<_FieldDialog> createState() => _FieldDialogState();
}

final class _FieldDialogState extends State<_FieldDialog> {
  late final TextEditingController _label = TextEditingController(
    text: widget.field?.label,
  );
  late final TextEditingController _key = TextEditingController(
    text: widget.field?.key,
  );
  late List<String> _choices = widget.field?.choices ?? const [];
  late ProjectFieldKind _kind = widget.field?.kind ?? ProjectFieldKind.text;
  late String? _linksTo = widget.field?.linksTo;
  late final Set<String> _show = {...?widget.field?.show};

  /// Whether the property was typed: until then it follows the name.
  late bool _ownKey = widget.field != null;

  @override
  void dispose() {
    _label.dispose();
    _key.dispose();
    super.dispose();
  }

  void _named(String label) => setState(() {
    if (_ownKey) return;
    _key.text = label.trim().toLowerCase().replaceAll(RegExp(r'[\s:#]+'), '_');
  });

  bool get _taken => widget.taken.contains(_key.text.trim().toLowerCase());

  /// What the answers make; null while they make none.
  ProjectField? get _made {
    final key = _key.text.trim();
    if (!canBeFieldKey(key) || _taken) return null;
    if (_kind == ProjectFieldKind.choice && _choices.isEmpty) return null;
    return _fieldOf(key);
  }

  /// The field as it is so far, whose property is [key].
  ProjectField _fieldOf(String key) => ProjectField(
    key: key,
    label: _label.text.trim().isEmpty ? key : _label.text.trim(),
    kind: _kind,
    choices: _kind == ProjectFieldKind.choice ? _choices : const [],
    linksTo: _links ? _linksTo : null,
    show: _show,
  );

  bool get _links =>
      _kind == ProjectFieldKind.link || _kind == ProjectFieldKind.links;

  @override
  Widget build(BuildContext context) {
    final made = _made;
    const gap = SizedBox(height: 12);
    final theme = Theme.of(context);
    final hint = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return AlertDialog(
      key: const Key('field-dialog'),
      title: Row(
        children: [
          Expanded(
            child: Text(
              widget.field == null
                  ? AppStrings.frontmatterNewField
                  : AppStrings.frontmatterEditField,
            ),
          ),
          const GuideButton('projects#fields'),
        ],
      ),
      // Not the dialog's own scroll: it asks for the height of what is in it,
      // and the list of the values has none to say.
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('field-label'),
                controller: _label,
                autofocus: widget.field == null,
                decoration: InputDecoration(
                  labelText: AppStrings.diagramBuilderLabel,
                  helperText: AppStrings.fieldNameHint,
                  helperMaxLines: 3,
                ),
                onChanged: _named,
              ),
              gap,
              TextField(
                key: const Key('field-key'),
                controller: _key,
                decoration: InputDecoration(
                  labelText: AppStrings.frontmatterKeyLabel,
                  errorText:
                      _key.text.trim().isNotEmpty &&
                          (_taken || !canBeFieldKey(_key.text))
                      ? AppStrings.frontmatterKeyUnavailable
                      : null,
                  errorMaxLines: 3,
                ),
                onChanged: (_) => setState(() => _ownKey = true),
              ),
              gap,
              MenuChoiceButton<ProjectFieldKind>(
                key: const Key('field-kind'),
                value: _kind,
                decoration: InputDecoration(
                  labelText: AppStrings.frontmatterTypeLabel,
                  helperText: fieldKindHint(_kind),
                  helperMaxLines: 4,
                ),
                options: [
                  for (final kind in ProjectFieldKind.values)
                    (kind, fieldKindText(kind)),
                ],
                itemKey: (kind) => Key('field-kind-${kind.id}'),
                onChanged: (kind) => setState(() => _kind = kind),
              ),
              if (_kind == ProjectFieldKind.choice) ...[
                gap,
                FieldChoices(
                  values: _choices,
                  onChanged: (values) => setState(() => _choices = values),
                ),
                Text(AppStrings.fieldChoicesHint, style: hint),
              ],
              if (_links) ...[
                gap,
                MenuChoiceButton<String?>(
                  key: const Key('field-links-to'),
                  value: _linksTo,
                  decoration: InputDecoration(labelText: fieldKindText(_kind)),
                  options: [
                    (null, AppStrings.fieldLinkAny),
                    ...widget.kinds,
                    // One whose template is gone.
                    if (_linksTo case final to?
                        when !widget.kinds.any((kind) => kind.$1 == to))
                      (to, to),
                  ],
                  itemKey: (type) => Key('field-links-to-$type'),
                  onChanged: (type) => setState(() => _linksTo = type),
                ),
              ],
              gap,
              Text(AppStrings.fieldShownIn, style: theme.textTheme.labelLarge),
              Text(AppStrings.fieldSheetHint, style: hint),
              for (final (id, name) in fieldPlaces)
                CheckboxListTile(
                  key: Key('field-show-$id'),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(name),
                  subtitle: Text(fieldPlaceHint(id)),
                  value: _show.contains(id),
                  onChanged: (on) => setState(
                    () => (on ?? false) ? _show.add(id) : _show.remove(id),
                  ),
                ),
              gap,
              FieldExample(
                field: _fieldOf(_key.text.trim()),
                linked:
                    widget.kinds
                        .where((kind) => kind.$1 == _linksTo)
                        .firstOrNull
                        ?.$2 ??
                    '…',
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const Key('field-save'),
          onPressed: made == null ? null : () => Navigator.pop(context, made),
          child: Text(AppStrings.actionSave),
        ),
      ],
    );
  }
}
