/// The folder downloaded books go in (#1521).
library;

import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/core/settings/library_config_values.dart'
    show cleanBooksFolder;

/// The library's download folder: the `booksFolder` of
/// `<library>/.niman/settings.json`, which travels with the sync.
///
/// It has no value until the first download names it. The default is a word
/// of the app's language (`Books`, `Libri`), and which language that is can
/// only be said by the caller, so [resolve] takes it and keeps it: from then
/// on the folder is the library's, and another device, or another language,
/// does not rename it.
final class BookDownloadFolder {
  /// The download folder of the library `config` belongs to.
  const new(this._config);

  final LibraryConfigRepo _config;

  /// The folder, library-relative; empty when none has been named.
  Future<String> current() async => (await _config.config).booksFolder;

  /// The folder, naming it [defaultName] first when none has been named.
  /// A [defaultName] that is no folder name at all is `Books`.
  Future<String> resolve(String defaultName) async {
    final named = cleanBooksFolder(defaultName);
    final chosen = named.isEmpty ? 'Books' : named;
    await _config.update(
      (config) => config.booksFolder.isEmpty
          ? config.copyWith(booksFolder: chosen)
          : config,
    );
    return await current();
  }

  /// Names the folder [folder], library-relative; an empty one forgets it, and
  /// the next download names it again.
  Future<void> set(String folder) async {
    final cleaned = cleanBooksFolder(folder);
    await _config.update((config) => config.copyWith(booksFolder: cleaned));
  }
}
