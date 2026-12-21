/// How the palette ranks its commands, settings rows and Home actions, for the
/// palette itself and for the phone's Search page, which lists the same.
library;

import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/home/home_action.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/home/home_icons.dart';
import 'package:niman/src/ui/palette/palette_command.dart';
import 'package:niman/src/ui/palette/palette_match.dart';
import 'package:niman/src/ui/palette/palette_off_command.dart';
import 'package:niman/src/ui/palette/palette_setting.dart';
import 'package:niman/src/ui/palette/pinned_commands.dart';
import 'package:niman/src/ui/strings.dart';

/// What the words typed find among the commands that can run, the settings
/// rows and the Home's actions.
///
/// It holds no filter and no state of a list: a caller that has a chip off
/// does not ask. The settings are gathered the first time they are asked for,
/// and the actions when [loadActions] has read them.
final class PaletteRanking {
  /// A ranking over [commands]; [settings] is read once, at the first text.
  new({
    required this.commands,
    required this.settings,
    this.offCommands = const [],
    this.recentCommands = const [],
    this.homeActions,
  });

  /// The commands on offer.
  final List<PaletteCommand> commands;

  /// The settings rows, read once.
  final List<PaletteSetting> Function() settings;

  /// The commands that would be on offer but for their feature being off.
  final List<PaletteOffCommand> offCommands;

  /// Commands used lately, most recent first.
  final List<AppCommand> recentCommands;

  /// Reads the Home's actions; null for none.
  final Future<List<HomeAction>> Function()? homeActions;

  List<PaletteSetting>? _allSettings;
  List<HomeAction> _allActions = const [];

  /// An action's name: `Home: Meeting…`, like a command.
  static String actionName(HomeAction action) =>
      '${AppStrings.tabHome}: ${homeActionLabel(action)}'
      '${action.asks ? '…' : ''}';

  /// Reads the Home's actions, once the list is up so it never waits on the
  /// file.
  Future<void> loadActions() async {
    final load = homeActions;
    if (load != null) _allActions = await load();
  }

  /// The commands [query] finds; with nothing typed, the pinned ones then
  /// those used lately (#208).
  List<PaletteCommand> rankCommands(String query) {
    final ranked = paletteRank(
      commands,
      query,
      name: (c) => '${c.name} ${c.keywords}',
      id: (c) => c.command,
      recent: recentCommands,
    );
    if (query.trim().isEmpty) {
      // A pinned command that cannot run here is not among [commands], so it
      // is not listed: the palette offers only what can run.
      final pinned = [
        for (final command in PinnedCommands.current.value)
          ?ranked.where((c) => c.command == command).firstOrNull,
      ];
      return [
        ...pinned,
        ...ranked.where((c) => !pinned.contains(c)),
      ].take(8 + pinned.length).toList();
    }
    return ranked.take(12).toList();
  }

  /// The settings rows [query] finds; nothing with nothing typed.
  List<PaletteSetting> rankSettings(String query) {
    if (query.trim().isEmpty) return const [];
    return paletteRank(
      _allSettings ??= settings(),
      query,
      name: (s) => '${s.area} ${s.title} ${s.keywords}',
      id: (s) => s.title,
    ).take(5).toList();
  }

  /// The Home's actions [query] finds; nothing with nothing typed.
  List<HomeAction> rankActions(String query) {
    if (query.trim().isEmpty) return const [];
    return paletteRank(
      _allActions,
      query,
      name: actionName,
      id: (a) => a.id,
    ).take(6).toList();
  }

  /// The feature [query] found commands of when none is on offer: the quiet
  /// line's, so a list with no command says why (#1109).
  LibraryFeature? offFeatureFor(String query, {required bool found}) {
    if (query.trim().isEmpty || found) return null;
    return paletteRank(
      offCommands,
      query,
      name: (o) => o.command.name,
      id: (o) => o.command.command,
    ).firstOrNull?.feature;
  }
}
