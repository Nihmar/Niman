# Audio transcription (whisper_ggml)

On-device speech-to-text for audio notes: the clip menu's "Transcribe"
action runs [whisper_ggml](https://pub.dev/packages/whisper_ggml)
(whisper.cpp 1.9.1, CPU backend) and writes the text into the clip's
description (the `> ` lines after the embed, see
`lib/src/ui/kinds/audio_chat.dart`). Work in progress on
`feat/whisper-transcription`.

## Models and settings (phase 1)

Code: `lib/src/transcription/` (logic) and `lib/src/ui/transcription/`
(settings section, models page).

| File | Role |
|------|------|
| `transcription_model.dart` | The catalog: multilingual tiny, base, small, medium, large-v3 with their published sizes. Android hides large-v3 and flags medium as slow. |
| `core/download/` (shared with OCR) | `download_files.dart`: disk state — an item is installed when its file (`<model dir>/ggml-<name>.bin`) exists; a `<file>.part` is an interrupted download, kept for resuming. `file_download.dart`: one download attempt in a spawned isolate — HTTP stream to `<file>.part` (resumed with `Range: bytes=<size>-` when the file exists), progress every 250 ms, rename only when the byte count matches the full size (and the pinned SHA-256, when the catalog has one), 30 s stall timeout; a failure keeps the partial file and says whether it is transient; cancel (and stop, which keeps the file) is a message to the isolate, which closes the file, removes it for a cancel and exits before the call returns; a kill is the fallback for an isolate that does not answer. `downloader.dart`: attempts, retries and resumes — transient failures (network, timeout, 5xx, a cut-off body) retry after 2, 5, 10, 20, 30 s from the bytes on disk; when those run out the item is paused with its bytes kept. |
| `transcription_settings.dart`, `transcription_settings_store.dart` | Default model and language, stored as `transcription.json` in the model directory (temp write + rename, off the UI isolate). |
| `transcription_models.dart` | `TranscriptionModels` (ChangeNotifier) behind `transcriptionModelsProvider`: per-model state, downloads that outlive the page, default and language. |

- **Model directory:** `WhisperController.getModelDir()`, the app support
  directory (`%APPDATA%\dev.niman\niman` on Windows). `whisper_ggml` loads
  `ggml-<name>.bin` from there by enum, so downloads must land there.
- **Settings live next to the models, not in `AppDatabase`.** They
  describe the files on this device, and the schema's next migration
  (v22) belongs to the sync work; a JSON file keeps the two independent.
- **Leaving the app mid-download (Android):** a process that is not in
  the foreground is frozen within seconds (and some vendors cut its
  network), so the connection drops. The download does not start over:
  the retry resumes from the `.part` once the app runs again, and
  `AppLifecycleListener.onResume` restarts paused downloads. It does not
  continue *while* the app is in the background; that needs a foreground
  service. Hugging Face honors `Range` through its CDN redirect (`206`
  with `Content-Range`, checked 2026-09-15).
- **Default model:** the first model to finish downloading becomes the
  default when none is set; deleting the default hands it to the smallest
  model left, or none.
- **Language:** `app` (the app's language, the default), `auto` (whisper
  detects it) or an app language id. Whisper gets ISO 639-1 codes;
  Norwegian Bokmål `nb` becomes `no`.
- **UI:** Settings → Transcription has *Model* (opens the models page)
  and *Language* (a choice dialog). The page groups Downloaded /
  Downloading / Available; tapping a downloaded row makes it the default,
  delete asks first, a failed download offers Retry, a paused one shows
  the bytes kept with Resume (and a discard button), and a download
  waiting to retry reads "Connection lost, trying again…".
- **Logs** (`[transcription]`): settings load/save time, directory scan
  (time, installed and partial sizes), download start with bytes on disk,
  headers latency and resume offset, every 10 %, each failed attempt with
  its reason and retry delay, give-up with bytes kept, total time and
  MB/s of the last attempt, cancel time, delete time and bytes freed.

## Transcribe action (phase 2)

A clip's ⋮ menu has **Transcribe**, with the model and language on its
second line. The work runs in the app-wide queue, the bubble shows its
progress, and the text goes into the clip's description.

| File | Role |
|------|------|
| `transcription/wav_convert.dart`, `wav_resampler.dart` | WAV (PCM 8/16/24/32, float 32/64, extensible, any channels) to 16 kHz mono PCM16 in an isolate, streamed in blocks. Windowed-sinc filter, cutoff at 90 % of the lower Nyquist, 256 precomputed phases. |
| `transcription/clip_preparation.dart` | The clip copied into a temp work folder: converted when WAV; another format is decoded to WAV by the system (`transcription/system_audio_decoder.dart`: MediaCodec in `AudioDecoder.kt` on Android, AVFoundation in `packages/niman_apple` on macOS and iOS) and then converted; on Linux and Windows refused. |
| `transcription/speech_transcriber.dart` | `SpeechTranscriber` seam, answering a `TranscriptResult` (the text, and the segments when the engine gave them); `WhisperTranscriber` (keeps the model loaded, asks for segments, suppresses non-speech tokens, turns the package's `null` into an error); `cleanTranscript` drops `[...]` markers and joins segments. |
| `ui/kinds/audio_transcript_note.dart` | Save the transcript as a note (#1477): `AudioTranscriptNoteFlow` writes `<audio note> - Transcript.md` beside the audio note (clip embed, then the description's lines), asks before replacing one that exists (`TranscriptNotes`, the seam; `LibraryTranscriptNotes` over the library's operations), and adds a link to it to the clip's description once. A copy, not synced. |
| `transcription/timed_transcript.dart` | The times of the segments (#1477): `timedTranscript` writes one line a segment, a blank line apart (the description is a block quote of a Markdown note: lines one under the other would be one paragraph to the read view, an export or another editor; `AudioDescription` skips the blank ones, and notes kept without them still read), `[m:ss] text` (`[h:mm:ss]` from the first hour), each cleaned as `cleanTranscript` does; `parseTranscriptLine` reads a line back and `transcriptLineAt` finds the one a clip is playing. The queue writes the timed lines when there are segments, else the one paragraph. |
| `ui/kinds/audio_description.dart` | The description of a clip: a line with a time is a tap to `AudioPlayback.playFrom` (start or resume, then seek) and is marked while the clip is at it; other text is drawn as it was. |
| `transcription/transcription_job.dart`, `transcription_queue.dart` | `TranscriptionQueue` behind `transcriptionQueueProvider`: one job at a time, jobs wait for a downloading model, a cancelled running job's result is discarded, the model is released when the queue empties, finished jobs wait until their note takes them. |
| `ui/kinds/audio_clip_menu.dart` | The clip menu, split out of the bubble, with the Transcribe item. |
| `ui/kinds/audio_transcription_strip.dart` | The strip under the player: downloading model %, queued, preparing, transcribing % (with Cancel). |
| `ui/kinds/audio_transcription_flow.dart` | Per open note: picks the model (sheet the first time), queues the clip, builds the strips, writes results with a snackbar and Undo. |
| `ui/transcription/model_picker_sheet.dart` | First-time sheet: models with size and trade-off (base recommended), language, "Download and transcribe". |

- **Where the text goes** (`ui/kinds/audio_transcript_placement.dart`):
  an empty description is filled. Over an existing one a dialog asks,
  before the job is queued, **Replace** or **Add below** (Cancel queues
  nothing); the choice and the description at that moment travel with
  the job. Replace only replaces that same description: if it was edited
  while the job ran, the transcript goes below it instead, so no
  hand-written text is lost. Add below leaves the text, a `> ` blank line,
  then the transcript. Undo restores the previous description only while
  the description is still what was written. The clip is found again by
  its embed target, so other edits made meanwhile are kept; if the clip
  is gone the text is dropped (logged).
- **Renamed or deleted clips:** renaming a clip in the note moves its job
  to the new target and file; deleting it cancels the job.
- **Progress** (`transcription/transcription_progress.dart`): whisper
  reports 2–3 steps, so the strip blends them with an estimate (clip
  length × the last real-time factor of that model; 0.15 desktop, 0.6
  phone before the first job), capped at 95 %.
- **Note closed mid-job** (`transcription/open_audio_notes.dart`,
  `ui/kinds/audio_transcript_writer.dart`): an audio note view marks its
  note open while mounted. A finished job whose note is not open is
  written straight into the file by `AudioTranscriptWriter` (started by
  the shell), through `NoteOperations.readNote`/`saveNote` — the same
  save path as the editor, with its history snapshot and index update —
  using the same placement rules, without an Undo. A result that waited
  for a view is written as soon as the view closes; a note reopened while
  the file was being read gets its job back for the view to apply. Notes
  outside the open library keep their result in memory. The shell also
  marks its selected note open, in whatever editor shows it: in the raw
  editor there is no audio view to apply the text, and writing the file
  under the editor's buffer would let its next autosave undo it, so the
  result waits until the note is left.
- **No `ProviderScope`** (widget tests that build the note directly): the
  action is hidden.
- **Logs** (`[transcription]`): queued job and queue length; conversion
  (input format, bytes, read / filter / write / total ms, audio length);
  whisper wall time, real-time factor, estimate, progress steps, raw and
  kept characters; cancellations; failures with reason; text written
  (chars, replaced or appended, whether edits made meanwhile were kept,
  ms) or dropped; text written into a closed note (file, ms) or handed
  back to a reopened view; clip renames followed; undo; model release
  time.

### Real engine check (Windows, base, 2026-09-15)

The 30 s Italian clip as the app records it (44.1 kHz stereo) through
`convertWavForWhisper`: conversion 120 ms (filter 98 ms), whisper 2.4 s
warm, transcript as accurate as the native 16 kHz file.

## Phase 0 spike (2026-09-15)

Harness: [`tool/whisper_spike.dart`](../../tool/whisper_spike.dart). It
logs every step under `[whisper-spike]`: model download, the package's
audio conversion, a cold and a warm transcription (load time =
cold − warm), progress callbacks, real-time factor, resident memory.

```
# Desktop, unattended (exits when done)
flutter run -d windows --profile -t tool/whisper_spike.dart \
  --dart-define=SPIKE_AUDIO=<clip.wav> \
  --dart-define=SPIKE_MODELS=tiny,base --dart-define=SPIKE_LANG=it

# Phone: record (the app's RecordConfig) or pick a file, then "Avvia";
# "Copia log" copies the log
flutter run --profile -t tool/whisper_spike.dart
```

### Windows x64 (12 threads), 30 s Italian speech, 16 kHz mono WAV

| Model | Download | Cold | Warm | RTF (warm) | RSS added | Quality |
|-------|----------|------|------|------------|-----------|---------|
| tiny (74 MB) | 5.2 s | 1177 ms | 970 ms | 0.03 | ~160 MB | Misspellings ("jovedi", "paneli", "fature") |
| base (141 MB) | 8.9 s | 2492 ms | 2408 ms | 0.08 | ~300 MB | One merged word ("martediale"), otherwise exact |

Model load is 80–200 ms here once the file is in the OS cache; it is
part of the cold figure. `releaseModel` takes 20–35 ms and returns the
memory.

### Build impact

| Target | Before | After | Delta |
|--------|--------|-------|-------|
| Windows release dir | 43.7 MB | 45.1 MB | +1.4 MB (`whisper_ggml.dll` 1.3 MB) |
| Android release APK (universal) | 86.7 MB | 151.5 MB | +64.8 MB |
| Linux | — | _not built yet_ | — |

Native libraries per ABI in the APK (compressed):

| ABI | Before | After | whisper.cpp | FFmpeg (ffmpeg_kit) |
|-----|--------|-------|-------------|---------------------|
| arm64-v8a | 28.2 MB | 45.1 MB | 2.8 MB | ~14 MB |
| armeabi-v7a | 26.2 MB | 55.2 MB | 2.0 MB | ~27 MB (plain + NEON copies) |
| x86_64 | 29.6 MB | 48.0 MB | 2.9 MB | ~15 MB |

whisper.cpp itself is cheap; almost all of the growth is the FFmpeg that
`whisper_ggml` pulls in through `ffmpeg_kit_flutter_new_min`. Our flow
converts WAV clips in Dart, so FFmpeg is only useful for non-WAV
imports on Android. The package calls `FFmpegKit.execute` on every
Android transcription, so its libraries cannot simply be stripped from
the APK.

**Decision:** ship 64-bit only. `android/app/build.gradle.kts` excludes
`armeabi-v7a` at packaging (`ndk.abiFilters` is overridden by the
Flutter Gradle plugin). Release APK with whisper_ggml: **96.1 MB**
(+9.4 MB over the 86.7 MB universal APK without it). Switching recording
to 16 kHz mono is tracked separately in
[#87](https://github.com/Nihmar/Niman/issues/87).

**Since (2027-01-01): no FFmpeg on Android either.** It was 14.9 MB of the
APK, run only for clips that are not WAV, and the 2.1.0 build the app pinned
held FFmpeg 7.1.1, open to CVE-2026-8461. `whisper_ggml` 2.14 hands a 16 kHz
PCM16 WAV straight to whisper, which is what the app always prepares, so:

- `AudioDecoder.kt` decodes other formats with `MediaExtractor` and
  `MediaCodec`, behind the `niman/audio` channel the Apple platforms already
  answered. Every extension the audio note takes (`audioExtensions`) is a
  format Android documents as supported. A file the system cannot read fails
  with its reason in the clip's strip, where FFmpeg might have read it.
- `packages/ffmpeg_kit_flutter_new_min` is three files with the names
  `whisper_ggml` imports and no FFmpeg (see its README).
- The decoded WAV keeps the source's rate and channels, so a clip needs room
  in the temp folder while it is prepared: about 10 MB a minute at 44.1 kHz
  stereo.

The beta APK went from 95.1 to 78.5 MB with it and with the desktop tray's
library left out (1.7 MB). The tables above and the findings below are the
ones of the first version.

### Findings that shape the implementation

- **Input must be 16 kHz mono/stereo PCM16 WAV.** The native side
  rejects anything else ("WAV file must be 16 kHz"). The app records
  with the `record` defaults (44.1 kHz), so every clip needs a
  conversion first. Before transcribing, the package tries ffmpeg
  (`ffmpeg_kit` on Android, `ffmpeg` from PATH on Linux and Windows) and
  silently passes the file through when that fails. On macOS and iOS
  there is no FFmpeg: the app overrides `ffmpeg_kit_flutter_new_min` with
  an Android-only copy (`packages/ffmpeg_kit_flutter_new_min/README.md`)
  whose run fails at once there, so the package reads the WAV the app
  already prepared.
- **The package converts next to the input.** It writes
  `<audio>.wav` beside the source file, which would land inside the
  library. Always hand it a temp copy.
- **Errors are swallowed.** `WhisperController.transcribe` returns
  `null` and only `debugPrint`s the reason; a bad WAV still loads the
  model first (+140 MB RSS, then nothing). Validate the format before
  calling.
- **Model location is fixed:** `<app support dir>/ggml-<name>.bin`
  (`%APPDATA%\dev.niman\niman` on Windows). `transcribe` takes the
  `WhisperModel` enum, not a path, so our downloader must write there.
  `downloadModel` buffers the whole file in memory and has no progress,
  so we stream our own download (`.part` + rename). Hugging Face
  redirects once; `HttpClient` follows it, `contentLength` is set.
- **Progress is coarse:** 2–3 `onProgress` callbacks per 30 s clip.
  The UI should estimate from clip length × measured RTF.
- **No cancellation.** No abort callback is wired in the native request;
  "Cancel" can only discard the result.
- **Android build needs two Gradle fixes** (in `android/`): NDK
  29.0.13113456 (the plugin's version) and compiling the `whisper_ggml`
  module against the app's `compileSdk`, because
  `ffmpeg_kit_flutter_new_min` requires compileSdk 35+ and the plugin
  pins 34.
- **`ffmpeg_kit_flutter_new_min` applies the Kotlin Gradle Plugin**,
  joining `flutter_timezone` and `home_widget` in Flutter's "future
  versions will fail to build" warning.
- **Desktop x64 builds target AVX2** (`WHISPER_GGML_AVX2`, on by
  default).

### Still to measure

- Timings and memory on a mid-range Android phone (tiny/base/small).
- Linux x64 build and run.
