/// A file as a space's log has it.
library;

import 'dart:convert';

import 'package:meta/meta.dart';

/// What the encrypted part of an entry says.
@immutable
final class ServerContent {
  /// A file at [path].
  const new({
    required this.path,
    this.size = 0,
    this.modified = 0,
    this.hash = '',
    this.objects = const [],
    this.mount,
    this.live,
  });

  /// Reads [json].
  factory fromJson(Map<String, Object?> json) => ServerContent(
    path: json['p']! as String,
    size: json['s'] as int? ?? 0,
    modified: json['m'] as int? ?? 0,
    hash: json['h'] as String? ?? '',
    objects: [...(json['o'] as List<Object?>? ?? const []).cast<String>()],
    mount: switch (json['x']) {
      final Map<String, Object?> mount => ServerMount.fromJson(mount),
      _ => null,
    },
    live: json['l'] as String?,
  );

  /// Where it is in its space, `/`-separated.
  final String path;

  /// Its size in bytes.
  final int size;

  /// When it was modified, in seconds since the epoch.
  final int modified;

  /// The SHA-1 of its content: what the sync engine compares.
  final String hash;

  /// The encrypted pieces, in order.
  final List<String> objects;

  /// Set when this is no file but the place of another space.
  final ServerMount? mount;

  /// The point of a live session this text was at, as `room/revision`.
  final String? live;

  /// This at another [path].
  ServerContent at(String path) => ServerContent(
    path: path,
    size: size,
    modified: modified,
    hash: hash,
    objects: objects,
    mount: mount,
  );

  /// As it is encrypted.
  Map<String, Object?> toJson() => {
    'p': path,
    if (mount case final mount?) ...{
      't': 'mount',
      'x': mount.toJson(),
    } else ...{
      's': size,
      'm': modified,
      'h': hash,
      'o': objects,
      'l': ?live,
    },
  };

  /// [toJson] as bytes.
  List<int> encode() => utf8.encode(jsonEncode(toJson()));
}

/// Where in a library a folder or a note shared out of it stays.
@immutable
final class ServerMount {
  /// The place of [space]: a folder, or with [note] a note and the files that
  /// go with it.
  const new({required this.space, this.note, this.files = const {}});

  /// Reads [json].
  factory fromJson(Map<String, Object?> json) => ServerMount(
    space: json['space']! as String,
    note: json['note'] as String?,
    files: (json['files'] as Map<String, Object?>? ?? const {}).cast(),
  );

  /// The space.
  final String space;

  /// For a note, its name in the space.
  final String? note;

  /// For a note, where its other files are in the library, by their name in
  /// the space.
  final Map<String, String> files;

  /// This with other [files].
  ServerMount withFiles(Map<String, String> files) =>
      ServerMount(space: space, note: note, files: files);

  /// As it is encrypted.
  Map<String, Object?> toJson() => {
    'space': space,
    'note': ?note,
    if (files.isNotEmpty) 'files': files,
  };
}

/// The current version of a file.
@immutable
final class ServerHead {
  /// Version [seq] of the file the server calls [id].
  const new({
    required this.id,
    required this.seq,
    required this.content,
    required this.personal,
    this.proof,
  });

  /// The server's name for the path.
  final String id;

  /// The commit it was made in.
  final int seq;

  /// What it is.
  final ServerContent content;

  /// Whether it is this member's own, and nobody else's.
  final bool personal;

  /// What it takes to check who wrote it, until that was done.
  final ServerProof? proof;

  /// This, checked.
  ServerHead get proven =>
      ServerHead(id: id, seq: seq, content: content, personal: personal);
}

/// An entry's signature, kept until the file is first read: checking a
/// hundred thousand on the first day would take minutes.
@immutable
final class ServerProof {
  /// [text] signed by [user] as [sig], at the server's time [at].
  const new({
    required this.user,
    required this.text,
    required this.sig,
    required this.at,
  });

  /// Reads [encode]'s text.
  factory decode(String text) {
    final [user, at, sig, ...lines] = text.split('\n');
    return ServerProof(
      user: user,
      at: int.parse(at),
      sig: base64.decode(sig),
      text: lines.join('\n'),
    );
  }

  /// Who says they wrote it.
  final String user;

  /// What they signed.
  final String text;

  /// The signature.
  final List<int> sig;

  /// When, by the server's clock, in milliseconds.
  final int at;

  /// As it is kept.
  String encode() => [user, '$at', base64.encode(sig), text].join('\n');
}
