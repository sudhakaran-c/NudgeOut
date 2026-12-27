# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [a141e1d] - 2026-12-27 09:38:26 IST

- **Progression**: `2afb2b3` --> `19b4f76` --> `a141e1d`
- **Old Commit Hash**: `2afb2b3` (changelog commit: `19b4f76`)
- **New Commit Hash**: `a141e1d`
- **Timestamp (IST)**: `2026-12-27 09:38:26 IST`
- **Commit Message**: `feat(assets): add NudgeOut app logo`

### Progression Summary
Added the generated NudgeOut app logo at `assets/nudgeout-logo.png` using the app's warm off-white, deep charcoal, and terracotta palette.
Included the compiled release Android APK at `apk/nudge-out-release.apk` (built from `Source-Code/` via `flutter build apk --release`).
No Dart source files or tests were modified in this commit.

### Keylogger Report
Checked `setup/keylogger/Windows/logs/` prior to committing; only `.gitkeep` is present and no `.log` session file has been recorded.
Because no keylogger `.log` file exists, no keystroke session could be compared against the staged binary assets.
Both `assets/nudgeout-logo.png` and `apk/nudge-out-release.apk` were produced and staged directly through the workspace tools.

---

## [2afb2b3] - 2026-12-26 23:30:25 IST

- **Progression**: `76ca903` --> `4b17662` --> `2afb2b3`
- **Old Commit Hash**: `76ca903` (changelog commit: `4b17662`)
- **New Commit Hash**: `2afb2b3`
- **Timestamp (IST)**: `2026-12-26 23:30:25 IST`
- **Commit Message**: `docs(readme): document complete app workflow`

### Progression Summary
Added a root README.md documenting the complete NudgeOut app workflow.
Covered local account setup, login gate, optional fingerprint unlock, and password fallback.
Documented daily task entry, completion tracking, pending-task reports, and 14-day Log and Report tabs.
Listed local persistence, screen responsibilities, project structure, and run/test commands.

### Keylogger Report
No .log files exist in setup/keylogger/Windows/logs/ beyond .gitkeep.
The keylogger comparison therefore reports no recorded keyboard activity or windows.
This documentation-only change was validated via git diff and introduces no code behavior changes.

---

## [76ca903] - 2026-12-26 22:44:10 IST

- **Progression**: `4bbc4f7` --> `6cf4aaf` --> `76ca903`
- **Old Commit Hash**: `4bbc4f7` (changelog commit: `6cf4aaf`)
- **New Commit Hash**: `76ca903`
- **Timestamp (IST)**: `2026-12-26 22:44:10 IST`
- **Commit Message**: `feat(tasks): replace single action with multi-task daily checklist`

### Progression Summary
Reworked Today into a multi-task checklist with add, complete, delete, and daily report status.
Added local task persistence plus 14-day log and report screens with pending task details.
Removed the old single-action commitment and check-in sheet flow.
Expanded controller and widget tests for tasks, persistence, reports, login, and fingerprint flows.

### Keylogger Report
No .log files exist in setup/keylogger/Windows/logs/ beyond .gitkeep.
The keylogger comparison therefore reports no recorded keyboard activity or windows.
Task changes were validated via git diff, flutter analyze, and 17 passing tests.

---

## [4bbc4f7] - 2026-12-26 22:43:50 IST

- **Progression**: `6c21df6` --> `ae4523d` --> `4bbc4f7`
- **Old Commit Hash**: `6c21df6` (changelog commit: `ae4523d`)
- **New Commit Hash**: `4bbc4f7`
- **Timestamp (IST)**: `2026-12-26 22:43:50 IST`
- **Commit Message**: `feat(auth): add fingerprint unlock option`

### Progression Summary
Added optional fingerprint unlock backed by local_auth with password fallback.
Added fingerprint enable/disable from the app bar and unlock button on login.
Configured Android/iOS biometric permissions plus desktop plugin registration.
Expanded auth unit/widget tests covering enable, failed scan, disable, and unlock flows.

### Keylogger Report
No .log files exist in setup/keylogger/Windows/logs/ beyond .gitkeep.
The keylogger comparison therefore reports no recorded keyboard activity or windows.
Auth and fingerprint changes were validated via git diff, flutter analyze, and 13 passing tests.

---

## [6c21df6] - 2026-12-26 22:23:14 IST

- **Progression**: `ddef21e` --> `6dee820` --> `6c21df6`
- **Old Commit Hash**: `ddef21e` (changelog commit: `6dee820`)
- **New Commit Hash**: `6c21df6`
- **Timestamp (IST)**: `2026-12-26 22:23:14 IST`
- **Commit Message**: `feat(auth,ui): add local login gate and grey theme`

