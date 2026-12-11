/// The JSON a folder's listing is kept as (#1492).
library;

import 'dart:convert';

import 'package:niman/src/sync/webdav/webdav_multistatus.dart';

/// The entries of one remote folder: its syncable files and the folders the
/// walk goes into.
final class FolderListing {
  /// A listing of [files] and [folders].
  const new(this.files, this.folders);

  /// The syncable files directly in the folder.
  final List<WebDavResource> files;

  /// The folders directly in it the walk goes into, library-relative.
  final List<String> folders;
}

/// [listing] as JSON text.
String encodeFolderListing(FolderListing listing) => jsonEncode({
  'files': [
    for (final file in listing.files)
      {
        'p': file.path,
        'e': file.etag,
        's': file.size,
        'm': file.modified?.millisecondsSinceEpoch,
        'i': file.fileId,
        if (file.checksums.isNotEmpty) 'c': file.checksums,
      },
  ],
  'folders': listing.folders,
});

/// The listing [encodeFolderListing] made of [text], or null when it is not
/// one: a listing that does not read is a folder that is walked.
FolderListing? decodeFolderListing(String text) {
  try {
    final json = jsonDecode(text);
    if (json is! Map) return null;
    final files = <WebDavResource>[];
    for (final entry in json['files']! as List<Object?>) {
      final map = entry! as Map<Object?, Object?>;
      final modified = map['m'];
      files.add(
        WebDavResource(
          path: map['p']! as String,
          isCollection: false,
          etag: map['e'] as String?,
          size: map['s'] as int?,
          modified: modified is int
              ? DateTime.fromMillisecondsSinceEpoch(modified, isUtc: true)
              : null,
          fileId: map['i'] as String?,
          checksums: {
            for (final c
                in (map['c'] as Map<Object?, Object?>? ?? const {}).entries)
              c.key! as String: c.value! as String,
          },
        ),
      );
    }
    return FolderListing(files, [
      for (final folder in json['folders']! as List<Object?>) folder! as String,
    ]);
  } on Object {
    return null;
  }
}
