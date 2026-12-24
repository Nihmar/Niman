/// The text of a new whiteboard file (#1609): an empty JSON Canvas 1.0
/// document.
library;

/// An empty whiteboard, laid out as Obsidian lays its files out, so that the
/// cards it gets are written one a line, as they would be there.
const String emptyWhiteboardText = '{\n\t"nodes":[],\n\t"edges":[]\n}\n';
