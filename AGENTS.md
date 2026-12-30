# AGENTS.md
Niman: Flutter Markdown notes (Android + Linux + Windows; macOS and iOS in preview).
Pending work is tracked in [GitHub Issues](https://github.com/Nihmar/Niman/issues).

## Language
- Everything in the repo is written in English: code, comments, docs, commits — regardless of conversation language.

## Env
- Flutter on PATH (currently 3.47.2 stable).
  - Linux fallback: `export PATH="$PATH:~/develop/flutter/bin"` (`scripts/niman.sh` does this itself).
  - Android SDK (Linux): `~/Android/Sdk` via gitignored `android/local.properties` (never commit).
- macOS/iOS (a Mac with Xcode only): `./scripts/niman.sh macos [beta]` / `ios [beta]`; details in `docs/dev/building.md`.
- Repo-root `niman-release.apk` / `niman-linux-x64.tar.gz` are gitignored artifacts, not sources.

## Commits
- One logical change per commit; never bundle unrelated changes.
- **Pull requests target `main` only**: a PR merges a branch into `main`,
  never into another branch. Stacked PRs merged into their bases left
  #661–#665 off `main` until #677 brought them in. Work in several steps
  stays on one branch — commit and push each step there — and goes into
  `main` with one PR.
- **No co-authoring signatures**: a commit message carries no `Co-authored-by:`
  trailer — not a tool's, not another agent's. The history has none, and none
  is to be added.
- **Build the beta (testing) flavor by default** — `./scripts/niman.sh apk beta` /
  `./scripts/niman.sh linux beta`, `scripts\niman.bat apk beta` /
  `scripts\niman.bat windows beta`. It carries its own application ID /
  support folder and never disturbs the installed release. Build the
  **official** artifacts only when explicitly asked.
- After each commit, **on a Linux host only**, rebuild and report **outcome + artifact path** only (no raw logs): `./scripts/niman.sh apk beta` / `./scripts/niman.sh linux beta`.
- On a Windows host, do **not** rebuild after commits: builds are far too slow there. Build (`scripts\niman.bat apk beta` / `scripts\niman.bat windows beta`) only when explicitly asked.
- An APK build that fails with `package dev.flutter.plugins.integration_test does not exist` is a stale plugin registrant, not a code fault: `flutter pub get` writes `android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java` with every plugin, and only `flutter build --release` rewrites it without the dev dependencies. Delete that file (gitignored, regenerated), `flutter pub get`, build again.

## Verify
- **Before analyze and tests**, run `dart fix --apply` then
  `dart format lib test tool` (both idempotent); CI gates the result with
  `dart format --output=none --set-exit-if-changed lib test tool`, so drift
  fails the job.
- CI (`.github/workflows/check.yml`) runs that gate + analyze + the
  integration files on every PR, and, in four parallel jobs that share out the
  test files (`scripts/ci-tests.sh`), the whole of `flutter test`. Those
  install `hunspell`, `hunspell-en-us`
  and `hunspell-it` so the live cases of `test/unit/spell_check_test.dart` check
  real words there instead of skipping, and `tesseract-ocr` + `tesseract-ocr-eng`
  for the live case of `test/unit/ocr_engine_test.dart` (`NIMAN_OCR_ENGINE=<path>`
  runs it against a build of `scripts/ocr-engine.sh` instead). Another job,
  in parallel, runs the Android app module's Kotlin unit tests
  (`android/app/src/test`) on the JVM: `flutter build apk --config-only`,
  then `cd android && ./gradlew :app:testBetaDebugUnitTest` (#813) and the
  Android API-level lint, `./gradlew :app:lintBetaDebug`. Another,
  on `macos-26`, runs the tests a Mac can answer differently (below; the live
  OCR case against the bundled engine it builds), a debug build of the beta
  app, and `app_boot` and `sync_e2e` (`-d macos`). The last, on `macos-26` too,
  builds the iOS beta app for a device unsigned and runs `app_boot` and
  `sync_e2e` in an iPhone simulator (`scripts/ios-sim-test.sh`). A push to a PR
  cancels the run of the commit before it. Run checks
  locally too:
  - Linux: `./scripts/niman.sh check` (logs: `/tmp/niman/niman-check.log`),
    plus `./scripts/niman.sh integration` for `integration_test/`
  - Windows: `scripts\niman.bat check` (logs: `%TEMP%\niman\`),
    plus `scripts\niman.bat integration` for the headless files there
- **The whole suite runs here once, when the work is finished.** After it, a fix —
  for a test it failed, a review, a merge of `main` — is checked with analyze and
  the tests of what the fix touched, not with the whole suite again: that is
  the PR's CI's to run, and running it twice only wears this computer.
- **The whole suite also runs on a Mac, in three parts at once, on every PR**
  (`.github/workflows/mac-suite.yml`), not on a release tag: a release waits
  on the platform builds and publishes what the PRs passed. A PR's Mac job in
  `check.yml` runs the files that name macOS or Apple, or read
  `Platform.operatingSystem`, and the ones with a line `// On a Mac: <why>`
  before the imports, with the live OCR case against the engine it builds,
  and builds and runs the integration files; the three shards run the whole
  of `flutter test`. Give that line to a test of real file system, watcher or
  native-library behaviour.
- **The sync server** is Go, in `server/` (`docs/dev/building.md`): `cd server && go vet ./... && go test ./...`,
  and `gofmt`; a job of `check.yml` runs them, builds the programs and the image.
  A change to what app and server say to each other changes both in one PR, and
  `server/testdata/` with them.
- **Every isolate starts with `runApart` or `inApart`** (`core/run_apart.dart`), never `Isolate.run`,
  `Isolate.spawn` or `compute` alone: without it an encrypted library is not there
  for it. `test/unit/sealed_files_test.dart` looks.
- A second workflow (`.github/workflows/site.yml`) builds the documentation
  site on every PR, with the deploy's own Jekyll steps and read-only (issue
  #470): a change to `_config.yml`, `_layouts/`, `_includes/`, `assets/css/` or
  a page has to pass it, and there is no Ruby here to try it by hand.
- The suite is green on Linux, and on Windows too: the eighteen entries
  `scripts/known-failures.txt` used to carry were real bugs, fixed rather than
  tolerated (2026-09-10). What remains on Windows is five flakes — the same
  fault under full-suite load, a rename or a delete on a file another process
  still holds; they pass in isolation. Use `pwsh scripts/newfail.ps1` — it prints only failures not in `scripts/known-failures.txt`. Exit code 1 = something new broke. Options: optional path filter, `-Update` to rewrite the baseline.
- `flutter analyze --fatal-infos` (infos are fatal, and `flutter test` does not
  catch one in a file it merely compiles: re-run analyze after adding any file).
- `flutter test` runs `test/unit/`, `test/widget/` **and `test/perf/`** — which
  is why a perf file's bars are gated (see below). Single test: `flutter test test/unit/<f>.dart --plain-name "<name>"`.
- **Performance tests print; the absolutes do not gate.** `test/perf/` measures
  wall-clock, and a shared CI runner read 365 ms for the fixture this host reads
  at 168 **on the same commit** — a ceiling calibrated here fails there for the
  hardware, not for the code. So every run asserts a backstop, and the design's
  ceiling is asserted by a run that asks for it:
  `NIMAN_PERF=1 flutter test test/perf/<file>.dart`. A new perf test follows that
  shape: print the number, say which bar it was held to, and put the absolute
  one behind `NIMAN_PERF`.
- `integration_test/` = E2E, not part of the default `flutter test` run,
  and it rots when nothing runs it (#241): CI runs `app_boot` headless and
  `sync_e2e` on `-d linux` under `xvfb-run`, the device the headless runner
  cannot give it; `template_backlink` is a repro harness that skips unless
  a library is seeded at `/tmp/niman/repro_lib`. Run all three via
  `integration` **only once a feature's implementation is finished** —
  never after intermediate commits of work in progress.
- **A new test goes in the file that covers its subject**, and a new file is for
  a new subject: in CI loading a test file costs more than running it, two
  thirds of the suite's time on a Mac. This is not a reason to mix subjects in
  one file.
- **New tests must be portable**: use `p.join` for paths (never literal `/`), no `chmod`.
- **No test depends on how fast the machine is**: the one that runs it may be
  loaded, and a CI runner is. A test waits for **what it needs to have
  happened** — a `Completer` the fake completes, a future, a condition looked
  at until it holds, under a generous ceiling that only says *it never came* —
  never for a fixed time (`Future.delayed`) or a fixed number of turns
  (`pumpEventQueue`) in the hope that real I/O, an isolate or a server is done
  by then. `pumpEventQueue` is enough only where everything is fakes or an
  in-memory database. Time the code itself waits is driven by a fake timer or
  clock. A duration is never asserted, outside `test/perf/` as above.

## Codegen
- Two drift DBs in `lib/src/db/`, `.g.dart` committed:
  - `AppDatabase` (`app_database.dart`): settings, long migration chain.
  - `IndexDatabase` (`index_database.dart`): one per library, no migration chain — a schema bump drops every table and rescans, so deleting the file rebuilds it too.
- After schema/DAO changes: `dart run build_runner build`.

## Output discipline
- Never dump large output into context. Redirect to scratch dir (`/tmp/niman` on Linux, `%TEMP%\niman` on Windows), then read selectively.
- Never `cat` whole large files. Use `grep -n` / `sed -n`.
- Paste log lines only on failure, only the relevant ones.

## Design rules
- **Disk is source of truth**: one note = one `.md`. SQLite is a rebuildable index — store nothing that can't be reconstructed from disk.
- **Android storage**: plain `dart:io` (needs `MANAGE_EXTERNAL_STORAGE`, gated by `core/storage_access.dart`). SAF tree grants are not a substitute — they only open `content://`, never the filesystem.
- **Notification icon pinning**: R8 strips the reminder icon unless pinned via `tools:keep` in `android/app/src/main/res/raw/dev_niman_niman_keep.xml`. Update the keep file when renaming the drawable.
- **Scale**: 1M notes + novel-length files. No O(n) full scans on hot paths; FTS5 for search; tree rows materialized.
- **No disk I/O on UI isolate**: use `Isolate.run` (every `listSync`/`statSync` is a FUSE round trip on Android). Drift writes stay on main.
- **Vocabulary**: Library, note, folder, tag, template, wikilink, trash, history. Not vault/canvas/daily note/backlinks.
  A *dictionary* is a pack of meanings (`lib/src/dictionary/`); the *personal dictionary* is the spelling's words (*Add to dictionary*).
- **Every platform ships every feature**: a feature lands on Android, Linux, Windows, macOS and iOS in the same round — no platform is left behind, forgotten or quietly skipped. macOS and iOS are the most neglected platforms, because developing and testing on them is the hardest, so they may lag behind; a gap there is still stated in the issue and in `docs/user/platforms.md`, as for any platform. Same capability, not the same UI: the shape adapts to the surface (desktop tabs are an open-notes switcher on a phone) while the model underneath stays one. A platform that genuinely cannot have it says so in the issue and in `docs/user/platforms.md` — as a decision, not an omission.
- **Interface**: icons are outline — a filled one says a state is on (selected tab, pinned note, current library). A control that shows in only some states keeps its place: disable it, or put it on the side the row grows from, so nothing on screen moves under a thumb already on it.
- **Layout**: `lib/src/<module>/` — activity, annotations, calendar, capture, convert, core, db, diagrams, dictionary, diff, editor, epub, export, flashcards, frontmatter, history, holidays, home, import, journal, kanban, library, links, lint, markdown, ocr, opds, preview, reading, rename, search, shelf, spellcheck, sync, templates, todo, transcription, ui, update, widget, workspace.
- **No god classes**: one class per file, split at ~300 lines or when responsibilities mix.
  - **The gate**: `test/unit/source_file_size_test.dart` fails a file in `lib/`
    over 600 code lines (blank and comment-only lines do not count). The files
    already over it are listed at their size and cannot grow: a change that
    would add to one moves a piece out first, and a split lowers its number in
    the same commit (#100). `shell.dart` grew from 1371 to 4491 code lines in
    seven weeks under the ~300 rule alone.
  - **A feature does not land in the shell or the note view**: its commands,
    panes, dialogs and flows go in a collaborator of their own
    (`ui/shell_<feature>.dart`, `ui/note_<feature>.dart`) from its first
    commit, taking explicit arguments rather than reaching into the `State`;
    `shell.dart` and `note_view.dart` only wire them in.

## Documentation
- When a feature is added, modified, or removed, update the corresponding documentation in `docs/` in the same PR.

## Release
- CI builds **only from version tags** (`vX.Y.Z`, no suffixes); the two other tags are `ocr-engine-N`, which makes `.github/workflows/ocr-engine.yml` build the OCR engine as a prerelease, pinned in `lib/src/ocr/ocr_engine_build.dart`, and `dictionary-pack-N`, which makes `.github/workflows/dictionary-pack.yml` build the dictionary packs from wiktextract's dumps and publish them as a prerelease, pinned in `lib/src/dictionary/dictionary_catalog.dart` (generated by `tool/dictionary_catalog.dart`, committed with the app release that uses it).
- Update `CHANGELOG.md` at every release: a new `## [X.Y.Z] - YYYY-MM-DD` section describing the tagged version. It ships as an asset and feeds the in-app changelog (launch dialog after an update, Settings → Help and info).
- Cut a release: bump `version:` in `pubspec.yaml`, commit both with the changelog, `git tag vX.Y.Z`, `git push origin vX.Y.Z`.
- Workflow: `.github/workflows/release.yml`. Artifacts: Android `.apk`; Linux `.tar.gz` + `.AppImage` + `.pkg.tar.zst`; Windows `.exe` (Inno Setup) + `.zip`; macOS `.dmg` + `.zip` (preview, ad-hoc signed); the sync server for Linux, Windows and macOS, and its image on ghcr.io. iOS is built by CI but not released.
- Android APK is signed with the release key from the Actions secrets
  (`ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`,
  `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`). Without them the build
  falls back to the debug key, which changes per run — that is what made
  every release up to v0.0.7 refuse to update over the last one (#160).
  The names are the repository's own: #449 read a documented
  `ANDROID_KEYSTORE_PASSWORD` no secret carried, and the v0.1.4 release
  failed at signing with an empty password.
- Bump the `+N` build number on every tag, including a re-cut of an
  existing version: it is the Android `versionCode`, and the installer
  rejects a package that does not raise it.
- To re-run: delete the tag locally and remotely, fix, tag again.
