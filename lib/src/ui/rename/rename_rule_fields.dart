import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/rename/rename_date.dart';
import 'package:niman/src/rename/rename_rule.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/rename/rename_words.dart';
import 'package:niman/src/ui/strings.dart';

/// The settings of one rule of a rename.
final class RenameRuleFields extends StatelessWidget {
  /// The settings of [rule], handing on each change.
  const new({required this.rule, required this.onChanged, super.key});

  /// The rule.
  final RenameRule rule;

  /// Hears the rule as it is changed.
  final ValueChanged<RenameRule> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: switch (rule) {
      final CleanRule rule => [
        Wrap(
          spacing: 8,
          children: [
            _flag(
              'underscores',
              AppStrings.renameRulesCleanUnderscores,
              rule.copyWith(underscores: !rule.underscores),
              on: rule.underscores,
            ),
            _flag(
              'spaces',
              AppStrings.renameRulesCleanSpaces,
              rule.copyWith(spaces: !rule.spaces),
              on: rule.spaces,
            ),
            _flag(
              'copies',
              AppStrings.renameRulesCleanCopies,
              rule.copyWith(copies: !rule.copies),
              on: rule.copies,
            ),
            _flag(
              'accents',
              AppStrings.renameRulesCleanAccents,
              rule.copyWith(accents: !rule.accents),
              on: rule.accents,
            ),
          ],
        ),
      ],
      final DateRule rule => [
        _pair(
          _choice(
            'format',
            AppStrings.renameRulesDateFormat,
            rule.format,
            RenameDateFormat.values,
            renameDateFormatName,
            (format) => rule.copyWith(format: format),
          ),
          _choice(
            'place',
            AppStrings.renameRulesPlace,
            rule.place,
            RenamePlace.values,
            renamePlaceName,
            (place) => rule.copyWith(place: place),
          ),
        ),
      ],
      final CaseRule rule => [
        _choice(
          'letters',
          AppStrings.renameRulesRuleCase,
          rule.letters,
          RenameCase.values,
          renameCaseName,
          (letters) => CaseRule(letters, on: rule.on),
        ),
      ],
      final FindRule rule => [
        _pair(
          _text(
            'find',
            AppStrings.editorFindHint,
            rule.find,
            (find) => rule.copyWith(find: find),
          ),
          _text(
            'replace',
            AppStrings.replaceWithLabel,
            rule.replace,
            (replace) => rule.copyWith(replace: replace),
          ),
        ),
        Wrap(
          spacing: 8,
          children: [
            _flag(
              'regex',
              AppStrings.editorFindRegexTooltip,
              rule.copyWith(regex: !rule.regex),
              on: rule.regex,
            ),
            _flag(
              'case',
              AppStrings.replaceCaseSensitive,
              rule.copyWith(matchCase: !rule.matchCase),
              on: rule.matchCase,
            ),
          ],
        ),
        if (rule.broken)
          Text(
            AppStrings.renameRulesFindBroken,
            key: const Key('rename-find-broken'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
      final NumberRule rule => [
        _pair(
          _text(
            'from',
            AppStrings.renameRulesNumberFrom,
            '${rule.from}',
            (from) => rule.copyWith(from: int.tryParse(from) ?? 0),
            number: true,
          ),
          _choice(
            'digits',
            AppStrings.renameRulesNumberDigits,
            rule.digits,
            {1, 2, 3, 4, rule.digits}.toList(),
            (digits) => '1'.padLeft(digits, '0'),
            (digits) => rule.copyWith(digits: digits),
          ),
        ),
        _choice(
          'place',
          AppStrings.renameRulesPlace,
          rule.place == RenamePlace.stay ? RenamePlace.start : rule.place,
          const [RenamePlace.start, RenamePlace.end],
          renamePlaceName,
          (place) => rule.copyWith(place: place),
        ),
      ],
      final TemplateRule rule => [
        _TemplateField(
          template: rule.template,
          onChanged: (text) => onChanged(TemplateRule(text, on: rule.on)),
        ),
      ],
    },
  );

  Widget _pair(Widget first, Widget second) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      Expanded(child: first),
      Expanded(child: second),
    ],
  );

  Widget _flag(
    String key,
    String label,
    RenameRule turned, {
    required bool on,
  }) => FilterChip(
    key: Key('rename-field-$key'),
    label: Text(label),
    selected: on,
    onSelected: (_) => onChanged(turned),
  );

  Widget _choice<T extends Object>(
    String key,
    String label,
    T value,
    List<T> values,
    String Function(T value) name,
    RenameRule Function(T value) change,
  ) => MenuChoiceButton<T>(
    key: Key('rename-field-$key'),
    value: value,
    decoration: InputDecoration(labelText: label),
    options: [for (final it in values) (it, name(it))],
    itemKey: (it) => Key('rename-field-$key-${it is Enum ? it.name : it}'),
    onChanged: (it) => onChanged(change(it)),
  );

  Widget _text(
    String key,
    String label,
    String value,
    RenameRule Function(String text) change, {
    bool number = false,
  }) => TextFormField(
    key: Key('rename-field-$key'),
    initialValue: value,
    decoration: InputDecoration(labelText: label),
    keyboardType: number ? TextInputType.number : null,
    inputFormatters: number
        ? [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(9),
          ]
        : null,
    autocorrect: false,
    onChanged: (text) => onChanged(change(text)),
  );
}

/// The text of a template, and the words that can be put in it where the
/// caret is.
final class _TemplateField extends StatefulWidget {
  const new({required this.template, required this.onChanged});

  final String template;
  final ValueChanged<String> onChanged;

  @override
  State<_TemplateField> createState() => _TemplateFieldState();
}

final class _TemplateFieldState extends State<_TemplateField> {
  late final TextEditingController _text = TextEditingController(
    text: widget.template,
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _insert(RenameToken token) {
    final (text, at) = (_text.text, _text.selection);
    final (start, end) = at.isValid
        ? (at.start, at.end)
        : (text.length, text.length);
    final before = text.substring(0, start);
    final gap = before.isEmpty || before.endsWith(' ') ? '' : ' ';
    final written = '$before$gap${token.written}';
    _text.value = TextEditingValue(
      text: '$written${text.substring(end)}',
      selection: TextSelection.collapsed(offset: written.length),
    );
    widget.onChanged(_text.text);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      TextField(
        key: const Key('rename-field-template'),
        controller: _text,
        autocorrect: false,
        decoration: InputDecoration(labelText: AppStrings.homeActionTemplate),
        onChanged: widget.onChanged,
      ),
      Wrap(
        spacing: 8,
        children: [
          for (final token in RenameToken.values)
            ActionChip(
              key: Key('rename-token-${token.written}'),
              tooltip: token.written,
              label: Text(renameTokenName(token)),
              onPressed: () => _insert(token),
            ),
        ],
      ),
    ],
  );
}
