import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/sealed/library_seal.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/strings.dart';

/// Encrypts a library, or takes its encryption off: closes it, shows how far
/// the files are, and opens it again. It cannot be left meanwhile.
final class SealWorkPage extends StatefulWidget {
  /// Runs [work] on the library open in [controller].
  const new({
    required this.title,
    required this.done,
    required this.controller,
    required this.work,
    super.key,
  });

  /// What is being done.
  final String title;

  /// Said when it is.
  final String done;

  /// The open library.
  final LibrarySession controller;

  /// Changes the files of the library at `root` and answers those it could
  /// not.
  final Future<List<String>> Function(String root, SealProgress progress) work;

  @override
  State<SealWorkPage> createState() => _SealWorkPageState();
}

final class _SealWorkPageState extends State<SealWorkPage> {
  static const _log = AppLogger(name: 'seal');

  (int, int)? _progress;
  String? _result;

  @override
  void initState() {
    super.initState();
    unawaited(_run());
  }

  Future<void> _run() async {
    final session = widget.controller;
    final root = session.root!;
    String result;
    await session.close();
    try {
      final left = await widget.work(root, (done, all) {
        if (mounted) setState(() => _progress = (done, all));
      });
      result = left.isEmpty
          ? widget.done
          : AppStrings.sealLeft(left.join(', '));
    } on Object catch (error) {
      _log.error('$error');
      result = '$error';
    }
    await session.open(root, create: false);
    if (mounted) setState(() => _result = result);
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    final progress = _progress;
    return PopScope(
      canPop: result != null,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      result ?? widget.title,
                      key: const Key('seal-state'),
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    if (result == null) ...[
                      LinearProgressIndicator(
                        value: progress == null
                            ? null
                            : progress.$1 / progress.$2,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        progress == null
                            ? ''
                            : AppStrings.sealProgress(
                                '${progress.$1}',
                                '${progress.$2}',
                              ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Text(AppStrings.sealWait, textAlign: TextAlign.center),
                    ] else
                      FilledButton(
                        key: const Key('seal-done'),
                        onPressed: () => Navigator.pop(context),
                        child: Text(AppStrings.tourDone),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
