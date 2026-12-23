# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [979df8a] - 2026-12-23 21:10:06 IST

- **Progression**: `58d34b8` --> `b126e88` --> `979df8a`
- **Old Commit Hash**: `58d34b8` (changelog commit: `b126e88`)
- **New Commit Hash**: `979df8a`
- **Timestamp (IST)**: `2026-12-23 21:10:06 IST`
- **Commit Message**: `feat(settings): polish calibration, mapping and accessibility (M6)`

### Progression Summary
Rebuilt `SettingsScreen` with six tracking/sensitivity sliders, blink/smile thresholds, calibration status and Calibrate/Reset buttons, a shared gesture-mapping editor, theme and accessibility switches, and a Restore defaults confirmation dialog.
Extracted `GestureMappingCard` for reuse on Settings and Cursor screens, added `resetCalibration`, `resetSettings` and `setGestureMapping` to `AppController`, and fixed `_asDouble` clamping so `scrollStep` survives offline persistence.
Added slider tooltips plus stronger high-contrast borders, focus rings and slider tracks in `AppTheme`, and added `settings_screen_test.dart` covering offline persistence, calibration reset, theme contrast and Settings UI controls.
`flutter analyze` reported `No issues found!`, `flutter test` passed all 23 tests, and the M6 Settings screenshot was captured from the live app.

### Keylogger Report
Screenshot: `assets/screenshots/06-settings.png` (M6 Settings tab, focus-verified and OCR-checked showing "Settings", "Tracking & sensitivity", "Head sensitivity" and "Cursor speed: 1.0x").
No keylogger session log exists in `setup/keylogger/Windows/logs/` (only `.gitkeep`), so no keystroke evidence is available for this session.
The report is based on the staged file diff (9 files, 605 insertions, 79 deletions) and real command outputs from this session, not on keylogger logs.
No secrets, keylogger binaries, or `android/local.properties` were committed.

---

## [58d34b8] - 2026-12-23 20:40:14 IST

- **Progression**: `3017fb0` --> `195f267` --> `58d34b8`
- **Old Commit Hash**: `3017fb0` (changelog commit: `195f267`)
- **New Commit Hash**: `58d34b8`
- **Timestamp (IST)**: `2026-12-23 20:40:14 IST`
- **Commit Message**: `feat(voice): add voice command backup and offline palette (M5)`

### Progression Summary
Added `voice_command_parser.dart` and `voice_service.dart` with injectable speech recognition, local phrase parsing, command history, and an offline fallback when live speech is unavailable.
Wired voice backup settings, start/stop listening, command execution, and draft persistence into `AppController`, and mocked the speech channel in `widget_test.dart` to avoid platform hangs.
Rebuilt `VoiceScreen` with an enable toggle, listening controls, transcript/status, eight offline command chips, dictation input, and recent command history.
Added `voice_commands_test.dart`; `flutter analyze` reported no issues, `flutter test` passed all 20 tests, and the M5 screenshot was captured from the live app.

### Keylogger Report
Screenshot: `assets/screenshots/05-voice-commands.png` (M5 Voice tab, focus-verified and OCR-checked showing "Voice backup", "Enable voice backup", and "Start listening").
No keylogger session log exists in `setup/keylogger/Windows/logs/` (only `.gitkeep`), so no keystroke evidence is available for this session.
The report is based on the staged file diff and real command outputs from this session, not on keylogger logs.
No secrets, keylogger binaries, or `android/local.properties` were committed.

---

## [3017fb0] - 2026-12-23 19:26:50 IST

- **Progression**: `f9a611a` --> `09db35d` --> `3017fb0`
- **Old Commit Hash**: `f9a611a` (changelog commit: `09db35d`)
- **New Commit Hash**: `3017fb0`
- **Timestamp (IST)**: `2026-12-23 19:26:50 IST`
- **Commit Message**: `feat(keyboard): add head-scanned dwell keyboard and text persistence (M4)`

### Progression Summary
Added `keyboard_controller.dart` with an 8x4 scanned key grid, wrap-around selection, dwell progress, and Backspace/Space/Clear/Enter key actions.
Wired head-direction scanning (rate-limited), gesture-based typing, dwell-to-type, and persisted text buffer updates into `AppController`.
Rebuilt `KeyboardScreen` with beginner-friendly steps, offline text buffer, quick control buttons, and a highlighted dwell-progress key grid.
Added `keyboard_controller_test.dart`; `flutter analyze` reported no issues, `flutter test` passed all 15 tests, and the M4 screenshot was captured from the live app.

