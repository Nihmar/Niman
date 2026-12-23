import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/books_switch.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/search/books/book_store.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_area_features.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/strings.dart';

/// Whether the library's PDFs and EPUBs are searched, and how far their
/// reading has got (#1510): the first rows of Index and search, there while
/// the search is on.
///
/// The switch is the library's own setting, so it travels with the library;
/// the reading and the file are each device's, which is why the progress
/// under the switch is this device's.
final class SettingsBookSearchRows extends StatelessWidget {
  /// Creates the rows for [controller]'s library session.
  const new({required this.controller, super.key});

  /// The session holding the settings.
  final LibrarySession controller;

  @override
  Widget build(BuildContext context) {
    if (!SettingsRowFeatures.shows(context, SettingsKeys.searchBooks)) {
      return const SizedBox.shrink();
    }
    final settings = controller.librarySettings;
    // The value follows the file: a switch a sync brings redraws it.
    return ValueListenableBuilder<BooksSwitch>(
      valueListenable: settings.searchBooks,
      builder: (context, state, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HighlightRow(
            key: SettingsKeys.searchBooks,
            child: SettingsSwitchRow(
              title: AppStrings.searchBooksTitle,
              description: AppStrings.searchBooksSubtitle,
              value: state == BooksSwitch.on,
              onChanged: (value) => settings.setSearchBooks(enabled: value),
            ),
          ),
          if (state == BooksSwitch.on)
            ValueListenableBuilder<BookCounts?>(
              valueListenable: controller.bookReading.progress,
              builder: (context, counts, _) => Padding(
                key: SettingsKeys.searchBooksProgress,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  _line(counts),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// What the progress says: the books read of those there are, and how many
  /// could not be.
  static String _line(BookCounts? counts) {
    if (counts == null || counts.total == 0) {
      return counts == null ? '' : AppStrings.searchBooksNone;
    }
    final progress = AppStrings.searchBooksProgress(
      counts.done - counts.failed,
      counts.total,
    );
    return counts.failed == 0
        ? progress
        : '$progress · ${AppStrings.searchBooksUnreadable(counts.failed)}';
  }
}
