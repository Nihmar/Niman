/// A whiteboard saved as a picture or as a PDF (#1615), all of it or the
/// selected cards.
library;

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:niman/src/core/app_theme.dart';
import 'package:niman/src/export/paper_size.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/theme/palettes.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_controller.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_image.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:path/path.dart' as p;

/// What saves a drawing of one open whiteboard.
final class WhiteboardSaving {
  /// Saves the whiteboard of [controller], at the absolute [path], through
  /// what [services] lends; [context] is where its colours are read.
  const new({
    required this.controller,
    required this.services,
    required this.path,
    required this.libraryPath,
    required this.context,
  });

  /// The whiteboard.
  final WhiteboardController controller;

  /// What the library lends.
  final NoteServices Function() services;

  /// The file's absolute path.
  final String Function() path;

  /// The file's library-relative path.
  final String Function() libraryPath;

  /// The pane's context, or null once it is gone.
  final BuildContext? Function() context;

  /// Whether there is somewhere to save to and something to draw.
  bool get offered =>
      services().saveFile != null &&
      (controller.scene?.document.nodes.isNotEmpty ?? false);

  /// Saves a PNG in the colours it is shown in, of the selected cards alone
  /// when [selection] says so.
  Future<void> picture({bool selection = false}) async {
    final document = _document(selection: selection);
    final context = this.context();
    if (document == null || context == null) return;
    final theme = Theme.of(context);
    await _save(
      extension: 'png',
      label: 'PNG',
      mimeType: 'image/png',
      make: () => whiteboardPng(
        document,
        theme: theme,
        path: libraryPath(),
        services: services(),
      ),
    );
  }

  /// Saves a PDF of one page, for paper: in the theme's light colours.
  Future<void> pdf({bool selection = false}) async {
    final document = _document(selection: selection);
    if (document == null) return;
    await _save(
      extension: 'pdf',
      label: AppStrings.exportFormatPdf,
      mimeType: 'application/pdf',
      make: () async => await whiteboardPdf(
        document,
        theme: whiteboardPaperTheme(),
        path: libraryPath(),
        services: services(),
        paper: await services().pdfPaper?.call() ?? PaperSize.a4,
      ),
    );
  }

  Future<void> _save({
    required String extension,
    required String label,
    required String mimeType,
    required Future<Uint8List?> Function() make,
  }) async {
    final path = this.path();
    await services().saveFile?.call(
      beside: path,
      name: '${p.basenameWithoutExtension(path)}.$extension',
      label: label,
      mimeType: mimeType,
      make: () async => (await make())!,
    );
  }

  /// What is drawn: as it stands now, saved or not.
  WhiteboardDocument? _document({required bool selection}) {
    if (!selection) return controller.scene?.document;
    final cards = controller.commands.copied();
    return cards == null ? null : WhiteboardDocument.parse(cards);
  }
}

/// The colours a whiteboard is drawn in for paper.
ThemeData whiteboardPaperTheme() =>
    buildAppTheme(AppThemes.effective, Brightness.light);