### Keylogger Report
Screenshot: `assets/screenshots/04-keyboard.png` (M4 keyboard screen, focus-verified and OCR-checked).
No keylogger session log exists in `setup/keylogger/Windows/logs/` (only `.gitkeep`), so no keystroke evidence is available for this session.
The report is based on the staged file diff and real command outputs from this session, not on keylogger logs.
No secrets, keylogger binaries, or `android/local.properties` were committed.

---

## [f9a611a] - 2026-12-23 19:04:46 IST

- **Progression**: `ec0c64b` --> `e6d07a5` --> `f9a611a`
- **Old Commit Hash**: `ec0c64b` (changelog commit: `e6d07a5`)
- **New Commit Hash**: `f9a611a`
- **Timestamp (IST)**: `2026-12-23 19:04:46 IST`
- **Commit Message**: `feat(cursor): add cursor overlay dwell controls and gesture mapping (M3)`

### Progression Summary
Added the M3 virtual cursor pad with target tiles, dwell progress ring, and gesture-to-action mapping dropdowns on the Cursor screen.
Wired dwell-to-tap activation and gesture history into the app controller, with a timer-driven dwell tick and one-shot activation per target visit.
Added `cursor_controller_test.dart` for hit-testing and dwell behavior; `flutter analyze` reported no issues and `flutter test` passed all 12 tests.
Screenshot: `assets/screenshots/03-cursor-control.png` (M3 cursor control and gesture mapping).

### Keylogger Report
No keylogger session log exists in `setup/keylogger/Windows/logs/` (only `.gitkeep`), so no keystroke evidence is available for this session.
The report is based on the staged file diff and real command outputs from this session, not on keylogger logs.
No secrets, keylogger binaries, or `android/local.properties` were committed.

---

## [ec0c64b] - 2026-12-23 11:21:53 IST

- **Progression**: `12828b5` --> `6f14fa5` --> `ec0c64b`
- **Old Commit Hash**: `12828b5` (changelog commit: `6f14fa5`)
- **New Commit Hash**: `ec0c64b`
- **Timestamp (IST)**: `2026-12-23 11:21:53 IST`
- **Commit Message**: `Add cursor controller service`

### Progression Summary
Added `Source-Code/lib/services/cursor_controller.dart` as an M3 WIP service for dwell-based cursor activation.
Implemented dwell progress/reset logic and normalized `DwellTarget` hit-testing helpers for upcoming cursor overlay wiring.
No UI or controller wiring changed in this commit; `flutter analyze` and `flutter test` were passing before commit.

### Keylogger Report
No keylogger session log exists in `setup/keylogger/Windows/logs/` (only `.gitkeep`), so no keystroke evidence is available for this session.
The report is based on the staged file diff and command outputs from this session, not on keylogger logs.
No secrets, keylogger binaries, or keylogger log files were committed.

---
## [12828b5] - 2026-12-23 10:01:43 IST

- **Progression**: `f72cee5` --> `0019532` --> `12828b5`
- **Old Commit Hash**: `f72cee5` (changelog commit: `0019532`)
- **New Commit Hash**: `12828b5`
- **Timestamp (IST)**: `2026-12-23 10:01:43 IST`
- **Commit Message**: `feat(tracking): add camera preview and gesture tracking HUD (M2)`

### Progression Summary
Added a front-camera service and a pure-Dart face tracker that estimates head centroid plus blink/smile signals, with calibration support.
Wired the app controller to camera/demo signals and updated the Home screen with live preview, tracking controls, and a HUD (head/blink/smile/confidence/cursor).
Added camera permission for Android, a face-tracker unit test, and captured the M2 screenshot.

### Keylogger Report
Screenshot: `assets/screenshots/02-camera-tracking.png` (M2 camera/tracking HUD).
No keylogger session log exists in `setup/keylogger/Windows/logs/` (only `.gitkeep`), so no keystroke evidence is available for this session.
No secrets or keylogger binaries/logs were included in the commit.

---
## [f72cee5] - 2026-12-23 09:37:14 IST

