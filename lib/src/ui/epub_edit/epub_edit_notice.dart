/// The one line the chapter editor says why an edit was refused (#1535),
/// once, and does not repeat while the writer goes on trying the same place.
library;

import 'dart:async';

import 'package:flutter/material.dart';

/// What the editor tells the writer, and when to say it.
final class EpubEditNotice extends ChangeNotifier {
  /// A notice that goes away [lasts] after it came.
  new({this.lasts = const Duration(seconds: 5)});

  /// How long a notice stays.
  final Duration lasts;

  String? _text;
  bool _locked = false;
  String? _last;
  Timer? _timer;

  /// The words on show, or null.
  String? get text => _text;

  /// Whether they say what cannot be edited.
  bool get locked => _locked;

  /// A refusal for [reason], a code, said in [words]: unless it is the one
  /// just said and nothing was written since ([wrote]).
  void refused(String reason, String words) {
    if (_last == reason) return;
    _last = reason;
    _say(words, locked: true);
  }

  /// An edit was made: the next refusal is worth saying again.
  void wrote() => _last = null;

  /// Says [text], whatever came before.
  void say(String text) {
    _last = null;
    _say(text, locked: false);
  }

  void _say(String text, {required bool locked}) {
    _text = text;
    _locked = locked;
    _timer?.cancel();
    _timer = Timer(lasts, hide);
    notifyListeners();
  }

  /// Takes the words away.
  void hide() {
    _timer?.cancel();
    _timer = null;
    if (_text == null) return;
    _text = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// The notice, as a line under the editor's bar.
final class EpubEditNoticeLine extends StatelessWidget {
  /// Shows what [notice] says.
  const new({required this.notice, super.key});

  /// The notice.
  final EpubEditNotice notice;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: notice,
    builder: (context, _) {
      final text = notice.text;
      if (text == null) return const SizedBox.shrink();
      final scheme = Theme.of(context).colorScheme;
      return Semantics(
        liveRegion: true,
        child: Material(
          key: const Key('epub-edit-notice'),
          color: scheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Icon(
                  notice.locked ? Icons.lock_outline : Icons.info_outline,
                  size: 18,
                  color: scheme.onSecondaryContainer,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: scheme.onSecondaryContainer),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
