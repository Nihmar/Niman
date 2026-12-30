import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niman/src/core/sealed/device_folders.dart';
import 'package:niman/src/core/sealed/library_seal.dart';
import 'package:niman/src/core/sealed/sealed_files.dart';
import 'package:niman/src/library/library_seals.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/seal/seal_work_page.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:path/path.dart' as p;

/// The library's encryption on this device: turning it on with a password,
/// and, once it is, what can be done with it.
final class SealSettings extends ConsumerStatefulWidget {
  /// The encryption of the library open in [controller].
  const new({required this.controller, this.highlight, super.key});

  /// The open library.
  final LibrarySession controller;

  /// The row the search was looking for.
  final Key? highlight;

  @override
  ConsumerState<SealSettings> createState() => _SealSettingsState();
}

final class _SealSettingsState extends ConsumerState<SealSettings> {
  final TextEditingController _password = TextEditingController();
  final TextEditingController _again = TextEditingController();
  bool _keep = false;
  String? _error;

  String get _root => widget.controller.root ?? '';

  final bool _sealed = DeviceFolders.sealedLibrary != null;

  @override
  void initState() {
    super.initState();
    if (_sealed) {
      unawaited(
        LibrarySeals.shared.opensAlone(_root).then((alone) {
          if (mounted) setState(() => _keep = alone);
        }),
      );
    }
  }

  @override
  void dispose() {
    _password.dispose();
    _again.dispose();
    super.dispose();
  }

  Future<bool> _saved() async {
    final failed = await saveBeforeLeaving(ref.read(unsavedTrackerProvider));
    if (failed == null) return true;
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppStrings.closeSaveFailed)));
    }
    return false;
  }

  Future<void> _work({
    required String title,
    required String done,
    required Future<List<String>> Function(String, SealProgress) work,
  }) async {
    if (!await _saved() || !mounted) return;
    // Over everything: the pages of the library go when it closes.
    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (context) => SealWorkPage(
          title: title,
          done: done,
          controller: widget.controller,
          work: work,
        ),
      ),
    );
  }

  Future<void> _seal() async {
    final password = _password.text;
    final error = password.length < 8
        ? AppStrings.sealShort
        : password != _again.text
        ? AppStrings.sealDiffer
        : null;
    setState(() => _error = error);
    if (error != null) return;
    final keep = _keep;
    await _work(
      title: AppStrings.sealWorking,
      done: AppStrings.sealDone,
      work: (root, progress) => LibrarySeals.shared.seal(
        root,
        password,
        keep: keep,
        progress: progress,
      ),
    );
  }

  Future<void> _unseal() async {
    final root = _root;
    final password = await showDialog<String>(
      context: context,
      builder: (context) => _PasswordDialog(
        title: AppStrings.sealStop,
        body: AppStrings.sealStopAbout,
        check: (password, _) => LibrarySeal.unlock(root, password),
      ),
    );
    if (password == null) return;
    await _work(
      title: AppStrings.sealOpening,
      done: AppStrings.sealUndone,
      work: (root, progress) =>
          LibrarySeals.shared.unseal(root, password, progress: progress),
    );
  }

  Future<void> _change() async {
    final root = _root;
    final done = await showDialog<String>(
      context: context,
      builder: (context) => _PasswordDialog(
        title: AppStrings.sealChange,
        fresh: true,
        check: (password, next) async {
          final key = await LibrarySeal.unlock(root, password);
          await LibrarySeal.setPassword(root, key, next);
        },
      ),
    );
    if (done == null || !mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(AppStrings.sealChanged)));
  }

  Future<void> _lock() async {
    final root = _root;
    if (!await _saved()) return;
    await widget.controller.close();
    await LibrarySeals.shared.lock(root);
  }

  Future<void> _setKeep({required bool keep}) async {
    setState(() => _keep = keep);
    if (!_sealed) return;
    try {
      await LibrarySeals.shared.keep(_root, keep: keep);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _keep = !keep);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  @override
  Widget build(BuildContext context) => SettingsAreaShell(
    title: AppStrings.sealTitle,
    controller: widget.controller,
    library: true,
    highlight: widget.highlight,
    body: ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        for (final text in [
          AppStrings.sealAbout,
          AppStrings.sealAboutOthers,
          AppStrings.sealAboutLess,
          if (!_sealed) AppStrings.sealAboutForget,
        ])
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(text),
          ),
        const SizedBox(height: 16),
        if (!_sealed)
          for (final (key, field, label) in [
            ('seal-password', _password, AppStrings.syncPasswordLabel),
            ('seal-again', _again, AppStrings.sealAgain),
          ])
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: TextField(
                key: Key(key),
                controller: field,
                obscureText: true,
                enableSuggestions: false,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: label,
                  errorText: field == _again ? _error : null,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
        HighlightRow(
          key: const Key('seal-keep'),
          child: SettingsSwitchRow(
            title: AppStrings.sealKeep,
            description: AppStrings.sealKeepAbout,
            value: _keep,
            onChanged: (keep) => _setKeep(keep: keep),
          ),
        ),
        if (!_sealed)
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              key: const Key('seal-start'),
              onPressed: _seal,
              child: Text(AppStrings.sealStart),
            ),
          )
        else ...[
          HighlightRow(
            key: const Key('seal-lock'),
            child: SettingsActionRow(
              title: AppStrings.sealLock,
              description: AppStrings.sealLockAbout,
              onTap: _lock,
            ),
          ),
          HighlightRow(
            key: const Key('seal-change'),
            child: SettingsActionRow(
              title: AppStrings.sealChange,
              onTap: _change,
            ),
          ),
          HighlightRow(
            key: const Key('seal-stop'),
            child: SettingsActionRow(
              title: AppStrings.sealStop,
              description: AppStrings.sealStopAbout,
              destructive: true,
              onTap: _unseal,
            ),
          ),
        ],
      ],
    ),
  );
}

