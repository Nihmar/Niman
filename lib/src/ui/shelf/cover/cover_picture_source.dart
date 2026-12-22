import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Where the picture of a cover comes from: a button of the Set cover dialog.
///
/// Another source — a search among the covers of a catalog, say — is another
/// of these in the list the dialog is given.
abstract interface class CoverPictureSource {
  /// The button's key.
  Key get key;

  /// The button's icon.
  IconData get icon;

  /// What the button says.
  String get label;

  /// Asks for a picture and gives its bytes; null when it was given up.
  ///
  /// Throws a [CoverSourceFailure] with what to say when there is none, or
  /// an `EpubCoverPictureRefused`.
  Future<Uint8List?> pick(BuildContext context);
}

/// There is no picture to be had, and [words] say why.
final class CoverSourceFailure implements Exception {
  /// Failed; the dialog says [words].
  const new(this.words);

  /// Why, in the app's language.
  final String words;

  @override
  String toString() => 'CoverSourceFailure: $words';
}
