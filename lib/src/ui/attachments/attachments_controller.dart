import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/attachments/attachment_filter.dart';
import 'package:niman/src/attachments/attachment_order.dart';
import 'package:niman/src/attachments/attachment_page.dart';
import 'package:niman/src/attachments/library_attachments.dart';
import 'package:niman/src/core/logging.dart';

/// The files the attachment manager lists, under the filter, the name and the
/// order chosen (#1580).
///
/// They come a page at a time. A change of filter, name or order reads the
/// first page, and until it lands the files shown stay. When the index changes
/// they are read again, as many as are loaded in one go, so that the list does
/// not jump. An answer that comes after a newer ask is dropped.
final class AttachmentsController extends ChangeNotifier {
  /// The files of [library]. The first page is asked for at once.
  new(this.library) {
    library.addListener(_onChanged);
    unawaited(_replace(first: true));
  }

  /// How many files a page holds.
  static const int pageSize = 100;

  static const AppLogger _log = AppLogger(name: 'attachments');

  /// The library's attachments.
  final LibraryAttachments library;

  AttachmentFilter _filter = AttachmentFilter.all;
  AttachmentOrder _order = AttachmentOrder.size;
  String _text = '';

  List<Attachment> _files = const [];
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
    _restart();
  }

  /// The files read so far, in order.
  List<Attachment> get files => _files;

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
      library.queries.everyOne(filter: _filter, text: _text);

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

  void _onChanged() {
    if (_disposed) return;
    if (_replacing > 0) {
      _again = true;
      return;
    }
    unawaited(_replace(first: false));
  }

  Future<void> _replace({required bool first}) async {
    final epoch = ++_epoch;
    _replacing++;
    try {
      await library.ready();
      if (_disposed || epoch != _epoch) return;
      final (page, total) = await (
        library.queries.page(
          order: _order,
          filter: _filter,
          text: _text,
          // The first page, or all that is loaded, in one.
          limit: first || _files.length < pageSize ? pageSize : _files.length,
        ),
        library.queries.total(filter: _filter, text: _text),
      ).wait;
      if (_disposed || epoch != _epoch) return;
      if (first) _tops++;
      _landings++;
      _files = page.files;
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
        after: after,
        limit: pageSize,
      );
      if (_disposed || epoch != _epoch) return;
      // A file whose size or date changed meanwhile may come twice.
      final seen = {for (final file in _files) file.id};
      _files = [
        ..._files,
        for (final file in page.files)
          if (!seen.contains(file.id)) file,
      ];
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
    super.dispose();
  }
}