/// Asks for the library's password, and a new one with [fresh], and closes
/// with it once [check] takes it.
final class _PasswordDialog extends StatefulWidget {
  const new({
    required this.title,
    required this.check,
    this.body,
    this.fresh = false,
  });

  final String title;
  final String? body;
  final bool fresh;
  final Future<void> Function(String password, String next) check;

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

final class _PasswordDialogState extends State<_PasswordDialog> {
  final TextEditingController _password = TextEditingController();
  final TextEditingController _next = TextEditingController();
  final TextEditingController _again = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _next.dispose();
    _again.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    if (_busy) return;
    if (widget.fresh && _next.text.length < 8) {
      return setState(() => _error = AppStrings.sealShort);
    }
    if (_next.text != _again.text) {
      return setState(() => _error = AppStrings.sealDiffer);
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.check(_password.text, _next.text);
      if (mounted) Navigator.pop(context, _password.text);
      return;
    } on WrongPassword {
      _error = AppStrings.sealWrong;
    } on Object catch (error) {
      _error = '$error';
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    key: const Key('seal-dialog'),
    title: Text(widget.title),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.body case final body?) Text(body),
          for (final (key, field, label) in [
            ('seal-dialog-password', _password, AppStrings.syncPasswordLabel),
            if (widget.fresh) ...[
              ('seal-dialog-new', _next, AppStrings.sealNew),
              ('seal-dialog-again', _again, AppStrings.sealAgain),
            ],
          ])
            TextField(
              key: Key(key),
              controller: field,
              obscureText: true,
              enableSuggestions: false,
              autocorrect: false,
              decoration: InputDecoration(labelText: label),
            ),
          const SizedBox(height: 8),
          SizedBox(
            height: 20,
            child: Text(
              _error ?? '',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: Text(AppStrings.actionCancel),
      ),
      TextButton(
        key: const Key('seal-dialog-go'),
        onPressed: _busy ? null : _go,
        child: Text(AppStrings.srvContinue),
      ),
    ],
  );
}

/// Says that what was just opened in another program is a copy, when the
/// file at [path] is an encrypted one.
void sayIfCopied(BuildContext context, String path) {
  if (SealedFiles.keyOf(p.normalize(path)) == null) return;
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(AppStrings.sealCopied)));
}
