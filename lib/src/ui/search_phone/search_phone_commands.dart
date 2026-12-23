import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/palette/palette_action_line.dart';
import 'package:niman/src/ui/palette/palette_choice.dart';
import 'package:niman/src/ui/palette/palette_command_line.dart';
import 'package:niman/src/ui/palette/palette_heading.dart';
import 'package:niman/src/ui/palette/palette_ranking.dart';
import 'package:niman/src/ui/palette/palette_row.dart';
import 'package:niman/src/ui/palette/palette_setting_line.dart';
import 'package:niman/src/ui/search_phone/search_phone_host.dart';
import 'package:niman/src/ui/search_phone/search_phone_nothing.dart';
import 'package:niman/src/ui/strings.dart';

/// The list under the Commands chip: the commands, the Home's actions and the
/// settings rows the words typed find, ranked as the palette ranks them, each
/// run through the palette when it is pressed.
///
/// It exists only while its chip is the one chosen, so nothing is ranked for
/// it otherwise; it asks for the commands that can run when it appears.
final class SearchPhoneCommandList extends StatefulWidget {
  /// The commands for the words in [query], run through [host].
  const new({required this.host, required this.query, super.key});

  /// What ranks the commands and what runs a choice.
  final SearchPhoneHost host;

  /// The query box's text.
  final TextEditingController query;

  @override
  State<SearchPhoneCommandList> createState() => _SearchPhoneCommandListState();
}

final class _SearchPhoneCommandListState extends State<SearchPhoneCommandList> {
  late final PaletteRanking _ranking = widget.host.ranking(context);

  @override
  void initState() {
    super.initState();
    unawaited(_loadActions());
  }

  Future<void> _loadActions() async {
    await _ranking.loadActions();
    if (mounted) setState(() {});
  }

  /// A row, thumb-high, that runs [choice].
  Widget _row(String key, PaletteChoice choice, Widget line) => PaletteRow(
    key: Key('search-phone-$key'),
    selected: false,
    onHover: () {},
    onTap: () => widget.host.run(context, choice),
    child: line,
  );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.query,
      builder: (context, _) {
        final text = widget.query.text;
        final commands = _ranking.rankCommands(text);
        final actions = _ranking.rankActions(text);
        final settings = _ranking.rankSettings(text);
        if (commands.isEmpty && actions.isEmpty && settings.isEmpty) {
          return const SearchPhoneNothing();
        }
        return ListView(
          key: const Key('search-phone-commands'),
          padding: const EdgeInsets.symmetric(vertical: 6),
          children: [
            for (final command in commands)
              _row(
                'command-${command.command.name}',
                PaletteCommandChoice(command.command),
                PaletteCommandLine(command: command, keys: false),
              ),
            for (final action in actions)
              _row(
                'action-${action.id}',
                PaletteActionChoice(action),
                PaletteActionLine(
                  action: action,
                  name: PaletteRanking.actionName(action),
                ),
              ),
            if (settings.isNotEmpty) PaletteHeading(AppStrings.tabSettings),
            for (final setting in settings)
              _row(
                'setting-${setting.target}',
                PaletteSettingChoice(setting),
                PaletteSettingLine(setting: setting),
              ),
          ],
        );
      },
    );
  }
}
