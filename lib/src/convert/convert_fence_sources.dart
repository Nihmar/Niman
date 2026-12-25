/// The lists a note's `todo` fences are, for the sources of those fences.
library;

import 'package:niman/src/export/printed_fence.dart';

/// The lists a note's `todo` fences are at the moment of the export, by their
/// sources, for the note at library-relative [note].
typedef ConvertFenceSources = Future<PrintedFences> Function(
  List<String> sources,
  String note,
);
