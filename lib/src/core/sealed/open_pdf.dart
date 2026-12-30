import 'dart:io';

import 'package:niman/src/core/sealed/sealed_files.dart';
import 'package:pdfrx/pdfrx.dart';

/// `PdfDocument.openFile`, for an encrypted file too: pdfium asks for the
/// parts it needs, and never sees the disk.
Future<PdfDocument> openPdf(
  String path, {
  bool useProgressiveLoading = false,
}) async {
  if (await SealedFiles.findPlaceOf(path) == path) {
    return await PdfDocument.openFile(
      path,
      useProgressiveLoading: useProgressiveLoading,
    );
  }
  final file = await File(path).open();
  try {
    return await PdfDocument.openCustom(
      read: (buffer, position, size) {
        file.setPositionSync(position);
        return file.readIntoSync(buffer, 0, size);
      },
      fileSize: await file.length(),
      sourceName: path,
      useProgressiveLoading: useProgressiveLoading,
      onDispose: file.closeSync,
    );
  } on Object {
    await file.close();
    rethrow;
  }
}
