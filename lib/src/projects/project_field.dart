/// A field a project type declares for one kind of note (#1589).
library;

import 'package:meta/meta.dart';

/// What the value of a [ProjectField] is.
enum ProjectFieldKind {
  /// A line of text, what a field is when it does not say.
  text('text'),

  /// A number.
  number('number'),

  /// A date of the real calendar.
  date('date'),

  /// A date of the story's calendar.
  storyDate('story-date'),

  /// `true` or `false`.
  boolean('boolean'),

  /// A picture of the library.
  picture('picture'),

  /// A file of the library, a PDF or a book, as a link to it (#1604).
  file('file'),

  /// One of a list, declared by `choice:`.
  choice('choice'),

  /// A link to a note, declared by `link:`.
  link('link'),

  /// Links to several notes, declared by `links:`.
  links('links');

  new(this.id);

  /// The name a declaration writes.
  final String id;

  /// The kinds `type:` can name: the others are declared by a setting of
  /// their own, which says what to choose from or what to link to.
  static final Map<String, ProjectFieldKind> named = {
    for (final kind in values)
      if (kind != choice && kind != link && kind != links) kind.id: kind,
  };
}

/// One field of a kind of note, as its template declares it under
/// `niman: fields:`.
@immutable
final class ProjectField {
  /// Creates a field.
  const new({
    required this.key,
    required this.label,
    this.kind = ProjectFieldKind.text,
    this.choices = const [],
    this.linksTo,
    this.show = const {},
  });

  /// The property of the note, as written.
  final String key;

  /// What the sheet calls it: `label:`, else the key.
  final String label;

  /// What its value is.
  final ProjectFieldKind kind;

  /// What a [ProjectFieldKind.choice] is picked from.
  final List<String> choices;

  /// The `type:` of the notes a link goes to, lowercased; null for any note.
  final String? linksTo;

  /// Where it shows besides the sheet, `show:`, lowercased. A name this build
  /// does not know is kept, and shows nowhere.
  final Set<String> show;
}
