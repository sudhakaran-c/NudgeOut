# NudgeOut

NudgeOut is a simple, offline-first daily task checklist built with Flutter. Add the tasks you want to finish for the day, tick them off as you complete them, and see a clear report of what is done and what is still pending. Everything stays on your device.

## App Workflow

### 1. Local account and lock screen

- On first launch, NudgeOut opens on **Create local account**. Create an account with a username and password only; no email is needed.
- Username must be 3-32 characters using letters, numbers, `.`, `_`, or `-`. Password must be at least 6 characters.
- The password is stored locally as a salted PBKDF2 hash, never as plain text.
- On every later launch, the app starts locked on **Welcome back**. The task screens stay hidden until you unlock.
- Tap the lock icon in the app bar to lock the app again at any time.

### 2. Optional fingerprint unlock

- Once signed in on a device with biometric support, tap the fingerprint icon in the app bar and confirm your fingerprint to enable fingerprint unlock.
- After locking the app, **Unlock with fingerprint** appears on the login screen alongside the normal password form.
- A successful scan unlocks the app. A failed or cancelled scan keeps the app locked and shows an error; the password always works as a fallback.
- Tap the fingerprint icon in the app bar again to disable fingerprint unlock.

### 3. Today tab: add and complete tasks

- Open **Today** to see the current date, a daily progress pill (`done/total done`), and the task entry card.
- Enter a task such as `Study`, `Gym`, `Editing`, or `College` and tap **Add** (or press Enter). Repeat for every task you want to track today.
- Each task appears in the checklist as **Pending**.
- Tap a task checkbox when it is done. It becomes **Done** and is struck through; tap again to undo.
- Tap the `X` on a task to delete it.
- Use **Today's Report** on the same tab to check:
  - **All tasks completed**: `Yes` or `No`
  - **Completed**: `completed of total`
  - **Pending**: the names of unfinished tasks, or `Nothing`
- When every task is ticked, the report card shows **All tasks completed.** and switches to a green all-clear style.

### 4. Log tab: day-by-day history

- Open **Log** to see **Daily Reports** for the last 14 days, newest first.
- Each card shows the day, a status badge (`All done`, `x/y done`, or `No tasks`), a completion bar, whether everything was completed, completed task names, and pending task names.
- Empty days clearly show that no tasks were added.

### 5. Report tab: 14-day overview

- Open **Report** to see **Progress Report** totals across the last 14 days:
  - Total completed tasks
  - Total pending tasks
  - All-clear days (`fully completed days / days with tasks`)
- The bar chart shows each day's progress: dark grey for all done, ochre for partial, and pale grey for no tasks.
- The **14-Day Summary** repeats the totals and shows the overall completion rate.

### 6. Data and persistence

- Tasks are stored locally per calendar day using `shared_preferences`, so they remain after closing and reopening the app.
- The local account, fingerprint preference, and task history are all stored on this device only. There is no cloud sync and no email recovery.
- Clearing the app's local data removes the local account and task history.

## Screens

| Screen | Purpose |
| --- | --- |
| `LoginScreen` | Create the local account, unlock with password, or unlock with fingerprint when enabled |
| `HomeShell` | App bar lock/fingerprint controls and bottom navigation for Today, Log, and Report |
| `TodayScreen` | Add, tick, and delete today's tasks; show today's report |
| `HistoryScreen` | Show daily reports for the last 14 days |
| `ReportScreen` | Show 14-day totals, bar chart, and overall completion rate |

## Project Structure

```text
Source-Code/
  lib/
    main.dart                    App entry and auth gate
    data/
      auth_store.dart            Local credential and fingerprint flag storage
      biometric_service.dart     Fingerprint availability and authentication
      task_store.dart            Per-day task JSON persistence
    models/
      auth_models.dart           Credential model and password hashing
      nudge_models.dart          Daily task, day report, and date helpers
    state/
      auth_controller.dart       Local account, lock, and fingerprint state
      nudge_controller.dart      Task operations and report queries
    screens/
      login_screen.dart          Account setup and unlock screen
      home_shell.dart            Main shell and bottom navigation
      today_screen.dart          Checklist and today's report
      history_screen.dart        14-day daily report list
      report_screen.dart         14-day summary and chart
    theme/
      nudge_theme.dart           Monochrome grey palette and Material theme
  test/
    auth_controller_test.dart    Auth and fingerprint logic tests
    widget_test.dart             Task/report logic and UI flow tests
```

## Running and Testing

Run commands from the `Source-Code` directory:

```bash
flutter pub get
flutter run
flutter analyze
flutter test
```

Fingerprint unlock uses `local_auth`. Android is configured with `FlutterFragmentActivity` and the biometric permission; iOS includes the Face ID usage description.
