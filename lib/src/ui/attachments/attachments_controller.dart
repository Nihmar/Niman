import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/attachments/attachment_filter.dart';
import 'package:niman/src/attachments/attachment_order.dart';
import 'package:niman/src/attachments/attachment_page.dart';
import 'package:niman/src/attachments/library_attachments.dart';
import 'package:niman/src/attachments/unused/attachment_mention.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/attachments/attachments_duplicates.dart';
import 'package:niman/src/ui/attachments/attachments_unused.dart';

/// The files listed, where those to check first begin, and why each of these
/// is one.
typedef _Listed = (List<Attachment>, int, Map<String, AttachmentMention>);

/// The files the attachment manager lists, under the filter, the name and the
/// order chosen (#1580).
///
/// They come a page at a time. A change of filter, name or order reads the
/// first page, and until it lands the files shown stay. When the index changes
/// they are read again, as many as are loaded in one go, so that the list does
/// not jump. An answer that comes after a newer ask is dropped.
final class AttachmentsController extends ChangeNotifier {
  /// The files of [library], open in [session]. The first page is asked for
  /// at once.
  new(this.library, LibrarySession session)
    : unused = AttachmentsUnused(library: library, session: session),
      duplicates = AttachmentsDuplicates(library) {
    library.addListener(_onChanged);
    duplicates.addListener(notifyListeners);
    unused.addListener(_onUnused);
    unawaited(_replace(first: true));
  }

  /// How many files a page holds.
  static const int pageSize = 100;

  static const AppLogger _log = AppLogger(name: 'attachments');

  /// The library's attachments.
  final LibraryAttachments library;

  /// Which files are unused, and whether that can be told.
  final AttachmentsUnused unused;

  /// The groups of identical files, listed in the place of [files] under
  /// their filter.
  final AttachmentsDuplicates duplicates;

  AttachmentFilter _filter = AttachmentFilter.all;
  AttachmentOrder _order = AttachmentOrder.size;
  String _text = '';

  List<Attachment> _files = const [];
  int _checkFrom = 0;
  Map<String, AttachmentMention> _mentions = const {};
  Set<int> _except = const {};
  AttachmentTotal? _total;
  AttachmentCursor? _next;
  bool _loading = true;
  bool _failed = false;
  bool _pagingFailed = false;
  bool _paging = false;
  bool _disposed = false;

  // Every read that replaces the files takes a new epoch; one that lands under
  // an older one is dropped, and so is a page asked for under it.
  int _epoch = 0;
  int _replacing = 0;
  bool _again = false;
  int _tops = 0;
  int _landings = 0;

  /// What is listed.
  AttachmentFilter get filter => _filter;

  set filter(AttachmentFilter value) {
    if (value == _filter) return;
    _filter = value;
    // The total of another filter is not this one's.
    _total = null;
    _restart();
  }

  /// The order of the files.
  AttachmentOrder get order => _order;

  set order(AttachmentOrder value) {
    if (value == _order) return;
    _order = value;
    _restart();
  }

  /// What a file's name must have in it; empty for any.
  String get text => _text;

  set text(String value) {
    if (value == _text) return;
    _text = value;
    duplicates.text = value;
    _restart();
  }

  /// The files read so far, in order; among the unused ones, those to check
  /// first after the others.
  List<Attachment> get files => _files;

  /// Where in [files] the ones to check first begin.
  int get checkFrom => _checkFrom;

  /// Where a text has the name of the file at [path], listed among the unused
  /// ones: why it is to be checked first.
  AttachmentMention? mentionOf(String path) =>
      _filter == AttachmentFilter.unused ? _mentions[path] : null;

  /// Whether the unused files are asked for and cannot be told.
  bool get isUntold =>
      _filter == AttachmentFilter.unused &&
      unused.telling != UnusedTelling.told;

  /// How many files are listed, those not read yet too, and what they take;
  /// null until it was counted.
  AttachmentTotal? get total => _total;

  /// Whether there are files beyond those read.
  bool get hasMore => _next != null;

  /// Whether the read a new filter, name or order asked for has not landed.
  bool get isLoading => _loading;

  /// Whether the last read failed; the files shown are those before it.
  bool get hasFailed => _failed;

  /// How many times a first page has landed: the list is then at its top.
  int get firstPages => _tops;

  /// How many times the files were read again, whatever for: one shown before
  /// may be gone since. A further page is not one.
  int get landings => _landings;

  /// Every file listed, those not read yet too, with its size.
  Future<List<({String path, int size})>> everyOne() =>
      library.queries.everyOne(filter: _filter, text: _text, except: _except);

  void _restart() {
    _loading = true;
    notifyListeners();
    unawaited(_replace(first: true));
  }

