# Changelog

Every notable change, by version. Follows [Keep a Changelog](https://keepachangelog.com/) and
[Semantic Versioning](https://semver.org/). See the versioning rule in [CLAUDE.md](CLAUDE.md).

## [Unreleased]

### Added

- Bambu Lab printer quick start guides and manuals, and a link to the Bambu Lab wiki, kept in `docs/bambulab/` as reference.
- Beside the per-colour plates, an `all.3mf` holds every plate together, side by side, each in its own colour.

### Changed

- The setup screen offers the equivalent command line as a "Copy command" button beside Start instead of a line docked under the window, and keeps the options visible at 1280 x 720.

### Fixed

- The `Lego2STL.json` process preset now imports in Bambu Studio instead of failing with "There are 0 configs imported".
- The printing notes name every setting as Bambu Studio shows it, in English or Italian to match the run, under the process or filament page where it lives.
- Continuing a run past parts with no shape in the library no longer asks about them again and again: "Continue without these parts" finishes the run without them, as the new `--skip-missing-shapes` option does from the command line (#11).
- The macOS package starts on Apple silicon Macs instead of crashing at launch with "The assembly architecture is not compatible with the current process architecture" (#15).
- `all.3mf` now opens in Bambu Studio as a project with each colour on a plate of its own, instead of every part in one row with no plates; the new `--project-format` option (Settings: "Project format") writes it for OrcaSlicer, or as a plain 3MF for any other slicer (#12).

## [0.2.0] - 2026-09-02

### Added

- Android and iOS applications, built on the same window and view models as desktop.
- CI packages the Android APK and an iOS simulator build, smoke-tests both on a booted
  emulator and simulator, and includes both as downloadable release assets - the iOS one
  unsigned and simulator-only, since there is no Apple Developer Program membership yet.
- The package version is now read from `Lego2STL.Core`'s `<Version>` element instead of being
  passed in as a tag or a workflow input.
- CI also runs on every push or merge to `main`, not only on a version tag or a manual run.

### Changed

- A run's folder lives in the app's own storage rather than beside the input document, on
  platforms where a picked document has no folder to sit beside.
- Results leave a phone through the OS share sheet.
- A phone downloads only the LDraw geometry its own parts list needs, never the whole library.
- Every CI run that reaches the release step now tags the commit `vX.Y.Z`, from
  `Lego2STL.Core`'s own `<Version>`, and publishes a GitHub release from it - not only a run
  triggered by a hand-pushed tag. A version that was already released fails CI immediately
  instead of building a second time under the same tag. A release now also waits on the
  Android and iOS smoke tests passing, not just on the desktop packages being built.

### Fixed

- The Android smoke test in CI now runs on a Linux runner with KVM acceleration properly
  enabled; no macOS runner GitHub currently offers can actually boot the emulator, and without
  granting the runner's own user access to KVM it silently fell back to unaccelerated software
  emulation instead. The Android and iOS smoke tests are now separate CI jobs, each installing
  only the workload it needs, and each fails within 20 minutes instead of running for hours if
  it genuinely hangs.
- The iOS smoke test in CI no longer fails to boot a simulator when the runner's Xcode doesn't
  happen to have a device provisioned under the exact name it was looking for.
- The iOS smoke test in CI no longer keeps running for the rest of its 20-minute timeout after
  the app has already printed success.
- The Android smoke test in CI no longer fails to launch the app it just built, on a fresh
  emulator with nothing else installed on it.
- The version-lookup step in CI no longer fails with "Permission denied".
- The Windows test step in CI no longer fails to build; it now runs only the two real test
  projects instead of the whole solution.
- A saved tolerance set in the window's settings screen no longer leaks into other tests run in
  the same job, which used to make the Windows test step fail intermittently.
- Choosing Italian in the window and leaving it, in a test, no longer leaves the window's saved
  language stuck in Italian for tests that open a fresh window afterwards.
- The Android build and packaging steps in CI no longer fail with a missing `System.Runtime`
  assembly.
- The iOS simulator build steps in CI no longer refuse to run without trimming enabled.
- The Linux and macOS packaging steps in CI no longer fail with "Permission denied".
- The iOS build steps in CI no longer fail over an Xcode version newer than the .NET for iOS
  workload supports.
- The iOS simulator build steps in CI no longer hang for over an hour: they now build with
  the interpreter, which a simulator supports directly, instead of the ahead-of-time compiler a
  real device needs.
- The macOS packaging step no longer refuses to fuse the universal binary over files that
  differ between the two publishes for reasons other than architecture. **Known limitation:**
  the Intel copy of each such file is kept as-is, unverified so far on real Apple silicon
  hardware — see `README-GAPS.md`.
- The Android emulator step in CI gets more time to boot before giving up.

## [0.1.0] - 2026-08-23

### Added

- Initial desktop window and command line: extract a catalogue from a document, build a parts
  list or a set number into printable plates, calibrate a printer's clearance, and browse the
  colour cross-reference across BrickLink, LEGO, Rebrickable and LDraw.
- Windows, Linux and macOS packaging, with self-contained installers that fetch .NET 10 only
  when the machine has none.
