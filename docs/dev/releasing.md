# Release process

CI builds **only from version tags** (`vX.Y.Z`, no suffixes).
Workflow: `.github/workflows/release.yml`. The one other workflow a tag
starts is `.github/workflows/ocr-engine.yml`: a tag `ocr-engine-N` builds the
OCR engine for every target and publishes it as a **prerelease** (the updater
asks `/releases/latest`, which never answers with one, and `release.yml` runs
on `v*` tags only). The app pins each file's URL, size and SHA-256 in
`lib/src/ocr/ocr_engine_build.dart`, so a new engine is a new tag and an app
release that points at it.

## Cutting a release

1. Add the release's entries to `CHANGELOG.md` under a new
   `## [X.Y.Z] - YYYY-MM-DD` heading, starting the section with its
   headline on a line of its own (see [The release title](#the-release-title)),
   bump `version:` in `pubspec.yaml`, and raise the `+N` build number on the
   same line (`0.0.9+6`). The `+N` is Android's `versionCode`: the installer
   refuses a package that does not raise it, so it goes up on every tag,
   including a re-cut of a version already released. Commit the two
   together. The changelog ships inside the build and feeds the in-app
   changelog (the launch dialog after an update and the screen under
   Settings → Help and info), so it must describe the version the tag is about,
   not the next one.
2. Tag: `git tag vX.Y.Z`.
3. Push: `git push origin vX.Y.Z`.

The workflow builds all platforms on the tag and, when all of them are
built, publishes artifacts on the tag's GitHub Release page. The whole suite
on a Mac runs on pull requests (`.github/workflows/mac-suite.yml`), not on
the release tag, so a release waits only on the platform builds. `check` runs
on pull requests alone too, so the release's commit does not start it. A
failure that is not the code's — a runner that never came, a build that timed
out — needs no new tag: *Re-run failed jobs* on the run. To re-run from a fix:
delete the tag locally and remotely, fix, tag again.

### The release title

The GitHub Release takes its title from the changelog. The first line of
the version's section that is neither a `###` heading nor a bullet is the
title: write it as a short headline, one line, before the sections.
Surrounding `**`/`_` are stripped, so it may be bold.

```markdown
## [0.0.9] - 2026-09-25

Books, a theme of your own, and one Markdown surface.

### Added
- …
```

A section without such a line falls back to `Niman <version>`. The tag
stays `vX.Y.Z`; only the release's displayed name changes, and it can be
corrected after the fact with `gh release edit` without re-tagging.

## Artifacts

| Platform | Files |
|----------|-------|
| Android | `.apk` (the official build; **the release pipeline never builds the testing flavor** — see below) |
| Linux | `.tar.gz`, `.AppImage`, `.pkg.tar.zst` (Arch) |
| Windows | Inno Setup installer (`.exe`), portable `.zip` |
| Sync server | `niman-server-<V>-<system>-<processor>` for Linux, Windows and macOS (`scripts/server-build.sh`), and the image `ghcr.io/nihmar/niman-server`, tagged `<V>` and `latest` |
| macOS | `niman-<V>-macos.dmg` and `niman-<V>-macos.zip` (preview; the `.zip` keeps the bundle's symlinks and signature) |

The image needs its package made public once, on GitHub, after the first release
that pushes it: until then only the repository's owner can pull it.

iOS is not built by the release: CI builds and tests it (`check.yml`), but
it has no artifact until the app can be signed for a device and TestFlight.

See `packaging/` for AppImage, Arch pkg, and Inno Setup details.

**No testing APK in a release, ever.** The in-app update downloads the
release's `.apk` (issue #81), and GitHub lists assets in name order:
`niman-<V>-android-testing.apk` sorts before `niman-<V>-android.apk`, so
a page carrying both handed the updater the testing app — a different
application ID, installed *beside* the one that asked (0.0.10, fixed in
0.1.0). The release pipeline therefore builds the official flavor and
nothing else; the testing flavor is a **local** build
(`./scripts/niman.sh apk beta`, `scripts\niman.bat apk beta`), which is
what it is for. `selectAndroidAsset` also refuses a `-testing` name, for
pages cut before this rule.

## Signing

- **Android:** signed with the release key, read from the Actions secrets
  `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`,
  `ANDROID_KEY_ALIAS` and `ANDROID_KEY_PASSWORD` (the workflow picks them
  up automatically; the names are the repository's own — a workflow that
  asks for a name no secret carries fails at signing with an empty
  password, as v0.1.4 did). Without them the build falls back to the
  debug key, which changes from run to run — Android then refuses to
  update over the last install, which is what happened to every release
  up to v0.0.7
  ([#160](https://github.com/Nihmar/Niman/issues/160)). Never ship a
  release from a debug-signed build.
- **Linux / Windows:** unsigned, as planned for v1.
- **macOS:** signed ad hoc, as a build with no Developer ID is: Gatekeeper
  asks for *Open Anyway* on the first launch. Developer ID signing and
  notarisation come with the Apple Developer Program's secrets.

## Testing build (Android)

Every Android build is also produced as a testing build: the release
pipeline plus the `beta` product flavor, whose separate application ID
(`dev.niman.niman.beta`) and launcher label ("Niman (Testing)") let it
install side by side with the official app. The testing build is
release-equivalent (same build type, signing, SDK, optimizations); its
update management is disabled in full — no Updates settings section,
no scheduler, no polling — since it is sideloaded and never on the
release channel. See [The two Android builds](building.md#the-two-android-builds-issue-106)
and, for the desktop, [The desktop testing build](building.md#the-desktop-testing-build)
in `docs/dev/building.md`.

## After each commit (local rebuild)

Rebuild the **beta** (testing) flavor and report outcome + artifact path
only (no raw logs). It installs beside the official app and never touches
the installed release; the official artifacts are built only when asked:

- Linux: `./scripts/niman.sh apk beta` / `./scripts/niman.sh linux beta`
- Windows: `scripts\niman.bat apk beta` / `scripts\niman.bat windows beta`

Repo-root `niman-release.apk` / `niman-linux-x64.tar.gz` are gitignored
build artifacts, not sources.
