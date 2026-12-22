import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/shelf/details/next_field.dart';

/// A field of text that offers what the library already has while it is typed
/// in.
///
/// Nothing is taken that was not picked: **Enter**, and the keyboard's *next*
/// of a phone, leave what was typed, unless the arrows went to an offer.
final class SuggestField<T extends Object> extends StatefulWidget {
  /// A field over [controller], which offers what [suggest] answers for the
  /// text, each shown as [labelOf]. The one picked puts its [textOf] in the
  /// field, and is told to [onPicked].
  const new({
    required this.controller,
    required this.suggest,
    required this.textOf,
    required this.labelOf,
    required this.fieldKey,
    required this.decoration,
    this.onPicked,
    this.focusNode,
    this.keyboardType,
    this.capitalization = TextCapitalization.none,
    super.key,
  });

  /// The text.
  final TextEditingController controller;

  /// What there is for a text.
  final FutureOr<List<T>> Function(String typed) suggest;

  /// What an offer writes in the field.
  final String Function(T offer) textOf;

  /// How an offer is shown.
  final String Function(T offer) labelOf;

  /// Told of the offer picked, its text in the field.
  final ValueChanged<T>? onPicked;

  /// The key of the field itself.
  final Key fieldKey;

  /// How the field looks.
  final InputDecoration decoration;

  /// The field's focus, when it is asked for from outside.
  final FocusNode? focusNode;

  /// The keyboard.
  final TextInputType? keyboardType;

  /// What the keyboard writes in capitals.
  final TextCapitalization capitalization;

  @override
  State<SuggestField<T>> createState() => _SuggestFieldState<T>();
}

final class _SuggestFieldState<T extends Object>
    extends State<SuggestField<T>> {
  late final FocusNode _own = FocusNode();
  final ValueNotifier<int> _at = ValueNotifier<int>(-1);
  List<T> _offers = [];
  AutocompleteOnSelected<T>? _select;

  // The text there was, or the one picked: nothing is offered for it.
  late String _settled;

  FocusNode get _focus => widget.focusNode ?? _own;

  @override
  void initState() {
    super.initState();
    _settled = widget.controller.text;
  }

  @override
  void dispose() {
    _own.dispose();
    _at.dispose();
    super.dispose();
  }

  Future<List<T>> _ask(TextEditingValue value) async {
    final typed = value.text.trim();
    var offers = <T>[];
    if (typed.isNotEmpty && value.text != _settled && _focus.hasFocus) {
      offers = [
        for (final offer in await widget.suggest(typed))
          if (widget.textOf(offer) != typed) offer,
      ];
      // An answer for a text that is no longer there.
      if (!mounted || widget.controller.text != value.text) return _offers;
    }
    _at.value = -1;
    return _offers = offers;
  }

  void _picked(T offer) {
    _settled = widget.controller.text;
    _offers = [];
    _at.value = -1;
    widget.onPicked?.call(offer);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || _offers.isEmpty) return KeyEventResult.ignored;
    // The list goes, and what is not seen is not picked.
    if (event.logicalKey == LogicalKeyboardKey.escape) _offers = [];
    final step = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown => 1,
      LogicalKeyboardKey.arrowUp => -1,
      _ => 0,
    };
    if (step == 0) return KeyEventResult.ignored;
    _at.value = (_at.value + step).clamp(-1, _offers.length - 1);
    return KeyEventResult.handled;
  }

  void _submitted(String _) {
    final at = _at.value;
    if (at >= 0 && at < _offers.length) {
      _select?.call(_offers[at]);
    } else {
      focusNextField(context);
    }
  }

  @override
  Widget build(BuildContext context) => RawAutocomplete<T>(
    textEditingController: widget.controller,
    focusNode: _focus,
    optionsBuilder: _ask,
    displayStringForOption: widget.textOf,
    onSelected: _picked,
    optionsViewOpenDirection: OptionsViewOpenDirection.mostSpace,
    fieldViewBuilder: (context, controller, focus, _) => Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _key,
      child: TextField(
        key: widget.fieldKey,
        controller: controller,
        focusNode: focus,
        keyboardType: widget.keyboardType,
        textCapitalization: widget.capitalization,
        textInputAction: TextInputAction.next,
        // [_submitted] says where the focus goes.
        onEditingComplete: () {},
        onSubmitted: _submitted,
        decoration: widget.decoration,
      ),
    ),
    optionsViewBuilder: (context, select, offers) {
      // The list of before opens again with the field.
      if (widget.controller.text == _settled) return const SizedBox.shrink();
      _select = select;
      return _Offers<T>(
        offers: offers.toList(),
        labelOf: widget.labelOf,
        at: _at,
        onPicked: select,
      );
    },
  );
}

/// The offers, under the field or over it.
final class _Offers<T extends Object> extends StatelessWidget {
  const new({
    required this.offers,
    required this.labelOf,
    required this.at,
    required this.onPicked,
  });

  final List<T> offers;
  final String Function(T offer) labelOf;
  final ValueNotifier<int> at;
  final ValueChanged<T> onPicked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: AlignmentDirectional.topStart,
      heightFactor: 1,
      child: Material(
        elevation: 4,
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 240),
          child: ValueListenableBuilder<int>(
            valueListenable: at,
            builder: (context, at, _) => ListView.builder(
              key: const Key('suggestions'),
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemCount: offers.length,
              itemBuilder: (context, i) => InkWell(
                onTap: () => onPicked(offers[i]),
                child: Container(
                  constraints: BoxConstraints(minHeight: theme.menuItemHeight),
                  color: i == at ? theme.focusColor : null,
                  alignment: AlignmentDirectional.centerStart,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Text(labelOf(offers[i])),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
