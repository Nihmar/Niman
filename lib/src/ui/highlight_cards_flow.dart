/// Making flashcards of a book's highlights (#1485), from one highlight's
/// menu or for every highlight of a book at once.
///
/// The cards go into a deck. By default that is one deck note per book, made
/// next to the book's annotations companion and named for the book, under a
/// category the dialog offers; the dialog also takes any existing deck. A
/// highlight whose card the deck already holds is not made again
/// (`newHighlightCards`). The deck is written as every note write is: the
/// open notes are saved first, so an editor holding the deck does not write
/// its copy back over the cards.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/flashcards/highlight_cards.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/note_picker.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:path/path.dart' as p;

/// What a pane's highlight menu asks to make cards of highlights.
abstract interface class HighlightCardMaker {
  /// Whether cards can be made here: the library has flashcards on.
  bool get canMakeCards;

  /// Makes cards of [marks], the highlights of the file at library-relative
  /// [path].
  Future<void> makeCards(
    BuildContext context,
    String path,
    List<AnnotationMark> marks,
  );
}

/// The flow behind [HighlightCardMaker].
final class HighlightCardsFlow {
  /// Makes cards in [controller]'s library; [unsaved] is saved first,
  /// [linkType] says how links are written, and [onWritten] hears of a write.
  const new({
    required this.controller,
    required this.unsaved,
    required this.linkType,
    required this.onWritten,
  });

  /// The open library.
  final LibrarySession controller;

  /// The open notes.
  final UnsavedTracker unsaved;

  /// How the library writes links.
  final LinkType Function() linkType;

  /// A deck was written.
  final VoidCallback onWritten;

  static const AppLogger _log = AppLogger(name: 'flashcards');

  /// Whether the library has flashcards on.
  bool get enabled => controller.librarySettings.features.value.isOn(
    LibraryFeature.kindFlashcards,
  );

  /// Makes cards of [marks] — the marks of the file at [path] — asking which
  /// deck they go in.
  Future<void> make(
    BuildContext context,
    String path,
    List<AnnotationMark> marks,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final usable = cardMarks(marks);
    final ops = controller.ops;
    if (ops == null) return;
    if (usable.isEmpty) {
      messenger.showSnackBar(
        SnackBar(content: Text(AppStrings.highlightCardsNone)),
      );
      return;
    }
    final title = p.posix.basenameWithoutExtension(path);
    final asked = await showDialog<({bool existing, String category})>(
      context: context,
      builder: (context) => _AskDeck(title: title),
    );
    if (asked == null || !context.mounted) return;
    final String? picked;
    if (asked.existing) {
      picked = await showNotePicker(
        context,
        controller: controller,
        title: AppStrings.highlightCardsExisting,
      );
      if (picked == null || !context.mounted) return;
    } else {
      picked = null;
    }
    try {
      await unsaved.saveAll();
      final deck =
          picked ??
          await _deckFor(
            usable.first.note,
            title,
            asked.category.trim().isEmpty
                ? defaultHighlightDeckCategory
                : asked.category,
          );
      final text = await ops.readNote(deck);
      if (picked != null && !_isDeck(text)) {
        messenger.showSnackBar(
          SnackBar(content: Text(AppStrings.highlightCardsNotDeck)),
        );
        return;
      }
      final made = newHighlightCards(
        usable,
        deckText: text,
        path: path,
        fallbackLabel: title,
        linkType: linkType(),
      );
      if (made.cards.isNotEmpty) {
        await ops.appendToNote(deck, '${made.cards.join('\n\n')}\n');
      }
      onWritten();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.highlightCardsDone(
              made.cards.length,
              made.already,
              p.posix.basenameWithoutExtension(deck),
            ),
          ),
        ),
      );
    } on Object catch (error) {
      _log.warning('cards of the highlights of $path: $error');
      messenger.showSnackBar(
        SnackBar(content: Text(AppStrings.highlightFailed)),
      );
    }
  }

  /// The deck made for a book: the note named for it beside its companion
  /// [note], the one already there when it is a deck, else a new one.
  Future<String> _deckFor(String note, String title, String category) async {
    final ops = controller.ops!;
    final folder = p.posix.dirname(note);
    final parent = folder == '.' ? '' : folder;
    final name = title.replaceAll(RegExp(r'[\\/:*?"<>|]'), ' ').trim();
    final candidate = parent.isEmpty ? '$name.md' : '$parent/$name.md';
    if (await ops.find(candidate) != null &&
        _isDeck(await ops.readNote(candidate))) {
      return candidate;
    }
    final made = await ops.createNote(
      parentPath: parent,
      name: name,
      content: highlightDeckHead(category),
    );
    return made.path;
  }

  /// Whether [text] is a flashcard deck: its frontmatter says so.
  static bool _isDeck(String text) =>
      parseFrontmatter(text)?.fields['type']?.firstOrNull == 'flashcard';
}

/// Asks where the cards go: a new deck under a category, or an existing one.
final class _AskDeck extends StatefulWidget {
  const new({required this.title});

  final String title;

  @override
  State<_AskDeck> createState() => _AskDeckState();
}

final class _AskDeckState extends State<_AskDeck> {
  final TextEditingController _category = TextEditingController(
    text: defaultHighlightDeckCategory,
  );

  @override
  void dispose() {
    _category.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    key: const Key('highlight-cards-dialog'),
    title: Text(AppStrings.highlightCardsTitle),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.title, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 12),
        TextField(
          key: const Key('highlight-cards-category'),
          controller: _category,
          decoration: InputDecoration(
            labelText: AppStrings.highlightCardsCategory,
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(AppStrings.actionCancel),
      ),
      TextButton(
        key: const Key('highlight-cards-existing'),
        onPressed: () =>
            Navigator.pop(context, (existing: true, category: _category.text)),
        child: Text(AppStrings.highlightCardsExisting),
      ),
      FilledButton(
        key: const Key('highlight-cards-make'),
        onPressed: () =>
            Navigator.pop(context, (existing: false, category: _category.text)),
        child: Text(AppStrings.actionCreate),
      ),
    ],
  );
}
