/// The words and arrows a sequence diagram is written with (#1415).
library;

/// What a message's arrow looks like, with the spelling Mermaid gives it.
enum MessageKind {
  /// A request: a solid line, a filled head, `->>`.
  request('->>'),

  /// A reply: a dashed line, a filled head, `-->>`.
  reply('-->>'),

  /// A solid line with no head, `->`.
  line('->'),

  /// A dashed line with no head, `-->`.
  dashedLine('-->'),

  /// A solid line ending in a cross, `-x`.
  cross('-x'),

  /// A dashed line ending in a cross, `--x`.
  dashedCross('--x'),

  /// A solid line with an open head, an asynchronous call, `-)`.
  async('-)'),

  /// A dashed line with an open head, `--)`.
  dashedAsync('--)');

  new(this.arrow);

  /// What is written between the two ids.
  final String arrow;
}

/// Where a note sits.
enum NotePlacement {
  /// To the left of one participant.
  leftOf('left of'),

  /// To the right of one participant.
  rightOf('right of'),

  /// Over one participant, or across two.
  over('over');

  new(this.keyword);

  /// The words Mermaid writes it with.
  final String keyword;
}

/// What a block says of what it holds.
enum BlockKind {
  /// One of several courses, `alt … else`.
  alt('alt', 'else'),

  /// What happens only at times, `opt`.
  opt('opt'),

  /// What happens again, `loop`.
  loop('loop'),

  /// What happens at once, `par … and`.
  par('par', 'and'),

  /// What must happen, and what if it does not, `critical … option`.
  critical('critical', 'option'),

  /// What ends the rest, `break`.
  breakOut('break'),

  /// A colour behind what it holds, `rect`.
  rect('rect');

  new(this.keyword, [this.divider]);

  /// The word that opens it.
  final String keyword;

  /// The word that starts another of its sections, or null when it has one
  /// only.
  final String? divider;
}
