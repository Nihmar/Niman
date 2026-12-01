/// The names an exported zip or book is written under (#24, split out of
/// `shell_export_flow.dart`): the file name a folder's name makes, and a
/// path no file holds yet.
library;

import 'dart:io';

import 'package:path/path.dart' as p;

/// The zip's file name for a folder called [name]: the characters a file
/// name cannot hold become dashes, the names Windows reserves become
/// something else, and a name of dots reads as "export".
String zipFileName(String name, String extension) {
  var wanted = name.replaceAll(RegExp(r'[\/:*?"<>|]'), '-').trim();
  // Windows rejects a name that ends in a dot or a space, and treats the
  // device names — CON, NUL, COM1 — as the devices themselves.
  wanted = wanted.replaceAll(RegExp(r'[. ]+$'), '');
  if (_windowsDevices.contains(wanted.toUpperCase())) wanted = 'export';
  return '${wanted.isEmpty ? 'export' : wanted}.$extension';
}

/// A path no file holds yet: [name]'s zip, or `name (2).epub`, `(3)`…
/// beside it. The picker chose the folder, not the name, and truncating
/// an export the user already has is not a choice to make for them.
Future<String> freeZipPath(String folder, String name, String extension) async {
  final wanted = zipFileName(name, extension);
  final stem = p.basenameWithoutExtension(wanted);
  var path = p.join(folder, wanted);
  // A stat per candidate, awaited: a `statSync` here would be a FUSE round
  // trip on the UI isolate on Android, and the rule is no disk I/O there.
  for (var n = 2; await File(path).exists(); n++) {
    path = p.join(folder, '$stem ($n).$extension');
  }
  return path;
}

/// The names Windows treats as devices, whatever their extension.
final Set<String> _windowsDevices = <String>{
  'CON',
  'PRN',
  'AUX',
  'NUL',
  for (var n = 1; n <= 9; n++) 'COM$n',
  for (var n = 1; n <= 9; n++) 'LPT$n',
};
