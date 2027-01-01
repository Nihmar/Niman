import 'package:ffmpeg_kit_flutter_new_min/ffmpeg_session.dart';

/// What `whisper_ggml` runs to convert a file: here, a run that fails.
abstract final class FFmpegKit {
  /// A session that reports a failure, on which `whisper_ggml` reads its
  /// input as it is.
  static Future<FFmpegSession> executeWithArguments(
    List<String> commandArguments,
  ) async => const FFmpegSession();
}
