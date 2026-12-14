/// The pages of a comic a catalog serves one by one (#1526).
library;

import 'package:meta/meta.dart';
import 'package:niman/src/comic/picture_size.dart';
import 'package:niman/src/opds/opds_page_stream.dart';

/// One page a manifest lists: where it is, and its size when the manifest
/// says it.
typedef ManifestPage = ({Uri url, PictureSize? size});

/// Where each page of an entry is: the address its template makes, or the
/// one a manifest lists.
@immutable
final class OnlinePages {
  /// The pages the PSE [template] makes.
  new template(OpdsPageTemplate template)
    : _template = template,
      _listed = null,
      count = template.count,
      lastRead = template.lastRead;

  /// The pages a manifest lists, in reading order.
  new listed(List<ManifestPage> pages)
    : _template = null,
      _listed = List.unmodifiable(pages),
      count = pages.length,
      lastRead = null;

  final OpdsPageTemplate? _template;
  final List<ManifestPage>? _listed;

  /// How many pages there are.
  final int count;

  /// The page the server says was read last, counted from 1, or null.
  final int? lastRead;

  /// Whether a page asked at another width is another file: only a template
  /// with a `{maxWidth}` is.
  bool get takesWidth => _template?.takesWidth ?? false;

  /// Where page [index] (from 0) is, at most [maxWidth] pixels wide where
  /// that can be asked.
  Uri urlOf(int index, {int maxWidth = 0}) {
    final template = _template;
    if (template != null) return template.urlOf(index, maxWidth: maxWidth);
    return _listed![index].url;
  }

  /// The size the manifest says page [index] has, or null.
  PictureSize? sizeOf(int index) => _listed?[index].size;

  /// The page to open at, counted from 1: the server's last read, held to
  /// the pages there are; null when it names none.
  int? get resumePage {
    final read = lastRead;
    if (read == null || read < 1) return null;
    return read > count ? count : read;
  }
}
