# Tapfree — Implementation Plan

## Goal

**Statement:** A hands-free phone controller for people with limited hand mobility. Using the front camera, it tracks head movements and facial gestures such as blinking or smiling to move a cursor, tap, scroll and type, with adjustable sensitivity and a voice command backup mode.

**Outcome:** People with limited hand mobility operate their phones hands-free using head movements and facial gestures. Adjustable sensitivity and a voice backup restore independence in daily phone use.

## Screens & bottom navigation

Bottom navigation has 5 items:

| Nav item | Screen | Purpose |
|---|---|---|
| Home | `HomeScreen` | Camera/tracking status, live gesture readout, Start/Pause/Calibrate, quick actions |
| Cursor | `ControlScreen` | Virtual cursor, dwell-to-tap, gesture test pad, scrollable content to verify head-scroll |
| Keyboard | `KeyboardScreen` | Head-scanned on-screen keyboard, blink-to-type, editable text buffer |
| Voice | `VoiceScreen` | Voice backup commands, transcript, manual offline command palette |
| Settings | `SettingsScreen` | Sensitivity sliders, gesture mapping, calibration, theme, voice backup toggle |

## Data model & local persistence (offline-first)

- `AppSettings`: head sensitivity, cursor speed, smoothing, blink threshold, smile threshold, dwell duration, scroll step, gesture-to-action mapping, theme mode, voice backup enabled.
- `CalibrationProfile`: neutral head centroid, baseline eye/mouth luminance, captured timestamp.
- `TrackingFrame` / `FaceSignals`: head centroid `(x, y)`, head displacement, blink score, smile score, confidence, timestamp.
- `GestureEvent`: gesture kind, action performed, timestamp, confidence — kept as a local rolling history.
- `TextDraft`: current typed buffer.

Persistence: `shared_preferences` JSON key/value repository (`SettingsRepository`) — no account, no login, no network required for core control. Voice recognition is an optional backup that degrades to the manual command palette when offline or unavailable.

## Theme

Material 3 (`useMaterial3: true`), `ColorScheme.fromSeed` with a calm teal seed, light and dark schemes plus system mode, large touch targets and high-contrast focus indicators for accessibility.

## Folder structure (`Source-Code/lib/`)

```
lib/
  main.dart                       # entry point
  app.dart                        # MaterialApp, theme, routing
  theme/app_theme.dart            # Material 3 light/dark themes
  models/app_settings.dart        # settings + calibration + defaults + JSON
  models/gesture_event.dart       # gestures, actions, event history item
  models/tracking_frame.dart      # face signals produced by the tracker
  services/settings_repository.dart # offline SharedPreferences persistence
  services/camera_service.dart    # front-camera stream (web + Android via package:camera)
  services/face_tracker.dart      # pure-Dart head/blink/smile heuristics on CameraImage
  services/cursor_controller.dart # cursor position, dwell timer, scroll, click
  services/voice_service.dart     # Web Speech / platform STT + manual fallback
  state/app_controller.dart       # ChangeNotifier coordinating services & UI
  widgets/app_shell.dart          # NavigationBar shell
  widgets/camera_preview.dart     # live camera + tracking HUD
  widgets/cursor_overlay.dart     # virtual cursor + dwell ring
  widgets/gesture_badge.dart      # gesture/state indicator
  widgets/sensitivity_slider.dart # reusable labeled slider
  screens/home_screen.dart
  screens/control_screen.dart
  screens/keyboard_screen.dart
  screens/voice_screen.dart
  screens/settings_screen.dart
```

Tests live in `Source-Code/test/` (`face_tracker_test.dart`, `app_settings_test.dart`, `cursor_controller_test.dart`, `voice_commands_test.dart`).

## Milestones (M1–M6)

| Milestone | What it delivers | Verification | Screenshot |
|---|---|---|---|
| M1 | Flutter scaffold (`com.example.tapfree`), offline settings model/repository, Material 3 light+dark app shell, bottom nav, screen stubs | `flutter analyze`, `flutter test` | `assets/screenshots/01-home-shell.png` |
| M2 | Front-camera service + live preview + pure-Dart head/blink/smile tracker + calibration & tracking HUD | `flutter analyze`, `flutter test` | `assets/screenshots/02-camera-tracking.png` |
| M3 | Virtual cursor overlay, dwell-to-tap, head-driven movement, gesture-to-action mapping + event history | `flutter analyze`, `flutter test` | `assets/screenshots/03-cursor-control.png` |
| M4 | Hands-free on-screen keyboard (head scan + dwell), text buffer persistence, gesture typing | `flutter analyze`, `flutter test` | `assets/screenshots/04-keyboard.png` |
| M5 | Voice backup mode (Web Speech / platform STT), command parser, manual offline command palette | `flutter analyze`, `flutter test` | `assets/screenshots/05-voice-commands.png` |
| M6 | Sensitivity/calibration settings polish, gesture mapping UI, accessibility improvements, full test pass | `flutter analyze`, `flutter test` | `assets/screenshots/06-settings.png` |

Each milestone is committed via the two-commit `commit-progression-changelog-builder` workflow (implementation + `docs(changelog)` referencing that milestone's screenshot).

## Risks / open questions

- **Flutter SDK is not preinstalled**; stable 3.50.4 Windows SDK is being downloaded into `C:\flutter_sdk`. Until available, `flutter analyze/test/run` cannot be executed.
- **Chrome is not installed** (Edge is). `flutter run -d chrome --web-port=8080` needs Chrome or `CHROME_EXECUTABLE` pointed at Edge; screenshot capture requires a visible foreground browser window.
- **Camera permission & hardware**: webcam access on `localhost:8080` needs user permission; if no physical camera is attached, the app offers a clearly labeled demo/simulation mode so all controls remain exercisable. No fabricated camera footage.
- **On-device CV accuracy**: pure-Dart skin-centroid + luminance heuristics are lightweight and offline but less accurate than ML face landmarks; thresholds are user-adjustable and calibrate against a neutral pose.
- **Voice backup offline behavior**: Chrome Web Speech may need network; Android speech recognition depends on device offline language packs. The manual command palette is the guaranteed offline fallback.
- **GitHub push authentication**: root `origin` is `https://github.com/aruna25bsccs-arch/sample-1.git`; Git Credential Manager cancelled the credential request on the baseline push. Push will remain blocked until credentials are supplied.
- **Android system-level control**: this app drives an in-app virtual cursor/keyboard; injecting taps into other Android apps would require an AccessibilityService, which is out of scope for the web preview build.