  /// Reads again after a failure: the page that failed, or the files shown.
  void retry() {
    if (_disposed) return;
    final paging = _pagingFailed;
    _failed = false;
    _pagingFailed = false;
    _loading = _files.isEmpty;
    notifyListeners();
    unawaited(paging ? loadMore() : _replace(first: _files.isEmpty));
  }

  /// Reads the files shown again.
  void readAgain() => _onChanged();

  void _onChanged() {
    if (_disposed) return;
    if (_replacing > 0) {
      _again = true;
      return;
    }
    unawaited(_replace(first: false));
  }

  /// What is told of the unused files changed: how a file is used shows in
  /// every list, and one of them is theirs.
  void _onUnused() {
    if (_disposed) return;
    if (_filter == AttachmentFilter.unused && _replacing == 0) {
      unawaited(_replace(first: false));
    }
    notifyListeners();
  }

  /// The files of [page] in the order they are listed, after those of [before]
  /// and with their mentions beside those of [named].
  Future<_Listed> _listed(
    List<Attachment> page, {
    List<Attachment> before = const [],
    Map<String, AttachmentMention> named = const {},
  }) async {
    final mentions = _filter == AttachmentFilter.unused
        ? {...named, ...await unused.mentions(page)}
        : const <String, AttachmentMention>{};
    final files = [...before, ...page];
    if (mentions.isEmpty) return (files, files.length, mentions);
    final free = [
      for (final file in files)
        if (!mentions.containsKey(file.path)) file,
    ];
    return (
      [
        ...free,
        for (final file in files)
          if (mentions.containsKey(file.path)) file,
      ],
      free.length,
      mentions,
    );
  }

  void _show(_Listed listed) {
    final (files, checkFrom, mentions) = listed;
    _files = files;
    _checkFrom = checkFrom;
    _mentions = mentions;
  }

  Future<void> _replace({required bool first}) async {
    final epoch = ++_epoch;
    _replacing++;
    try {
      await library.ready();
      if (_disposed || epoch != _epoch) return;
      final asked = unused.refresh();
      if (_filter == AttachmentFilter.duplicates) {
        return _showNone(first: first);
      }
      if (_filter == AttachmentFilter.unused) {
        await asked;
        if (_disposed || epoch != _epoch) return;
        if (isUntold) return _showNone(first: first);
        _except = unused.outside;
      } else {
        _except = const {};
      }
      final (page, total) = await (
        library.queries.page(
          order: _order,
          filter: _filter,
          text: _text,
          except: _except,
          // The first page, or all that is loaded, in one.
          limit: first || _files.length < pageSize ? pageSize : _files.length,
        ),
        library.queries.total(filter: _filter, text: _text, except: _except),
      ).wait;
      if (_disposed || epoch != _epoch) return;
      final listed = await _listed(page.files);
      if (_disposed || epoch != _epoch) return;
      if (first) _tops++;
      _landings++;
      _show(listed);
      _next = page.next;
      _total = total;
      _loading = false;
      _failed = false;
      _pagingFailed = false;
      notifyListeners();
    } on Object catch (error) {
      if (_disposed || epoch != _epoch) return;
      _log.warning('the attachments could not be read: $error');
      _loading = false;
      _failed = true;
      notifyListeners();
    } finally {
      _replacing--;
      if (!_disposed && _replacing == 0 && _again) {
        _again = false;
        unawaited(_replace(first: false));
      }
    }
  }

  void _showNone({required bool first}) {
    if (first) _tops++;
    _landings++;
    _show((const [], 0, const {}));
    _next = null;
    _total = null;
    _loading = false;
    _failed = false;
    _pagingFailed = false;
    notifyListeners();
  }

  /// Reads the page after the last one; nothing while a read is running or
  /// there is no more.
  Future<void> loadMore() async {
    if (_disposed || _paging || _failed || _replacing > 0) return;
    final after = _next;
    if (after == null) return;
    final epoch = _epoch;
    _paging = true;
    try {
      final page = await library.queries.page(
        order: _order,
        filter: _filter,
        text: _text,
        except: _except,
        after: after,
        limit: pageSize,
      );
      if (_disposed || epoch != _epoch) return;
      // A file whose size or date changed meanwhile may come twice.
      final seen = {for (final file in _files) file.id};
      final listed = await _listed(
        [
          for (final file in page.files)
            if (!seen.contains(file.id)) file,
        ],
        before: _files,
        named: _mentions,
      );
      if (_disposed || epoch != _epoch) return;
      _show(listed);
      _next = page.next;
      notifyListeners();
    } on Object catch (error) {
      if (_disposed || epoch != _epoch) return;
      _log.warning('more attachments could not be read: $error');
      _failed = true;
      _pagingFailed = true;
      notifyListeners();
    } finally {
      _paging = false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    library.removeListener(_onChanged);
    unused
      ..removeListener(_onUnused)
      ..dispose();
    duplicates
      ..removeListener(notifyListeners)
      ..dispose();
    super.dispose();
  }
}
