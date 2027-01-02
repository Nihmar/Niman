# Building

## Prerequisites

- Flutter on PATH (currently 3.47.2 stable).
  - Linux fallback: `export PATH="$PATH:~/develop/flutter/bin"`
    (`scripts/niman.sh` does this itself).
- Android SDK (Linux): `~/Android/Sdk` via gitignored
  `android/local.properties` (never commit).
- First build needs network (the `sqlite3` package fetches a prebuilt
  native binary via Dart build hooks — required on Windows, which ships
  no `sqlite3.dll`).

- Android NDK 29.0.13113456 (required by `whisper_ggml`).
- A release APK is `arm64-v8a` only. `armeabi-v7a` is excluded at
  packaging for every build in `android/app/build.gradle.kts`, and
  `x86_64` for release builds (#1146): the plugins with prebuilt native
  libraries package every ABI they have, whatever `--target-platform`
  asks. A debug build keeps `x86_64`, so `flutter run` still installs on
  an emulator. The scripts and the release workflow pass
  `--target-platform android-arm64`, so no `x86_64` Dart snapshot is
  compiled only to be dropped.
- **Linux desktop build**: GTK 3 and the plugins' system libraries — the
  list CI installs, in `check.yml` and `release.yml` alike:

  ```
  sudo apt-get install -y clang cmake git ninja-build pkg-config \
    libgtk-3-dev liblzma-dev libstdc++-13-dev \
    libayatana-appindicator3-dev libsecret-1-dev libjsoncpp-dev \
    libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev
  ```

  Two more are for the checks rather than the build: `xvfb`, which gives
  the integration suite the display the GTK bundle needs on a headless
  host, and `hunspell` with `hunspell-en-us` and `hunspell-it`, without
  which the live cases of `test/unit/spell_check_test.dart` skip.
- **Windows desktop build**: Visual Studio with the *Desktop development
  with C++* workload. The installer additionally needs Inno Setup 6 —
  `choco install innosetup`, as `release.yml` does.
- **macOS and iOS builds**: a Mac with Xcode (the CI runners are
  `macos-26`; `xcodebuild` and `xcrun simctl` come with it), and `cmake` and
  `ninja` (`brew install cmake ninja`) for the OCR engine the app bundles.
  Neither builds on Linux or Windows.

## Helper scripts

Terse output; full logs in `/tmp/niman/niman-<cmd>.log`
(`%TEMP%\niman\` on Windows):

```
./scripts/niman.sh analyze   # flutter analyze --fatal-infos
./scripts/niman.sh test      # flutter test (unit, widget and perf)
./scripts/niman.sh check     # analyze + test; run before every commit
./scripts/niman.sh integration  # integration_test/; once a feature is finished (issue #241)
./scripts/niman.sh apk       # Android release APK
./scripts/niman.sh apk beta  # Android testing build (issue #106)
./scripts/niman.sh apk frames  # that build in profile mode, with the frame log (#1145)
./scripts/niman.sh linux     # Linux release bundle
./scripts/niman.sh linux beta  # Linux testing build (its own data folder)
./scripts/niman.sh macos [beta]  # macOS release build and its disk image, on a Mac
./scripts/niman.sh ios [beta]  # iOS release build, unsigned, on a Mac
scripts\niman.bat check      # Windows equivalent
scripts\niman.bat integration  # the headless integration_test/ files (sync_e2e needs Linux)
scripts\niman.bat apk beta   # Android testing build, from Windows
scripts\niman.bat windows    # Windows build (on a Windows host)
scripts\niman.bat windows beta  # Windows testing build (its own data folder)
```

Every build the scripts make carries the commit it was cut from
(`--dart-define=APP_COMMIT=<short hash>`, read by
`lib/src/core/build_identity.dart` into the header of an exported debug log,
#1135). A tree with uncommitted changes is not that commit, so the hash gets
a `-dirty` suffix (`6dad6c8d-dirty`) when `git status` reports anything,
untracked files included but for the agents' own `.claude/` folder: a beta
built from a worktree in the middle of an edit says so, and a log that
names a bare hash can be trusted to be that commit. Both scripts do it the
same way; the release workflow builds from a tag and passes the bare hash.

`check` (`.github/workflows/check.yml`) runs on every pull request, in
five kinds of job that run in parallel, and not again on `main` after the
merge. A push to a pull request cancels the run of the commit before it. The
first job, `check`, runs the formatting gate, analyze and the integration
files, so they cannot rot unnoticed again (issue #241). The WebDAV sync flow
needs a device (`flutter test -d linux`), which CI provides on a virtual
display.

The second, `suite`, is the whole of `flutter test`, in four parts at once:
`scripts/ci-tests.sh shard I N` lists the files of each. Files are shared
out, not cases as `flutter test --total-shards` does: loading a file takes
longer than running it, and that option loads every file in every part. CI
installs hunspell there so the live spell-check cases run instead of skipping
(issue #363).

The third, `android-unit`, is a workflow of its own that `check` calls
(`.github/workflows/android-unit.yml`). It runs the JVM unit tests of the
Android app module (`android/app/src/test`, e.g. `LaunchIntentTest`, `ShareCopyTest`):
`flutter build apk --config-only` writes the Gradle project
(`android/gradlew` and `android/local.properties` are not in the
repository), then `./gradlew :app:testBetaDebugUnitTest` compiles the
Kotlin and runs JUnit — no APK, no device (issue #813) — and
`./gradlew :app:lintBetaDebug` checks that every framework call in the
app's own Kotlin exists at `minSdk` (the `NewApi` and `InlinedApi` lint
checks only). Locally: the same commands, with `gradlew.bat` on Windows
and `JAVA_HOME` set (Android Studio's `jbr` will do).

That job keeps what Gradle downloads between runs, under a key made of
everything that decides the downloads: the Flutter version, the Android
plugins with the versions pub resolved, the Gradle files and
`android-unit.yml` itself, which names the tasks. On an exact match both tasks run with
`--offline`, so no repository is asked for anything. Gradle does not install
SDK packages offline either, so the cache carries the list of the ones its
run ended with, and the missing ones are installed first. Anything else
starts from the latest cache of the same Flutter, downloads what is missing
and saves a cache of its own. A run that fails while downloading saves what
it got too, as a `partial` cache: run the job again and it goes on from
there. If an offline run says `No cached version
available for offline mode`, something that decides the downloads is
missing from the key: add it there, do not drop `--offline`. Without the
flag Gradle asks again, after a day, for every file a repository once said
it does not have, and one `429 Too Many Requests` from Maven Central fails
the build.

A pull request can read the caches of its own runs and of `main`, not another
pull request's, and a release's tag can read `main`'s. So `main` runs that
workflow by itself, on Linux, only to keep a cache there: when a push changes
what decides the downloads (`pubspec.yaml` is one of those files, so a
release's commit starts it too), twice a week, and by hand (*Run workflow*).
When the cache is complete it stops after finding it. The release's Android
build starts from that cache and saves none.

The fourth, `macos` (on `macos-26`), builds the OCR engine the app bundles,
runs the tests a Mac can answer differently (the live OCR case against that
engine), builds the beta app in debug mode, and runs `app_boot` and
`sync_e2e` with `-d macos`. `scripts/ci-tests.sh mac` lists those tests: the
files that name macOS or Apple or read `Platform.operatingSystem`, and the
ones with a line `// On a Mac: <why>`.
The fifth, `ios`, builds the iOS beta app for a device, unsigned, and runs
`app_boot` and `sync_e2e` in an iPhone simulator through
`scripts/ios-sim-test.sh`.

The whole suite runs on a Mac in `mac-suite`
(`.github/workflows/mac-suite.yml`), in three parts at once on every pull
request and by hand (`gh workflow run mac-suite.yml`). It runs beside
`check.yml`'s Mac job, which runs the tests a Mac can answer differently
(with the live OCR case against the engine it builds), builds the beta app
and runs the integration files; the three shards run the whole of
`flutter test` there too, so a Mac answers for the entire suite before a
merge. A release tag does not call it: a release waits on the platform builds
and publishes what the pull requests passed.

## The Apple builds (macOS and iOS)

`./scripts/niman.sh macos [beta]` builds the Mac app in release mode and
wraps it in a disk image: the official build is `Niman.app` in
`build/macos/Build/Products/Release-official/` with
`build/macos/niman-<V>-macos.dmg`, and `beta` is "Niman (Testing)" (bundle
id `dev.niman.niman.beta`, its own Application Support folder, the
`APP_CHANNEL=testing` define). `./scripts/niman.sh ios [beta]` builds the
iPhone and iPad app with `flutter build ios --release --no-codesign` into
`build/ios/iphoneos/Runner.app`, unsigned: signing for a device and
TestFlight need the Apple Developer Program. Both need a Mac with Xcode.
Of the two only macOS is released ([releasing](releasing.md#artifacts)); iOS
is built and tested by CI alone.

Three more pieces belong to them:

- `scripts/ocr-engine.sh <target> <out dir>` builds the text recognition
  engine, one shared library holding Tesseract and Leptonica, for `linux-x64`,
  `android-arm64-v8a`, `android-x86_64`, `windows-x64`, `macos-universal`,
  `ios-arm64` and `ios-sim-arm64`. Linux, Android and Windows download it on
  demand from the `ocr-engine-N` release the app pins; a Mac's and an
  iPhone's is built by `niman.sh` (once, into `build/ocr-engine`) and
  bundled in the app, because the hardened runtime loads only a library
  signed with the app's own team and iOS loads no downloaded code.
- `scripts/ios-sim-test.sh <test file> <simulator udid> <log>` runs one
  integration file in an iPhone simulator and starts it again when the Flutter
  tool loses the app at launch (it waits for the VM service address with no
  limit of its own).
- `packages/niman_apple` is the plugin with Niman's native Swift for both
  platforms, one source in `darwin/`: audio decoding to WAV, the PDF export,
  the clipboard's HTML, the offscreen page reader of web capture, the
  home-screen widgets' files and taps, and on iOS the screen, quick actions,
  opened files, background time and the share extension's inbox. The design
  is in [apple-platforms.md](../records/apple-platforms.md).
- Two kinds of app extension are targets of the Xcode projects, embedded in
  the app (`Embed Foundation Extensions`, before the scripts that thin and
  bundle it): **`NimanWidgets`** (WidgetKit: Todos, Note, Study; iOS and
  macOS, its Swift in `apple/NimanWidgets/`, its Info.plist, entitlements and
  version file in `ios/NimanWidgets/` and `macos/NimanWidgets/`) and, on iOS,
  **`NimanShare`** (`ios/NimanShare/`). Each has the nine configurations of
  the app (`Debug`, `Release`, `Profile` and their `-official` / `-beta`
  variants) because `flutter build --flavor` names one; its bundle id is the
  app's with `.widgets` / `.share`; its version is the app's, through an
  `Extension.xcconfig` that includes only `Generated.xcconfig` (not Flutter's
  `Debug.xcconfig`, which would pull the app's CocoaPods into it). The
  **App Group** is `group.dev.niman.niman` (`.beta` for the beta) in the
  build setting `APP_GROUP_IDENTIFIER`, read by the entitlements and, as
  `NimanAppGroup`, by the Swift; `NIMAN_URL_SCHEME` (`niman`, `niman-beta`)
  is the scheme a widget's tap opens the app with. The iOS app carries the
  group in `Runner.entitlements`; the Mac's is not sandboxed and writes the
  group's folder by its path, and a copy under its Application Support
  folder, for an ad hoc build whose group may not resolve (see
  apple-platforms.md). **Nothing here has run on a device**: the CI
  builds both projects, and the iPhone simulator runs the app, which does not
  show a widget or a share sheet.

`site` (`.github/workflows/site.yml`) builds the documentation site on
every pull request with the deploy's own steps — the Jekyll build from
`pages.yml`, the step that hands Niman's `{{…}}` template syntax to
Liquid as raw blocks included. Publishing runs on `main` alone
(issue #441), so without it a layout, a Liquid tag or a `_config.yml` key
Jekyll refuses would surface when the site deploys, after the merge
(issue #470). It deploys nothing: `contents: read`, no artifact.

## The two Android builds (issue #106)

The app ships in two flavors of the `channel` dimension, so the
official app and the testing build install side by side on the same
device. Once a flavor dimension has a flavor, AGP drops the no-flavor
variant, so the official app is the explicit `official` flavor — no
application ID suffix, no per-flavor manifest, the ID stays
`dev.niman.niman`:

- `./scripts/niman.sh apk` (or `scripts\niman.bat apk` on a Windows
  host) builds the official APK:
  `flutter build apk --release --flavor official`, artifact
  `build/app/outputs/flutter-apk/app-official-release.apk`.
- `flutter run` on an Android device needs the flavor too:
  `flutter run --flavor official`.

`./scripts/niman.sh apk beta` (or `scripts\niman.bat apk beta` on a
Windows host) builds the testing build: the release pipeline plus
the `beta` product flavor.

- Application ID `dev.niman.niman.beta` (the flavor's
  `applicationIdSuffix` in `android/app/build.gradle.kts`), launcher
  label "Niman (Testing)" (per-flavor manifest
  `android/app/src/beta/AndroidManifest.xml`).
- Release-equivalent: same build type, signing, SDK, R8 and
  desugaring — only the ID and the label differ.
- The flavor passes `--dart-define=APP_CHANNEL=testing`; the Dart side
  (`lib/src/core/app_channel.dart`) hides the Updates settings section
  and never starts the update scheduler, whatever the stored
  auto-update toggle says. A build that forgets the define reads as
  `release` and keeps full update behavior.
- The two installs are fully independent by design: separate storage,
  separate SQLite indexes, separate `MANAGE_EXTERNAL_STORAGE` grant
  (the permission is per application ID, so grant it to the testing
  install too).
- AGP forbids flavor names starting with `test` (reserved for test
  variants), hence `beta`.

A local rebuild after a commit uses **`beta`** by default; the official
artifacts are built only when asked (see `AGENTS.md`).

`./scripts/niman.sh apk frames` (`scripts
iman.bat apk frames`) builds the
testing app for measuring frames on a device (#1145): the `beta` flavor in
**profile** mode, with `--dart-define=NIMAN_FRAMES=true`. That define turns
the frame instrumentation on, so an exported debug log splits each action's
frames into build and raster time and carries the app's memory (#1144);
[the desktop numbers](../records/desktop-performance.md) were taken the same
way. It installs beside the release, being the `beta` flavor, and its
artifact is `build/app/outputs/flutter-apk/app-beta-profile.apk`. Both
scripts refuse any other flavor word before the build starts, rather than
building the official APK for a typo.

Every build measures its own start, with no define and no cable: a few
seconds in, one `[start]` line of the debug log (`lib/src/core/start_log.dart`)
gives the time from `main` to the first frame, the slow frames and the moments
the app's thread was held, and on Android how long before `main` the process
and the activity began. The process may be much the older: a reminder or a
widget starts one with no screen. On Android the lines after it say why the
system ended the last three processes, how they stood and what they weighed
(`lib/src/core/exit_log.dart`): what to read when a phone closes Niman in the
background.

Every build also times what is done in it (`logFrames`, in
`lib/src/core/frame_log.dart`): switching places, opening and closing a note,
the search's results, the read pane, and every sheet, dialog, menu and page
(`lib/src/core/route_times.dart`, lines tagged `[ui]`). A line says how long
after the action its first frame was on screen, with what that frame took to
build and to raster, then how many frames followed in the first 600 ms, how
many took over 16 ms and the worst of them. A sheet or a dialog is named by its
key or its class, never by a text on it. The few menus Flutter anchors to
their button (`MenuAnchor`) are no route, and are not timed.

## The desktop testing build

On Windows and Linux both builds are one `niman` executable under one
product name, so without help they share one support folder — one
settings database, one set of indexes, one single-instance claim. A
testing build that migrated the database to a newer schema broke the
installed release, which took the version back down and left the next
migration to redo what was done (2026-09-22). So the testing build keeps
its own folder:

- `scripts\niman.bat windows beta` (`./scripts/niman.sh linux beta`)
  passes `--dart-define=APP_CHANNEL=testing`.
- `appSupportDirectory()` (`lib/src/core/app_channel.dart`) answers a
  sibling of the platform folder, `…\dev.niman\niman-testing` on
  Windows, for everything the app keeps: `niman.db`, `indexes/`, the log,
  the single-instance claim. Libraries have to be opened once again in
  the testing build; the notes themselves are the same files.
- The window and the tray say "Niman (testing)", and the two can run at
  the same time.
- The settings database refuses to be opened by a build older than the
  one that last migrated it, rather than let drift stamp it back down.

CI (`.github/workflows/release.yml`) builds the official APK from every
release tag and **never the testing flavor**: a release page holding both
APKs handed the in-app update the testing one (0.0.10; see
[releasing](releasing.md#artifacts)). Build it where it is wanted, with
`./scripts/niman.sh apk beta`.

## Checks before every commit

1. `dart fix --apply`, then `dart format lib test tool` (both idempotent);
   CI fails the job on drift (`dart format --output=none
   --set-exit-if-changed lib test tool`).
2. `./scripts/niman.sh check` (infos are fatal:
   `flutter analyze --fatal-infos`).
3. `flutter test` runs `test/unit/`, `test/widget/` and `test/perf/`; single test:
   `flutter test test/unit/<f>.dart --plain-name "<name>"`.
   `integration_test/` is E2E, not part of the default run: `app_boot` and
   `sync_e2e` run in CI too (`sync_e2e` on `-d linux`, under xvfb);
   `template_backlink` is a repro harness and skips unless a library is
   seeded at `/tmp/niman/repro_lib`. `./scripts/niman.sh
   integration` runs all three (issue #241), once a feature's implementation
   is finished — never after the intermediate commits of work in progress.
   Each file starts with `useOwnData()` (`integration_test/own_data.dart`):
   the app under test is the real one, and would open the settings of the
   Niman installed on the machine.
4. Windows note: the suite is green on Windows too (since 2026-09-10;
   the entries `scripts/known-failures.txt` used to carry were real bugs,
   fixed). What remains is five flakes — the same fault under full-suite
   load, a rename or a delete on a file another process still holds — which
   pass in isolation and are listed there. Use `pwsh scripts/newfail.ps1` —
   it prints only failures not in `scripts/known-failures.txt` (exit 1 =
   something new broke; `-Update` rewrites the baseline).

## Codegen

Two drift databases in `lib/src/db/`, `.g.dart` committed:

- `AppDatabase` (`app_database.dart`): settings, long migration chain.
- `IndexDatabase` (`index_database.dart`): one per library, no migration
  chain — a schema bump drops every table and rescans, so deleting the file
  rebuilds it too.

After schema/DAO changes: `dart run build_runner build`.
