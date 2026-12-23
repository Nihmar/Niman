import 'package:niman/src/library/folder_troubles.dart';

/// Looks at the folders a page names, one look at a time: asked again
/// meanwhile, as by each event of a sync, it looks once more at the end, so
/// that the last answer is the newest.
final class SettingsFolderCheck {
  /// Tells each answer to [onAnswer].
  new(this.onAnswer);

  /// Takes the troubles found, by folder.
  final void Function(Map<String, FolderTrouble> troubles) onAnswer;

  ({String root, List<String> folders})? _asked;
  bool _looking = false;

  /// Looks at [folders] of the library at [root].
  Future<void> look(String root, List<String> folders) async {
    _asked = (root: root, folders: folders);
    if (_looking) return;
    _looking = true;
    try {
      for (var asked = _asked; asked != null; asked = _asked) {
        _asked = null;
        onAnswer(await folderTroubles(asked.root, asked.folders));
      }
    } finally {
      _looking = false;
    }
  }
}
