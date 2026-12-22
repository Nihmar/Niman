import 'package:flutter/widgets.dart';
import 'package:niman/src/epub/details/epub_author.dart';

/// An author of the form: the name, and how it is sorted.
final class AuthorRow {
  /// The row of [author], or an empty one.
  new([EpubAuthor author = const EpubAuthor('')])
    : place = author.place,
      name = TextEditingController(text: author.name),
      fileAs = TextEditingController(text: author.fileAs),
      _named = author.name;

  /// Which of the book's creators it is; null for one put in.
  int? place;

  /// The name.
  final TextEditingController name;

  /// How it is sorted.
  final TextEditingController fileAs;

  /// The name's focus.
  final FocusNode focus = FocusNode();

  /// Whether the field for how it is sorted is on screen: it was asked for,
  /// or the name changed and it did not.
  bool get showsFileAs => _asked || _stale;

  bool _asked = false;
  bool _stale = false;
  String _named;

  /// The author as typed.
  EpubAuthor get author =>
      EpubAuthor(name.text, fileAs: fileAs.text, place: place);

  /// Puts the field for how it is sorted on screen.
  void askFileAs() => _asked = true;

  /// Takes [author], picked among those of the library.
  void take(EpubAuthor author) {
    _named = author.name;
    name.text = author.name;
    fileAs.text = author.fileAs;
    _stale = false;
  }

  /// The name was typed: how it was sorted follows it when it was the name
  /// turned round, and comes on screen when it was something else, for it is
  /// another's now.
  void renamed() {
    if (name.text == _named) return;
    final sorted = fileAs.text.trim();
    if (sorted.isNotEmpty && !showsFileAs) {
      if (sorted == turned(_named)) {
        fileAs.text = turned(name.text);
      } else {
        _stale = true;
      }
    }
    _named = name.text;
  }

  /// [name] with its last word first: `Svevo, Italo`.
  static String turned(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.length < 2) return words.first;
    return '${words.last}, ${words.take(words.length - 1).join(' ')}';
  }

  /// Lets go of it.
  void dispose() {
    name.dispose();
    fileAs.dispose();
    focus.dispose();
  }
}
