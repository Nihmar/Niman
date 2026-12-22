import 'package:niman/src/library/folder_troubles.dart';
import 'package:niman/src/ui/strings.dart';

/// What a folder's row warns of; null, for a folder with no [trouble],
/// warns of nothing.
String? folderTroubleText(FolderTrouble? trouble) => switch (trouble) {
  FolderTrouble.isFile => AppStrings.settingsFolderIsFile,
  FolderTrouble.unreadable => AppStrings.settingsFolderUnreadable,
  null => null,
};
