# ffmpeg_kit_flutter_new_min, emptied

`whisper_ggml` depends on the package of this name to convert audio. Niman
never needs it: the app hands whisper a 16 kHz mono WAV it made itself
(`lib/src/transcription/`), from a format the system decoded where it was
not a WAV: `AudioDecoder.kt` on Android, `packages/niman_apple` on macOS and
iOS.

So `dependency_overrides` in the app's `pubspec.yaml` puts this package in
place of the published one. It has the three files `whisper_ggml` imports
and the members it calls, written here, and a run that always fails: on
that, `whisper_ggml` reads its input as it is.

What it spares: 15 MB of FFmpeg in the Android APK and 76 MB of frameworks
in the Apple builds, and a decoder to keep patched (the 2.1.0 build Android
carried held FFmpeg 7.1.1, open to CVE-2026-8461).

When `whisper_ggml` is upgraded, `flutter analyze` does not look inside it:
a build says whether it calls something this package does not have.
