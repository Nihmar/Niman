/// A card or a group of a whiteboard, as JSON Canvas 1.0 has it (#1608).
library;

/// One node of a whiteboard.
final class WhiteboardNode {
  /// A node as the file says it is.
  const new({
    required this.id,
    required this.type,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.color,
    this.text,
    this.file,
    this.subpath,
    this.url,
    this.label,
    this.background,
    this.backgroundStyle,
    this.extra = const <String, Object?>{},
  });

  /// Its id, unique among the whiteboard's nodes.
  final String id;

  /// `text`, `file`, `link`, `group`, or a type a later version knows.
  final String type;

  /// Where its top left corner is, in whiteboard units.
  final double x;

  /// Where its top left corner is, in whiteboard units.
  final double y;

  /// Its width, in whiteboard units.
  final double width;

  /// Its height, in whiteboard units.
  final double height;

  /// Its colour: `1` to `6` or `#RRGGBB`.
  final String? color;

  /// The Markdown of a text node.
  final String? text;

  /// The library-relative file of a file node.
  final String? file;

  /// A heading or block in a file node (`#Heading`).
  final String? subpath;

  /// The address of a link node.
  final String? url;

  /// The name of a group node.
  final String? label;

  /// The picture of a group node.
  final String? background;

  /// How a group's background is fitted: `cover`, `ratio` or `repeat`.
  final String? backgroundStyle;

  /// Fields JSON Canvas 1.0 does not name, kept as they were read.
  final Map<String, Object?> extra;

  /// Whether this is a group.
  bool get isGroup => type == 'group';

  /// Whether this is a text card.
  bool get isText => type == 'text';

  /// Whether this is a file card.
  bool get isFile => type == 'file';

  /// Whether this is a link card.
  bool get isLink => type == 'link';

  /// The node as JSON Canvas writes it, unknown fields included.
  ///
  /// In the order Obsidian writes them: what the card is, its place and
  /// size, then the rest.
  Map<String, Object?> toJson() => {
    'id': id,
    'type': type,
    if (text != null) 'text': text,
    if (file != null) 'file': file,
    if (subpath != null) 'subpath': subpath,
    if (url != null) 'url': url,
    'x': x,
    'y': y,
    'width': width,
    'height': height,
    if (color != null) 'color': color,
    if (label != null) 'label': label,
    if (background != null) 'background': background,
    if (backgroundStyle != null) 'backgroundStyle': backgroundStyle,
    ...extra,
  };
}