- **Progression**: `d032d98` --> `eae2aa0` --> `f72cee5`
- **Old Commit Hash**: `d032d98` (changelog commit: `eae2aa0`)
- **New Commit Hash**: `f72cee5`
- **Timestamp (IST)**: `2026-12-23 09:37:14 IST`
- **Commit Message**: `Add project files`

### Progression Summary
Scaffolded the Tapfree Flutter app in `Source-Code/` (com.example.tapfree) with Material 3 light/dark theme, bottom navigation, and five screens (Home, Cursor, Keyboard, Voice, Settings).
Added offline-first models, SharedPreferences repository, and a ChangeNotifier app controller plus initial widget/model tests (7 tests passed, `flutter analyze` clean at the checkpoint).
Captured the M1 home-shell screenshot for the baseline UI state.

### Keylogger Report
Screenshot: `assets/screenshots/01-home-shell.png` (M1 home shell).
No keylogger session log exists in `setup/keylogger/Windows/logs/` (only `.gitkeep`), so no keystroke evidence is available for this session.
No secrets or keylogger binaries/logs were included in the commit.

---
## [d032d98] - 2026-12-22 20:41:05 IST

- **Progression**: `5f4406d` --> `0ec293b` --> `d032d98`
- **Old Commit Hash**: `5f4406d` (changelog commit: `0ec293b`)
- **New Commit Hash**: `d032d98`
- **Timestamp (IST)**: `2026-12-22 20:41:05 IST`
- **Commit Message**: `chore(repo): add baseline template and exclude sample-1`

### Progression Summary
Added the Common-Template baseline (docs, setup agent wiring, keylogger scripts, and placeholder folders) into the repository.
Excluded `sample-1/` from the baseline by adding a root `.gitignore` entry and left that nested repo unstaged.
Preserved `Common-Template/.git` by backing it up outside the project, then moving it out of the worktree (no deletion).
Kept `klog_main.exe` and both existing keylogger `.log` files unchanged on disk and uncommitted.

### Keylogger Report
Checked latest log `Common-Template/setup/keylogger/Windows/logs/2026-12-22__20-03-30.log` (root `setup/keylogger/Windows/logs/` contains only `.gitkeep`).
The log shows VS Code, Notepad, and Edge activity around prompt/template edits and commit/chat actions from that session window.
It does not record this backup/move/staging/commit sequence because those actions happened after the captured log entries.
No secrets or local keylogger binaries/log files were staged; only the approved baseline files were committed.

---

## [5f4406d] - 2026-12-22 20:34:13 IST

- **Progression**: `aba6051` --> `9e3a63d` --> `5f4406d`
- **Old Commit Hash**: `aba6051`
- **New Commit Hash**: `5f4406d`
- **Timestamp (IST)**: `2026-12-22 20:34:13 IST`
- **Commit Message**: `docs(plan): add Tapfree implementation plan`

### Progression Summary
Added IMPLEMENTATION_PLAN.md defining Tapfree's goal, five bottom-nav screens, offline-first data model, Material 3 light/dark theme and lib/ folder structure.
Split the build into milestones M1 through M6 with one screenshot each (01-home-shell.png to 06-settings.png) and analyze/test verification per milestone.
Documented risks: Flutter SDK and Chrome not preinstalled, camera/voice availability, and blocked GitHub push authentication.

### Keylogger Report
No keylogger log recorded for this session: setup/keylogger/Windows/logs/ still contains only .gitkeep.
The plan's Keylogger Report section is based on direct file inspection, not on any keylogger log.
No session keystrokes were fabricated or inferred.

---

## [aba6051] - 2026-12-22 20:31:31 IST

- **Progression**: `None (Initial Commit)` --> `aba6051`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `aba6051`
- **Timestamp (IST)**: `2026-12-22 20:31:31 IST`
- **Commit Message**: `chore: adopt Common-Template scaffolding into working root`

### Progression Summary
Copied the Common-Template folders (Source-Code, apk, assets, setup) plus root config, docs and commit agent into the working root.
Set up the project's local git identity because no author was configured; nested Common-Template/ and sample-1/ repos were left untracked.
Skipped generated keylogger binaries and session logs so no local log content enters Git.

### Keylogger Report
No keylogger log recorded for this session: setup/keylogger/Windows/logs/ contains only .gitkeep.
The bundled klog_main.exe binary was not copied into the root scaffolding and check.ps1 was not run for this baseline commit.
Nothing in the keylogger logs is claimed as evidence of the template adoption.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
