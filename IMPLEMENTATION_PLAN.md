# NudgeOut Implementation Plan

## 1. Goal

NudgeOut exists because large habit lists feel overwhelming when discipline is low and laziness takes over, making it hard to leave your comfort zone. The app breaks daily self-improvement into one simple, non-negotiable action at a time, with friction-free check-ins, streak tracking, and gentle daily accountability built specifically for personal consistency.

Users can log small daily commitments, track consistency streaks without complex menus, update missed or completed entries honestly, and see a clear summary of daily momentum so they steadily build discipline and push past their comfort zone.

## 2. Screens and Bottom Navigation

| Screen | Purpose (one line) |
|---|---|
| Today | Shows the single active non-negotiable action, today's status, one-tap honest check-in, streak pill, and gentle accountability message. |
| Log | Lists the last 14 days with status and notes, and lets the user honestly update any day. |
| Momentum | Summarizes current streak, best streak, 14-day completion/missed counts, consistency rate, and a 14-day rhythm strip. |

Bottom navigation (`NavigationBar`) items, in order:

1. **Today** (`Icons.today_*`)
2. **Log** (`Icons.history_*`)
3. **Momentum** (`Icons.insights_*`)

There is no login, drawer, or nested menu; everything important is reachable within two taps.

## 3. Data Model and Offline-First Persistence

### Models

- `CheckInStatus` enum: `pending`, `completed`, `missed`.
- `DailyCommitment`: `id`, `title`, `whyItMatters`, `durationMinutes`, `createdAt`.
- `CheckInEntry`: `dateKey` (`YYYY-MM-DD`, local calendar day), `commitmentId`, `commitmentTitle`, `status`, `note`, `updatedAt`.
- `MomentumSummary` (computed, not persisted): `currentStreak`, `bestStreak`, `completedLast14Days`, `missedLast14Days`, `consistencyRate`, `momentumLabel`, `accountabilityMessage`.

### Persisted state document

```text
{
  "schemaVersion": 1,
  "activeCommitmentId": "c-1",
  "commitments": [DailyCommitment...],
  "entries": { "YYYY-MM-DD": CheckInEntry... }
}
```

### Approach

- **Offline-first, no backend, no account.** All data lives on the device and every feature works with no network.
- Persist one versioned JSON document with `shared_preferences` under a single key (`nudgeout.state.v1`).
- `NudgeController` loads state on startup; if no saved state exists, it seeds the deterministic sample commitment/history; otherwise it restores saved state.
- Every mutation (check-in, edit, commitment create/switch) saves immediately via a `NudgeStore` abstraction so tests can use an in-memory fake.
- Corrupt or older-schema data is ignored safely (fall back to seed/defaults) rather than crashing.
- Dates use local calendar keys (`YYYY-MM-DD`); streak math counts consecutive local days.

## 4. Theme and `lib/` Structure

### Theme

- Material 3 (`useMaterial3: true`) with a warm, calm, high-contrast identity seeded from ember orange.
- **Light theme:** warm canvas, white cards, ink text, ember primary, sage for completed, ochre for missed.
- **Dark theme:** deep charcoal canvas and elevated surfaces, warm ember accents, softened sage/ochre status colors, readable contrast.
- Status colors are semantic (completed = sage, missed = ochre, pending = muted/neutral).
- Default `ThemeMode.system`, with an in-app light/dark/system toggle introduced in M6.

### `Source-Code/lib/` structure

```text
lib/
  main.dart                  # Entry point; loads stored state and starts NudgeOutApp
  models/
    nudge_models.dart        # Immutable models, enum, date-key helpers, JSON encode/decode
  data/
    nudge_store.dart         # NudgeStore interface + SharedPreferences implementation
  state/
    nudge_controller.dart    # ChangeNotifier: load/save, check-ins, commitments, streak math
  theme/
    nudge_theme.dart         # Color tokens + Material 3 light and dark ThemeData
  screens/
    home_shell.dart          # Scaffold, AppBar, NavigationBar, tab state
    today_screen.dart        # Active action, status, check-in buttons, accountability card
    history_screen.dart      # 14-day Honest Check-In Log
    momentum_screen.dart     # Metrics, rhythm strip, breakdown
  widgets/
    check_in_sheet.dart      # CheckInEditSheet + CommitmentPickerSheet
```

