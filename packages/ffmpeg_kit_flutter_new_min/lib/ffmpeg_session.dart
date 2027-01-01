import 'package:ffmpeg_kit_flutter_new_min/return_code.dart';

/// A run that never was.
final class FFmpegSession {
  /// Creates the failed run.
  const FFmpegSession();

  /// How it ended: a failure.
  Future<ReturnCode?> getReturnCode() async => const ReturnCode(1);
}