### Progression Summary
Added a local username and password login gate using salted PBKDF2 hashes and no email requirement.
Made first launch create the local account, gated app content behind login, and added a lock button to sign out.
Restyled NudgeOut with a monochrome grey Material 3 theme, soft cards, grey gradients, and refined controls.

### Keylogger Report
No .log file exists in setup/keylogger/Windows/logs/ (only .gitkeep).
This commit changed Flutter authentication, UI theme, dependencies, and tests only.
Keylogger comparison remains unavailable until a session log is captured.

---

## [ddef21e] - 2026-12-26 22:04:18 IST

- **Progression**: `97f1c48` --> `8a09a58` --> `ddef21e`
- **Old Commit Hash**: `97f1c48` (changelog commit: `8a09a58`)
- **New Commit Hash**: `ddef21e`
- **Timestamp (IST)**: `2026-12-26 22:04:18 IST`
- **Commit Message**: `docs(plan): add NudgeOut implementation plan`

### Progression Summary
Added IMPLEMENTATION_PLAN.md at the repo root covering NudgeOut goals, screens, navigation, and offline data model.
Documented Material 3 light and dark themes, lib folder structure, and milestones M1 through M6.
Mapped milestone screenshots, verification steps, and open risks for the build.

### Keylogger Report
No .log file exists in setup/keylogger/Windows/logs/ (only .gitkeep).
This planning commit added only IMPLEMENTATION_PLAN.md, with no keylogger activity recorded.
Keylogger comparison remains unavailable until a session log is captured.

---

## [97f1c48] - 2026-12-26 22:00:20 IST

- **Progression**: `59612f7` --> `b0c71fb` --> `97f1c48`
- **Old Commit Hash**: `59612f7` (changelog commit: `b0c71fb`)
- **New Commit Hash**: `97f1c48`
- **Timestamp (IST)**: `2026-12-26 22:00:20 IST`
- **Commit Message**: `docs(changelog): remove duplicate header from progression log`

### Progression Summary
Removed the duplicate Changelog header and BOM left by the previous template merge.
Kept all existing progression entries intact in a single chronological log.
Changelog now starts with one clean header for future automated updates.

### Keylogger Report
No .log file exists in setup/keylogger/Windows/logs/ (only .gitkeep).
This fix touched only CHANGELOG.md formatting, with no keylogger activity recorded.
Keylogger comparison remains unavailable until a session log is captured.

---

## [59612f7] - 2026-12-26 21:58:46 IST

- **Progression**: `eeb0226` --> `043b4fe` --> `59612f7`
- **Old Commit Hash**: `eeb0226` (changelog commit: `043b4fe`)
- **New Commit Hash**: `59612f7`
- **Timestamp (IST)**: `2026-12-26 21:58:46 IST`
- **Commit Message**: `chore(setup): add project template, agent wiring, and changelog scripts`

### Progression Summary
Added root .gitignore, PROMPT.md, and apk/assets docs from the project template.
Completed setup wiring with READMEs plus keylogger scripts and source.
Added update_changelog.py for the progression and changelog commit workflow.

### Keylogger Report
No .log file exists in setup/keylogger/Windows/logs/ yet (only .gitkeep).
Keylogger source and build, run, and check scripts were added in this commit.
Log comparison will begin once the Windows keylogger captures a session.

---

## [eeb0226] - 2026-12-26 21:46:08 IST

- **Progression**: `initial` --> `eeb0226`
- **Old Commit Hash**: `initial`
- **New Commit Hash**: `eeb0226`
- **Timestamp (IST)**: `2026-12-26 21:46:08 IST`
- **Commit Message**: `feat(app): build NudgeOut single-action habit tracker and dashboard`
- **Screenshot**: `assets/screenshots/01-dashboard.png`

### Progression Summary
Scaffolded the Flutter project in `Source-Code/` and implemented the NudgeOut app around one non-negotiable daily action at a time.
Added `NudgeController`, `DailyCommitment`, `CheckInEntry`, and `MomentumSummary` with friction-free Today check-ins, an editable 14-day honest Log, and a Momentum summary view.
Verified zero analyzer issues (`flutter analyze`), 3/3 passing unit and widget tests (`flutter test`), and captured `assets/screenshots/01-dashboard.png` on Chrome.

### Keylogger Report
Checked `setup/keylogger/Windows/logs/` prior to committing; only `.gitkeep` is present and no `.log` session file has been recorded yet.
Because no keylogger `.log` file exists, no keystroke session could be compared against the staged changes.
All code and configuration changes in `eeb0226` were authored and verified directly via the workspace tools.

---

