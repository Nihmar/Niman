import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/sync/server/server_words.dart';

/// Opens a page of the sync server's over the one [context] is in.
Future<T?> openServerPage<T>(BuildContext context, Widget page) =>
    Navigator.push(context, MaterialPageRoute<T>(builder: (context) => page));

/// A page that asks the server what it shows: a spinner until it answers,
/// what went wrong with a way to ask again, and then [builder]'s rows.
final class ServerPage<T extends Object> extends StatefulWidget {
  /// The page titled [title], over what [load] answers.
  const new({
    required this.title,
    required this.load,
    required this.builder,
    super.key,
  });

  /// Shown at the top.
  final String title;

  /// Asks the server.
  final Future<T> Function() load;

  /// The rows for the answer; `act` runs a change and asks again after it.
  final List<Widget> Function(
    BuildContext context,
    T found,
    ServerAct act, {
    required bool busy,
  })
  builder;

  @override
  State<ServerPage<T>> createState() => _ServerPageState<T>();
}

/// Runs a change on the server and shows what came of it.
typedef ServerAct = Future<void> Function(Future<void> Function() change);

final class _ServerPageState<T extends Object> extends State<ServerPage<T>> {
  T? _found;
  Object? _error;
  bool _busy = true;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final found = await widget.load();
      if (mounted) {
        setState(() {
          _found = found;
          _error = null;
        });
      }
    } on Object catch (e) {
      if (mounted) setState(() => _error = e);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _act(Future<void> Function() change) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await change();
    } on Object catch (e) {
      if (mounted) showServerError(context, e);
    }
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final found = _found;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        // Its place is kept: nothing moves when it goes.
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: SizedBox(
            height: 4,
            child: _busy ? const LinearProgressIndicator() : null,
          ),
        ),
      ),
      body: found != null
          ? ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: widget.builder(context, found, _act, busy: _busy),
            )
          : _error == null
          ? null
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(serverErrorText(_error!), textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      key: const Key('server-retry'),
                      onPressed: _busy
                          ? null
                          : () {
                              setState(() => _busy = true);
                              unawaited(_load());
                            },
                      child: Text(AppStrings.syncRetryAction),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// Says what went wrong, at the bottom of the screen.
void showServerError(BuildContext context, Object error) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(serverErrorText(error))));
