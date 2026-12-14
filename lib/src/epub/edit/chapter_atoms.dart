/// The things in a block that are not characters, written as the book writes
/// them (#1534): a picture, a note's reference, a formula, a line break.
library;

import 'package:niman/src/epub/edit/chapter_entities.dart';
import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_old_inline.dart';
import 'package:niman/src/epub/edit/chapter_rewrite.dart';
import 'package:niman/src/epub/edit/chapter_rules.dart';
import 'package:niman/src/epub/edit/chapter_tokens.dart';

/// Writes atoms of one chapter.
final class AtomBank {
  /// A bank over [doc]'s [notes]; [pictureInBook] says which pictures the
  /// book has.
  new(this.doc, this.notes, this.pictureInBook);

  /// The chapter.
  final XDoc doc;

  /// Its notes.
  final NoteRules notes;

  /// Whether a picture is in the book, by its `src` as written.
  final bool Function(String src) pictureInBook;

  Map<String, XEl>? _refs;
  late Map<String, XEl> _pictures;
  late Map<String, XEl> _formulas;

  String get _source => doc.source;

  void _index() {
    if (_refs != null) return;
    final refs = <String, XEl>{};
    final pictures = <String, XEl>{};
    final formulas = <String, XEl>{};
    for (final element in doc.elements) {
      switch (element.local) {
        case 'a':
          final id = notes.cites(element);
          if (id != null) {
            final up = element.parent;
            final wrapped =
                up != null &&
                up.local == 'sup' &&
                up.children.whereType<XEl>().length == 1;
            refs.putIfAbsent(id, () => wrapped ? up : element);
          }
        case 'img':
          final src = element.attr('src');
          if (src != null) pictures.putIfAbsent(src, () => element);
        case 'svg':
          final key = mathKey(element);
          if (key != null) formulas.putIfAbsent(key, () => element);
      }
    }
    _refs = refs;
    _pictures = pictures;
    _formulas = formulas;
  }

  /// How the book writes [atom]; [gone] are the atoms of the block that the
  /// edit took out, one of which an altered picture is made from.
  String write(Tok atom, List<OTok> gone, {int line = -1}) {
    final key = atom.atom!;
    if (key == breakKey) return '<br/>';
    _index();
    if (key.startsWith('img:')) {
      final split = key.indexOf('\u0001');
      final src = key.substring(4, split);
      final alt = key.substring(split + 1);
      final element =
          gone
              .map((t) => t.element)
              .whereType<XEl>()
              .where((e) => e.local == 'img' && e.attr('src') == src)
              .firstOrNull ??
          _pictures[src];
      if (element != null) return withAttribute(_source, element, 'alt', alt);
      return '<img src="${escapeAttribute(src)}" alt="${escapeAttribute(alt)}"/>';
    }
    if (key.startsWith('note:')) {
      final id = key.substring(5);
      if (id.startsWith('new:')) {
        throw ChapterWriteFailure(
          ChapterFailureReason.noteAdded,
          line,
          '',
          'a note cannot be added to a chapter',
        );
      }
      final element = _refs![id];
      if (element == null) {
        final number = notes.definitions.keys.toList().indexOf(id) + 1;
        return '<sup><a href="#${escapeAttribute(id)}">$number</a></sup>';
      }
      return _withoutIds(_source.substring(element.start, element.end));
    }
    final element = _formulas[key];
    if (element == null) {
      throw ChapterWriteFailure(
        ChapterFailureReason.notStorable,
        line,
        '',
        'a formula cannot be added to a chapter',
        lock: const ChapterLock(ChapterLockReason.formulaBlock),
      );
    }
    return _withoutIds(_source.substring(element.start, element.end));
  }

  static String _withoutIds(String markup) => markup.replaceAllMapped(
    RegExp('<[^>]*>'),
    (tag) =>
        tag[0]!.replaceAll(RegExp('\\s+id\\s*=\\s*("[^"]*"|\'[^\']*\')'), ''),
  );
}
