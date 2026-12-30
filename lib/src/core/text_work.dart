import 'package:niman/src/core/run_apart.dart';

/// The characters from which a text is work for an isolate: under them a
/// reading of it takes less than the isolate does.
const int _long = 16384;

/// The answer of [work], which reads a text of [length] characters: found in
/// an isolate for a long one, and where it is asked for otherwise.
///
/// For the readings a command or a save makes of a whole note, a tenth of a
/// second each for a novel. [work] is sent to the isolate, so it closes over
/// data only: a function of its own at the top level, given its arguments.
Future<T> overText<T>(int length, T Function() work) async =>
    length < _long ? work() : await runApart(work);
