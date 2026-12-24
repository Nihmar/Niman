import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/attachments/attachment_filter.dart';
import 'package:niman/src/attachments/attachment_page.dart';
import 'package:niman/src/attachments/library_attachments.dart';
import 'package:niman/src/attachments/unused/attachment_mention.dart';
import 'package:niman/src/attachments/unused/unused_files.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/library/indexing_status.dart';
import 'package:niman/src/library/session.dart';

/// Whether the unused files can be told.
enum UnusedTelling {
  /// The library's notes are still being read into the index.
  waiting,

  /// Something that may name a file could not be read.
  unreadable,

  /// They can.
  told,
}

/// What the attachment manager knows of the unused files (#1581): whether
/// they can be told, which ones something outside the notes uses, how many
/// are left.
final class AttachmentsUnused extends ChangeNotifier {
  /// The unused files of [library], open in [session].
  new({required this.library, required this.session}) {
    _events = session.events.listen((_) => _onReadiness());
    IndexingStatus.contentOwed.addListener(_onReadiness);
    _ready = _isUpToDate;
  }

  /// The library's attachments.
  final LibraryAttachments library;

  /// The open library.
  final LibrarySession session;

  static const AppLogger _log = AppLogger(name: 'attachments');

  late final StreamSubscription<int> _events;
  late bool _ready;
  bool _disposed = false;
  Future<void>? _refreshing;
  bool _again = false;

  UnusedTelling _telling = UnusedTelling.waiting;
  Set<int> _outside = const {};
  AttachmentTotal? _total;

  /// Whether the unused files can be told now.
  UnusedTelling get telling => _telling;

  /// The files used by something that is no note: the tasks, the events, the
  /// Home, a note in the trash.
  Set<int> get outside => _outside;

  /// How many files are unused and what they take, whatever their name; null
  /// while they cannot be told.
  AttachmentTotal? get total => _total;

  /// What tells them; null for a library without it.
  UnusedFiles? get files => library.unused;

  bool get _isUpToDate =>
      session.indexProgress == null && !IndexingStatus.contentOwed.value;

  void _onReadiness() {
    if (_disposed || _isUpToDate == _ready) return;
    _ready = !_ready;
    unawaited(refresh());
  }

  /// Asks again. One asked for while another is under way begins when that
  /// ends, and is the one answered.
  Future<void> refresh() {
    if (_refreshing case final running?) {
      _again = true;
      return running;
    }
    return _refreshing = _run().whenComplete(() => _refreshing = null);
  }

  Future<void> _run() async {
    do {
      _again = false;
      await _ask();
    } while (_again && !_disposed);
  }

  Future<void> _ask() async {
    final files = this.files;
    if (files == null || !_isUpToDate) {
      return _tell(UnusedTelling.waiting, _outside, null);
    }
    try {
      await library.ready();
      final outside = await files.outside();
      if (_disposed) return;
      if (!outside.complete) {
        return _tell(UnusedTelling.unreadable, outside.ids, null);
      }
      final total = await library.queries.total(
        filter: AttachmentFilter.unused,
        except: outside.ids,
      );
      _tell(UnusedTelling.told, outside.ids, total);
    } on Object catch (error) {
      if (_disposed) return;
      _log.warning('the unused files could not be told: $error');
      _tell(UnusedTelling.unreadable, _outside, null);
    }
  }

  void _tell(UnusedTelling telling, Set<int> outside, AttachmentTotal? total) {
    if (_disposed) return;
    if (telling == _telling &&
        total == _total &&
        setEquals(outside, _outside)) {
      return;
    }
    _telling = telling;
    _outside = outside;
    _total = total;
    notifyListeners();
  }

  /// Which of [among] a text has the name of, by path.
  Future<Map<String, AttachmentMention>> mentions(
    List<Attachment> among,
  ) async => (await files?.mentions(among))?.byPath ?? const {};

  @override
  void dispose() {
    _disposed = true;
    unawaited(_events.cancel());
    IndexingStatus.contentOwed.removeListener(_onReadiness);
    super.dispose();
  }
}
