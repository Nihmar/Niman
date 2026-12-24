/// The Home and the settings of a merge of identical files (#1582): what they
/// name, pointed at the file kept and put back.
library;

import 'dart:convert';

import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/home/home_file.dart';
import 'package:niman/src/home/home_layout.dart';
import 'package:niman/src/home/home_tile.dart';
import 'package:niman/src/library/device_home_carry.dart';
import 'package:niman/src/library/note_op_seams.dart';
import 'package:niman/src/sync/sync_store.dart';

/// A Home before and after the merge.
typedef _Change = ({HomeLayout before, HomeLayout after});

/// The library's Home, this device's own, and the quick note, which can be any
/// file.
final class MergedPlaces {
  /// The places of the library at [root], whose settings are [config].
  new({required this.root, required this.config, required this.hint});

  /// The library's absolute path.
  final String root;

  /// The library's settings, which hold the device's Home too.
  final LibraryConfigRepo config;

  /// Where the Home file is reported when it is written.
  final SyncHintSink hint;

  _Change? _library;
  _Change? _device;
  String? _quickNote;

  /// The Home's file, library-relative: what a report calls the places.
  static const String homePath = HomeFile.filePath;

  static const AppLogger _log = AppLogger(name: 'duplicates');

  /// Has what names one of [copies] name [kept]. What fails is logged: [names]
  /// says so of it.
  Future<void> rewrite(Iterable<String> copies, String kept) async {
    final home = HomeFile(root);
    try {
      final before = await home.read();
      var changed = false;
      for (final copy in copies) {
        changed |= await home.moved(copy, kept, isDir: false);
      }
      final after = changed ? await home.read() : null;
      if (before != null && after != null) {
        hint(HomeFile.filePath, SyncOpKind.changed);
        _library = (before: before, after: after);
      }
    } on Object catch (error) {
      _log.warning('could not rewrite the Home: $error');
    }
    try {
      final before = await config.config;
      for (final copy in copies) {
        await carryDeviceHome(config, copy, kept, isDir: false);
        await config.update((c) => c.renamed(copy, kept, isDir: false));
      }
      final after = await config.config;
      if (before.quickNotePath != after.quickNotePath) {
        _quickNote = before.quickNotePath;
      }
      if ((_homeOf(before), _homeOf(after))
          case (final HomeLayout before, final HomeLayout after)
          when before != after) {
        _device = (before: before, after: after);
      }
    } on Object catch (error) {
      _log.warning('could not rewrite the settings: $error');
    }
  }

  /// Whether a Home or a setting names the file at [path]; true when they
  /// cannot be read.
  Future<bool> names(String path) async {
    try {
      final settings = await config.config;
      return settings.quickNotePath == path ||
          _names(_homeOf(settings), path) ||
          _names(await HomeFile(root).read(), path);
    } on Object catch (error) {
      _log.warning('could not read the Home: $error');
      return true;
    }
  }

  /// Puts back what [rewrite] changed and nobody has since, for the copies
  /// that are not [missing]. Says whether all of it was.
  Future<bool> undo(Set<String> missing, String kept) async {
    var whole = true;
    HomeLayout back(HomeLayout now, _Change change) {
      var next = now;
      for (final before in change.before.tiles) {
        final after = change.after[before.id];
        if (after == null || _same(before, after)) continue;
        final tile = now[before.id];
        if (tile == null ||
            !_same(tile, after) ||
            missing.any((path) => _names(HomeLayout([before]), path))) {
          whole = false;
        } else {
          next = next.put(before);
        }
      }
      return next;
    }

    try {
      if (_library case final change?) {
        final home = HomeFile(root);
        // A Home put back to the defaults since has no file: none is made.
        if (await home.read() == null) {
          whole = false;
        } else {
          await home.update((now) => back(now, change));
          hint(HomeFile.filePath, SyncOpKind.changed);
        }
      }
      await config.update((c) {
        var next = c;
        if ((_device, _homeOf(c)) case (final change?, final now?)) {
          next = next.copyWith(deviceHome: back(now, change).toJson());
        }
        if (_quickNote case final path?) {
          if (c.quickNotePath == kept && !missing.contains(path)) {
            next = next.copyWith(quickNotePath: path);
          } else {
            whole = false;
          }
        }
        return next;
      });
    } on Object catch (error) {
      _log.warning('could not put the Home back: $error');
      return false;
    }
    return whole;
  }

  static HomeLayout? _homeOf(LibraryConfig settings) =>
      switch (settings.deviceHome) {
        final json? => HomeLayout.fromJson(json),
        null => null,
      };

  static bool _names(HomeLayout? home, String path) =>
      home != null &&
      home.tiles.any(
        (tile) => tile.actions.any(
          (action) =>
              action.path == path ||
              action.template == path ||
              action.folder == path,
        ),
      );

  static bool _same(HomeTile a, HomeTile b) =>
      jsonEncode(a.toJson()) == jsonEncode(b.toJson());
}
