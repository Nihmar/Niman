/// The plan of a rename, made again at every change of its rules.
library;

import 'dart:async';
import 'dart:isolate';

import 'package:niman/src/core/isolate_gauge.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/rename/rename_plan.dart';
import 'package:niman/src/rename/rename_rule.dart';

/// Makes plans, each asked for in the place of the one before.
///
/// A few files are planned here, at once. Many, or an expression a person
/// wrote — which can take longer than anyone lives on a name of thirty
/// letters — are planned on an isolate that a newer request ends, and
/// [patience] too.
final class RenamePlanner {
  /// A planner that gives an expression [patience] to finish.
  new({this.patience = const Duration(seconds: 3)});

  /// How long a plan may take.
  final Duration patience;

  /// The most files planned without an isolate.
  static const int _few = 200;

  void Function()? _end;

  /// The rows of [request]; null when a newer one, or [close], took its
  /// place. Throws a [TimeoutException] when it takes longer than [patience].
  Future<List<RenameRow>?> plan(RenameRequest request) {
    close();
    final expression = request.rules.any(
      (rule) => rule is FindRule && rule.on && rule.regex && !rule.broken,
    );
    if (request.files.length <= _few && !expression) {
      return Future.value(planRenames(request));
    }
    final answer = Completer<List<RenameRow>?>();
    final port = ReceivePort();
    final job = IsolateGauge.begin('rename: plan');
    Isolate? isolate;
    late final Timer timer;
    void end(void Function() say) {
      if (answer.isCompleted) return;
      say();
      timer.cancel();
      port.close();
      isolate?.kill(priority: Isolate.immediate);
      IsolateGauge.finishJob(job);
    }

    timer = Timer(patience, () {
      end(() => answer.completeError(TimeoutException('rename', patience)));
    });
    _end = () => end(answer.complete);
    port.listen((message) {
      end(
        () => message is List<RenameRow>
            ? answer.complete(message)
            : answer.completeError(StateError('the names were not made')),
      );
    });
    unawaited(
      Isolate.spawn(inApart(_plan), (
        request,
        port.sendPort,
      ), onExit: port.sendPort).then((spawned) {
        isolate = spawned;
        // Ended while it was starting.
        if (answer.isCompleted) spawned.kill(priority: Isolate.immediate);
      }),
    );
    return answer.future;
  }

  /// Ends the plan being made, which answers null.
  void close() {
    _end?.call();
    _end = null;
  }

  static void _plan((RenameRequest, SendPort) message) =>
      Isolate.exit(message.$2, planRenames(message.$1));
}
