import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_service.dart';
import 'package:niman/src/opds/library_books.dart';

/// The library's catalogs as the Shelf and the settings show them (#1520,
/// #1523): the list the settings keep, and whether the *Catalogs* switch
/// has them on.
///
/// It follows the library's settings, whoever changes them — this device,
/// or a sync that brings another's — and it follows the library: when the
/// session opens another one, the list is that one's.
final class ShelfCatalogs extends ChangeNotifier {
  /// The catalogs of [session]'s library.
  new(this.session) {
    session.librarySettings.features.addListener(notifyListeners);
    _events = session.events.listen((_) => _follow());
    _bind();
  }

  /// The open library.
  final LibrarySession session;

  late final StreamSubscription<int> _events;
  CatalogService? _service;
  List<Catalog> _catalogs = const [];
  bool _loaded = false;
  bool _disposed = false;

  /// The service that keeps them; null while no library is open.
  CatalogService? get service => _service;

  /// The library's downloads, origins and thumbnails; null while no library
  /// is open. They are the library's, not this list's.
  LibraryBooks? get books => session.librarySettings.books;

  /// The catalogs, in the order they were added.
  List<Catalog> get catalogs => _catalogs;

  /// Whether the list has been read.
  bool get loaded => _loaded;

  /// Whether the library has the catalogs on (`LibraryFeature.catalogs`).
  bool get enabled =>
      session.librarySettings.features.value.isOn(LibraryFeature.catalogs);

  /// The catalog [id], or null.
  Catalog? byId(String? id) {
    for (final catalog in _catalogs) {
      if (catalog.id == id) return catalog;
    }
    return null;
  }

  /// Takes up the library's service when the session has changed it.
  void _follow() {
    if (_disposed || session.librarySettings.catalogs == _service) return;
    _bind();
  }

  void _bind() {
    _service?.changes.removeListener(_read);
    final service = _service = session.librarySettings.catalogs;
    _catalogs = const [];
    _loaded = false;
    service?.changes.addListener(_read);
    notifyListeners();
    unawaited(reload());
  }

  void _read() {
    final service = _service;
    if (_disposed || service == null) return;
    _catalogs = service.changes.value.items;
    _loaded = true;
    notifyListeners();
  }

  /// Reads the list from the settings; it is also read whenever they say
  /// it changed.
  Future<void> reload() async {
    final service = _service;
    final read = await service?.list() ?? const <Catalog>[];
    if (_disposed || service != _service) return;
    _catalogs = read;
    _loaded = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_events.cancel());
    _service?.changes.removeListener(_read);
    session.librarySettings.features.removeListener(notifyListeners);
    super.dispose();
  }
}
