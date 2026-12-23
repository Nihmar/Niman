import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:niman/src/epub/contents/contents_damaged.dart';
import 'package:niman/src/epub/contents/contents_entry.dart';
import 'package:niman/src/epub/contents/contents_item.dart';
import 'package:niman/src/epub/contents/contents_markup.dart';
import 'package:niman/src/epub/contents/contents_match.dart';
import 'package:niman/src/epub/contents/contents_package.dart';
import 'package:niman/src/epub/contents/epub_contents_list.dart';
import 'package:niman/src/epub/epub_archive.dart';

/// The documents a book's contents list is in.
final class ContentsDocuments {
  new _(this.package, this.nav, this.ncx, this._digest);

  /// The documents of the book in [archive].
  ///
  /// Throws a [ContentsDamaged] when the one the reader reads cannot be
  /// edited in place. An NCX that is not XML beside a navigation document is
  /// as none: no reader reads it either.
  factory of(EpubArchive archive) {
    final package = ContentsPackage.of(archive);
    final digests = <String>[];
    M? read<M>(String? path, M Function(String path, Uint8List bytes) parse) {
      final bytes = path == null
          ? null
          : archive.bytes(path, limit: epubMaxTextBytes);
      if (path == null || bytes == null) return null;
      digests.add('$path ${sha1.convert(bytes)}');
      return parse(path, bytes);
    }

    final nav = read(package.nav, NavMarkup.read);
    NcxMarkup? ncx;
    try {
      ncx = read(package.ncx, NcxMarkup.read);
    } on ContentsDamaged {
      if (nav == null || nav.items.isEmpty) rethrow;
    }
    return ContentsDocuments._(package, nav, ncx, digests.join('\n'));
  }

  /// The package document.
  final ContentsPackage package;

  /// The navigation document; null when the book has none.
  final NavMarkup? nav;

  /// The NCX; null when the book has none.
  final NcxMarkup? ncx;

  final String _digest;

  /// What tells the documents, by all they hold.
  String get digest => sha1.convert(utf8.encode(_digest)).toString();

  /// The list, as the reader reads it: the navigation document's, else the
  /// NCX's.
  EpubContentsList get list {
    final fromNav =
        _shows(nav) || (!_shows(ncx) && (nav?.items.isNotEmpty ?? false));
    final items = (fromNav ? nav?.items : ncx?.items) ?? const [];
    final others = fromNav ? ncx?.items : null;
    final same = others == null
        ? null
        : matchContents(items.map(_mark).toList(), others.map(_mark).toList());
    return EpubContentsList(
      entries: [
        for (final (index, item) in items.indexed)
          ContentsEntry(
            id: index,
            title: item.title,
            level: item.level,
            target: item.target,
            opens: item.opens,
            nav: fromNav ? index : null,
            ncx: fromNav ? (same?[index]) : index,
          ),
      ],
      spine: package.spine,
      navigation: nav?.path,
      differs: others != null && !_agree(items, others),
      digest: digest,
    );
  }

  /// Whether a reader lists anything of [markup].
  static bool _shows(ContentsMarkup? markup) =>
      markup?.items.any((i) => i.title.isNotEmpty && i.landing != null) ??
      false;

  static ContentsMark _mark(ContentsItem item) =>
      (title: item.title, landing: item.landing);

  static bool _agree(List<ContentsItem> these, List<ContentsItem> those) {
    if (these.length != those.length) return false;
    for (final (index, item) in these.indexed) {
      final other = those[index];
      if (item.title != other.title ||
          item.level != other.level ||
          !sameTarget(item.landing, other.landing)) {
        return false;
      }
    }
    return true;
  }
}
