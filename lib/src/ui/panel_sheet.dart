/// A lazy list in a sheet from the bottom on a phone, in a dialog where a
/// pointer is: what a pop-up menu cannot hold, since it measures its rows.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/pointer_density.dart';

/// Shows [panel] in a sheet from the bottom on a phone and a dialog where a
/// pointer is, marked [sheetKey]: for what is a lazy list, which a pop-up
/// menu cannot hold (it measures its rows). Resolves to what the panel
/// pops with, or null when it was dismissed.
Future<T?> showPanelSheet<T>(
  BuildContext context, {
  required String sheetKey,
  required Widget panel,
}) {
  final height = MediaQuery.sizeOf(context).height;
  if (pointerDense(Theme.of(context))) {
    return showDialog<T>(
      context: context,
      builder: (context) => Dialog(
        child: SizedBox(
          key: Key(sheetKey),
          width: 480,
          height: math.min(640, height * 0.8),
          child: panel,
        ),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: SizedBox(key: Key(sheetKey), height: height * 0.8, child: panel),
    ),
  );
}
