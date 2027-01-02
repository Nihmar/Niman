/// Two of a form's controls side by side where a pointer is, one under the
/// other under a thumb: a window's form is short and read across, a phone's
/// is a list of rows.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/pointer_density.dart';

/// [first] and [second], with what each opens in place.
final class FormPair extends StatelessWidget {
  /// Lays out [first] and [second]; [belowFirst] and [belowSecond] are the
  /// panels they have open, which take the form's whole width.
  const new({
    required this.first,
    required this.second,
    this.belowFirst,
    this.belowSecond,
    this.firstFlex = 1,
    this.secondFlex = 1,
    super.key,
  });

  /// The control on the left.
  final Widget first;

  /// The control on the right.
  final Widget second;

  /// What [first] has open, or null.
  final Widget? belowFirst;

  /// What [second] has open, or null.
  final Widget? belowSecond;

  /// The share of the width [first] takes beside [second].
  final int firstFlex;

  /// The share of the width [second] takes beside [first].
  final int secondFlex;

  /// The least width two fields are read in side by side.
  static const double _minWidth = 340;

  @override
  Widget build(BuildContext context) {
    if (!pointerDense(Theme.of(context))) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [first, ?belowFirst, second, ?belowSecond],
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final across = constraints.maxWidth >= _minWidth;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (across)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: firstFlex, child: first),
                    const SizedBox(width: 12),
                    Expanded(flex: secondFlex, child: second),
                  ],
                )
              else ...[
                first,
                ?belowFirst,
                const SizedBox(height: 12),
                second,
              ],
              if (across) ?belowFirst,
              ?belowSecond,
            ],
          );
        },
      ),
    );
  }
}

/// The frame of a form's field that is not typed in: the label on its border,
/// as a text field's is, and [suffix] at its end.
InputDecoration formFieldFrame({
  String? label,
  Widget? suffix,
  bool enabled = true,
  bool error = false,
}) => InputDecoration(
  border: const OutlineInputBorder(),
  labelText: label,
  enabled: enabled,
  errorText: error ? '' : null,
  errorStyle: const TextStyle(height: 0, fontSize: 0),
  contentPadding: const EdgeInsetsDirectional.only(
    start: 12,
    top: 8,
    bottom: 8,
  ),
  suffixIcon: suffix,
  suffixIconConstraints: const BoxConstraints(minWidth: 32, minHeight: 32),
);
