import 'package:flutter/foundation.dart';
import 'package:niman/src/sync/reconcile.dart';

/// A note open here together with others, as the sync of its file needs to
/// know it.
abstract interface class LiveSeat {
  /// The session's room.
  String get room;

  /// The last batch heard.
  int get rev;

  /// Whether somebody else is in it.
  bool get others;

  /// Whether this member may write the note. One who may only read saves
  /// nothing: their file is the server's, whatever is on their screen.
  bool get writes;

  /// Whether the note was left, and its last letters are on their way.
  bool get leaving;

  /// Whether this is the device that saves the note for everyone.
  bool get leads;
}

/// A text that is a point of a live session: after batch [rev] of [room].
@immutable
final class LiveMark {
  /// The point [rev] of [room]; [sha256] is of the file with that text.
  const new(this.room, this.rev, {this.sha256 = ''});

  /// Reads a file's mark as the server has it, or null.
  static LiveMark? read(String? text) {
    final at = text?.lastIndexOf('/') ?? -1;
    if (at < 1) return null;
    final rev = int.tryParse(text!.substring(at + 1));
    return rev == null ? null : LiveMark(text.substring(0, at), rev);
  }

  /// The room.
  final String room;

  /// The batch.
  final int rev;

  /// The SHA-256 of the file.
  final String sha256;

  @override
  String toString() => '$room/$rev';
}

/// The notes open together with others, and which of the files on this disk
/// are a point of such a session: two files that are points of one session are
/// never merged, since the later one has all that is in the other.
final class LiveFiles {
  /// The sessions, by the note's path in the library.
  final Map<String, LiveSeat> seats = {};

  /// The files, by path; one written since no longer has the mark's hash.
  final Map<String, LiveMark> marks = {};

  /// Whether the note at [path] is open here, in a pane that writes it live.
  bool busy(String path) => !(seats[path]?.leaving ?? true);

  /// Whether a sync has to ask about the file at [path].
  bool concerns(String path) =>
      seats.containsKey(path) || marks.containsKey(path);

  /// What to do about a file for which the plan says [planned]: the plan's
  /// [SyncActionKind], another, or null to leave it for now. [local] is the
  /// SHA-256 of the file here, [remote] the mark of the server's.
  SyncActionKind? decide(
    String path,
    SyncActionKind planned, {
    required String? local,
    required LiveMark? remote,
  }) {
    final seat = seats[path];
    if (seat != null && !seat.writes) return planned;
    final others = seat?.others ?? false;
    final mark = marks[path];
    final here = mark != null && mark.sha256 == local ? mark : null;
    if (here != null && here.room == remote?.room) {
      final behind =
          here.rev < remote!.rev ||
          (here.rev == remote.rev && !(others && seat!.leads));
      // One device writes the file for all; the others have the text already.
      if (others && (behind || !seat!.leads)) return null;
      return behind ? SyncActionKind.download : SyncActionKind.upload;
    }
    if (seat == null) return planned;
    if (others && !seat.leads) return null;
    // The text here is of the moment, with letters not everyone has yet: it
    // waits for a point of the session, which comes at the first pause.
    final unsettled = here == null && (others || seat.room == remote?.room);
    if (unsettled &&
        (planned == SyncActionKind.upload || seat.room == remote?.room)) {
      return null;
    }
    return planned;
  }
}