Tests mirror the structure under `Source-Code/test/` (`controller_test.dart`, `store_test.dart`, `widget_test.dart`).

## 5. Milestones

| Milestone | Delivers | Screenshot |
|---|---|---|
| **M1 - Offline foundation & dual themes** | JSON serialization on models; `NudgeStore` (shared_preferences + in-memory fake); controller load/save with seed fallback; Material 3 light and dark `ThemeData`; app bootstraps stored state. | No new capture (existing `assets/screenshots/01-dashboard.png` remains the baseline shell capture). |
| **M2 - Today check-in flow** | Today screen shows active commitment, status badge, streak pill, "I Did It Today" / "Log as Missed Honestly" actions, today's note, and gentle accountability message; edits save and persist. | `assets/screenshots/02-today-checkin.png` |
| **M3 - Honest 14-day Log** | Log screen lists 14 local days with status/note previews and opens `CheckInEditSheet` to update any day's status and note; persisted updates recompute streaks. | `assets/screenshots/03-honest-log.png` |
| **M4 - Momentum summary** | Correct streak and 14-day math (current, best, completed, missed, consistency); Momentum screen metrics, 14-day rhythm strip, legend, and breakdown. | `assets/screenshots/04-momentum-summary.png` |
| **M5 - Focus management & cold-start restore** | `CommitmentPickerSheet` to switch or create the single active commitment; persistence round-trip and cold-start restore; first-run seed only when storage is empty. | `assets/screenshots/05-commitment-picker.png` |
| **M6 - Dark mode, empty states, polish** | Complete dark theme and theme-mode toggle (system/light/dark); first-run/empty-state guidance; long-title/accessibility/safe-area polish; light+dark widget tests. | `assets/screenshots/06-dark-momentum.png` |

Each milestone must leave the app compiling and usable, and must be a single commit-ready increment (split a milestone into two commits if it grows too large).

## 6. Verification per Milestone

Run from `Source-Code/` at the end of every milestone:

```powershell
flutter analyze
flutter test
```

Expected: `flutter analyze` reports no issues (0 errors/warnings/infos), and all tests pass.

| Milestone | Additional verification |
|---|---|
| M1 | Store round-trip tests (save then load restores commitments, entries, active id); corrupted-JSON fallback test; analyze + test. |
| M2 | Widget test: tap "I Did It Today" updates status, streak pill, and persists; edit note persists. |
| M3 | Widget test: tap a past day, change status/note, save, and see updated Log row; streak recomputes. |
| M4 | Unit tests for streaks across gaps, missed days, today pending vs completed, best streak, and 14-day rate; widget test for Momentum metrics. |
| M5 | Unit/widget test: create/switch commitment updates active focus and persists; cold-start restore test; first-run seed test. |
| M6 | Widget tests render Today, Log, and Momentum in both light and dark themes without overflow; analyze + test. |

Screenshots are captured from `flutter run -d chrome --web-port=8080` using the existing screenshot rule, saved in order, and referenced in the matching changelog commit.

## 7. Risks and Open Questions

1. **Existing prototype:** `Source-Code/` already contains an in-memory prototype covering much of M2-M4 plus `assets/screenshots/01-dashboard.png`. Confirm whether to treat those as the delivered baseline (verify and only fill gaps) or rebuild milestones strictly one commit at a time.
2. **Persistence choice:** Plan recommends `shared_preferences` with one JSON document; confirm instead of `sqflite`/`hive` if offline-first needs relational queries later.
3. **`material_ui` dependency:** Current code imports `package:material_ui/material_ui.dart` instead of `package:flutter/material.dart`. Confirm whether to keep it or migrate to Flutter's standard Material library.
4. **Streaks across commitment switches:** Current entries carry a commitment id/title but streaks are computed across all days. Decide whether streaks are app-wide or per-commitment when focus changes.
5. **First-run experience:** Confirm seeding sample data vs starting with an empty state and an onboarding prompt to create the first action.
6. **Theme mode:** Default to system with a manual toggle (M6); confirm if a manual toggle is desired at all.
7. **Screenshot and release environment:** Captures need a focused desktop Chrome window; `adb devices` currently reports no connected device, so APK install testing and store signing need a device/keystore later.
8. **Midnight/timezone edges:** Local-date keys define a day; confirm that streak behavior around midnight and travel timezone changes is acceptable without a timezone database.
