/// Merges two devices' whiteboards card by card (#1613).
///
/// The result is this device's file with the other side's edits applied, so
/// what nobody touched keeps its bytes. Cards and arrows are paired by id,
/// then field by field, a place, a size and what a card is each being one
/// field: one side's change wins, two different changes keep this device's, a
/// text changed two ways keeps both cards side by side, and a card deleted on
/// one side but changed or connected on the other stays.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_merger.dart';

/// A card whose text would have been lost: this device's card stays, and a
/// copy with the other text is put beside it ([copyId]).
@immutable
final class WhiteboardTextConflict {
  /// The conflict between [nodeId] and its new [copyId].
  const new({
    required this.nodeId,
    required this.copyId,
    required this.text,
    this.copyIsOurs = false,
  });

  /// The card both devices changed.
  final String nodeId;

  /// The id of the copy beside it.
  final String copyId;

  /// The text the copy carries.
  final String text;

  /// Whether that text is this device's: the card became something else on
  /// the other.
  final bool copyIsOurs;

  @override
  String toString() => 'text conflict on $nodeId (copy $copyId)';
}

/// What merging two whiteboards answered: [text], or why it refused.
@immutable
final class WhiteboardMergeResult {
  const new _({this.text, this.reason, this.duplicated = const []});

  /// The merged file.
  const new merged(
    String text, {
    List<WhiteboardTextConflict> duplicated = const [],
  }) : this._(text: text, duplicated: duplicated);

  /// Nothing merged, with [reason]; both files are left for the user.
  const new refused(String reason) : this._(reason: reason);

  /// The merged text, or null when it refused.
  final String? text;

  /// Why it refused, or null when it merged.
  final String? reason;

  /// The texts kept twice.
  final List<WhiteboardTextConflict> duplicated;

  /// Whether it merged.
  bool get merged => text != null;

  /// Whether the merge changes [local], the file this device had.
  bool changesLocal(String local) => text != null && text != local;
}

/// Merges [local] and [remote] over the version both sides started from
/// ([base]).
///
/// Without [base], or when a side is not a whiteboard or repeats an `id`,
/// nothing merges ([WhiteboardMergeResult.refused]). It never throws: what it
/// cannot do is refused too, and both files are there for the user.
WhiteboardMergeResult mergeWhiteboards({
  required String? base,
  required String local,
  required String remote,
}) {
  if (base == null) {
    return const WhiteboardMergeResult.refused('no common version');
  }
  try {
    final documents = <WhiteboardDocument>[];
    for (final (name, text) in [
      ('base', base),
      ('local', local),
      ('remote', remote),
    ]) {
      final WhiteboardDocument document;
      try {
        document = WhiteboardDocument.parse(text);
      } on WhiteboardParseException catch (error) {
        return WhiteboardMergeResult.refused('$name does not parse: $error');
      }
      if (document.hasRepeatedIds) {
        return WhiteboardMergeResult.refused('$name repeats an id');
      }
      documents.add(document);
    }
    // One side is as it was: the other is the whole answer, byte for byte.
    if (local == remote || remote == base) {
      return WhiteboardMergeResult.merged(local);
    }
    if (local == base) return WhiteboardMergeResult.merged(remote);
    final (:document, :duplicated) = WhiteboardMerger(
      base: documents[0],
      local: documents[1],
      remote: documents[2],
    ).merge();
    return WhiteboardMergeResult.merged(document.text, duplicated: duplicated);
  } on Object catch (error) {
    // A fault here must not stop a sync, nor pass for a merge.
    return WhiteboardMergeResult.refused('the merge failed: $error');
  }
}

/// Texts up to this many characters (all three together) are merged on the
/// calling isolate; an isolate costs more than the merge itself.
const int _inlineLimit = 20000;

/// [mergeWhiteboards], off the calling isolate when the files are long.
Future<WhiteboardMergeResult> mergeWhiteboardsAside({
  required String? base,
  required String local,
  required String remote,
}) async {
  final size = (base?.length ?? 0) + local.length + remote.length;
  if (base == null || size <= _inlineLimit) {
    return mergeWhiteboards(base: base, local: local, remote: remote);
  }
  try {
    return await runApart(
      () => mergeWhiteboards(base: base, local: local, remote: remote),
    );
  } on Object catch (error) {
    return WhiteboardMergeResult.refused('the merge failed: $error');
  }
}
