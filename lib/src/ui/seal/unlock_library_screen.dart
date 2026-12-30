import 'package:flutter/material.dart';
import 'package:niman/src/core/sealed/library_seal.dart';
import 'package:niman/src/library/library_seals.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/app_switch_list_tile.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// Asks for the password of the library at [root], which is encrypted on this
/// device, and opens it.
final class UnlockLibraryScreen extends StatefulWidget {
  /// The screen for the library at [root].
  const new({required this.controller, required this.root, super.key});

  /// Opens the library.
  final LibrarySession controller;

  /// Where the library is.
  final String root;

  @override
  State<UnlockLibraryScreen> createState() => _UnlockLibraryScreenState();
}

final class _UnlockLibraryScreenState extends State<UnlockLibraryScreen> {
  final TextEditingController _password = TextEditingController();
  bool _keep = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    if (_busy || _password.text.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await LibrarySeals.shared.unlock(
        widget.root,
        _password.text,
        keep: _keep,
      );
      await widget.controller.open(widget.root, create: false);
    } on WrongPassword {
      _error = AppStrings.sealWrong;
    } on Object catch (error) {
      _error = '$error';
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.lock_outline, size: 48),
                const SizedBox(height: 12),
                Text(
                  AppStrings.sealAsk(p.basename(widget.root)),
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                TextField(
                  key: const Key('unlock-password'),
                  controller: _password,
                  autofocus: true,
                  obscureText: true,
                  enableSuggestions: false,
                  autocorrect: false,
                  decoration: InputDecoration(
                    labelText: AppStrings.syncPasswordLabel,
                    errorText: _error,
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _open(),
                ),
                AppSwitchListTile(
                  key: const Key('unlock-keep'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(AppStrings.sealKeep),
                  subtitle: Text(AppStrings.sealKeepAbout),
                  value: _keep,
                  onChanged: _busy ? null : (on) => setState(() => _keep = on),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  key: const Key('unlock-open'),
                  onPressed: _busy ? null : _open,
                  child: Text(AppStrings.actionOpen),
                ),
                const SizedBox(height: 8),
                TextButton(
                  key: const Key('unlock-others'),
                  onPressed: _busy
                      ? null
                      : () => LibrarySeals.shared.asks.value = null,
                  child: Text(AppStrings.sealOthers),
                ),
                // Its place is kept: nothing moves when it goes.
                SizedBox(
                  height: 4,
                  child: _busy ? const LinearProgressIndicator() : null,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
