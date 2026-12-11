/// The text read from an area (#1479): a dialog that reads it, shows it, and
/// copies it, looks it up, or hands it to an annotation.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niman/src/core/download/downloadable.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/ocr/ocr_area.dart';
import 'package:niman/src/ocr/ocr_installation_provider.dart';
import 'package:niman/src/ocr/ocr_page_source.dart';
import 'package:niman/src/ui/dictionary_lookup_flow.dart';
import 'package:niman/src/ui/ocr/ocr_download_notice.dart';
import 'package:niman/src/ui/strings.dart';

const AppLogger _log = AppLogger(name: 'ocr');

/// Reads the [pixels] of an image, [area] of them (fractions of its sides)
/// when given, and shows the text: to copy, to look up, and, where
/// [onAnnotate] is given, to annotate with.
Future<void> showOcrAreaText(
  BuildContext context, {
  required Future<OcrPixels> Function() pixels,
  Rect? area,
  void Function(String text)? onAnnotate,
  OcrTextReader? reader,
}) {
  final container = ProviderScope.containerOf(context, listen: false);
  final read =
      reader ??
      OcrAreaReader(installation: container.read(ocrInstallationProvider));
  return showDialog<void>(
    context: context,
    builder: (context) => _OcrAreaDialog(
      reader: read,
      pixels: pixels,
      area: area,
      onAnnotate: onAnnotate,
    ),
  );
}

/// What the dialog is showing.
enum _Stage { reading, download, downloading, text, nothing, failed }

final class _OcrAreaDialog extends StatefulWidget {
  const new({
    required this.reader,
    required this.pixels,
    required this.area,
    this.onAnnotate,
  });

  final OcrTextReader reader;
  final Future<OcrPixels> Function() pixels;
  final Rect? area;
  final void Function(String text)? onAnnotate;

  @override
  State<_OcrAreaDialog> createState() => _OcrAreaDialogState();
}

final class _OcrAreaDialogState extends State<_OcrAreaDialog> {
  _Stage _stage = _Stage.reading;
  String _text = '';
  String _selected = '';

  /// What the engine or the languages still lack, when they do.
  List<Downloadable> _missing = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_read());
  }

  Future<void> _read() async {
    try {
      final text = await widget.reader.read(
        await widget.pixels(),
        area: widget.area,
      );
      if (!mounted) return;
      setState(() {
        _text = text.trim();
        _stage = _text.isEmpty ? _Stage.nothing : _Stage.text;
      });
    } on OcrNotReady catch (lack) {
      // Said in place, with its size, as the Recognize text sheet says it:
      // the reader decides whether to fetch it (#1479).
      if (!mounted) return;
      setState(() {
        _missing = lack.missing;
        _stage = _Stage.download;
      });
    } on Object catch (error) {
      _log.warning('the area could not be read: $error');
      if (mounted) setState(() => _stage = _Stage.failed);
    }
  }

  /// Downloads what was missing, then reads the area again.
  Future<void> _download() async {
    setState(() => _stage = _Stage.downloading);
    try {
      await widget.reader.download(_missing);
    } on Object catch (error) {
      _log.warning('the download did not complete: $error');
      if (mounted) setState(() => _stage = _Stage.failed);
      return;
    }
    if (!mounted) return;
    setState(() => _stage = _Stage.reading);
    await _read();
  }

  /// What a look-up or a copy takes: the words selected, else the whole.
  String get _taken => _selected.trim().isEmpty ? _text : _selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      key: const Key('ocr-area-dialog'),
      title: Text(AppStrings.ocrAreaTitle),
      content: SizedBox(
        width: 480,
        child: switch (_stage) {
          _Stage.reading => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(
              key: Key('ocr-area-reading'),
              child: CircularProgressIndicator(),
            ),
          ),
          _Stage.text => ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 320),
            child: SingleChildScrollView(
              child: SelectableText(
                _text,
                key: const Key('ocr-area-text'),
                onSelectionChanged: (selection, _) =>
                    _selected = selection.textInside(_text),
              ),
            ),
          ),
          _Stage.nothing => Text(
            AppStrings.ocrAreaNothing,
            key: const Key('ocr-area-nothing'),
          ),
          _Stage.download when _missing.isEmpty => Text(
            AppStrings.ocrEngineUnavailable,
            key: const Key('ocr-area-unavailable'),
          ),
          _Stage.download => OcrDownloadNotice(
            key: const Key('ocr-area-download'),
            missing: _missing,
          ),
          _Stage.downloading => Column(
            key: const Key('ocr-area-downloading'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppStrings.ocrPreparing),
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
            ],
          ),
          _Stage.failed => Text(
            AppStrings.ocrFailed,
            key: const Key('ocr-area-failed'),
            style: TextStyle(color: theme.colorScheme.error),
          ),
        },
      ),
      actions: [
        if (_stage == _Stage.download && _missing.isNotEmpty)
          FilledButton(
            key: const Key('ocr-area-download-button'),
            onPressed: () => unawaited(_download()),
            child: Text(AppStrings.ocrDownloadAndRecognize),
          ),
        if (_stage == _Stage.text) ...[
          TextButton(
            key: const Key('ocr-area-copy'),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final copied = AppStrings.cheatsheetCopied;
              await Clipboard.setData(ClipboardData(text: _taken));
              messenger.showSnackBar(SnackBar(content: Text(copied)));
            },
            child: Text(AppStrings.cheatsheetCopy),
          ),
          TextButton(
            key: const Key('ocr-area-look-up'),
            onPressed: () => unawaited(
              showDictionaryLookup(
                context,
                selection: _taken,
                surface: DictionarySurface.text,
              ),
            ),
            child: Text(AppStrings.lookUpAction),
          ),
          if (widget.onAnnotate case final annotate?)
            TextButton(
              key: const Key('ocr-area-annotate'),
              onPressed: () {
                Navigator.of(context).pop();
                annotate(_text);
              },
              child: Text(AppStrings.annotateAction),
            ),
        ],
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AppStrings.replaceCancel),
        ),
      ],
    );
  }
}
