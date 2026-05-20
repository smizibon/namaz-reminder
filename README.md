# Namaz Reminder (macOS, local-only)

Personal-use, privacy-first Namaz (Salah) reminder project for macOS. Everything runs locally: no accounts, no backend, no tracking.

## What exists right now

- Offline prayer time calculation for **Dhaka, Bangladesh** (manual fixed city)
- Defaults:
  - City: Dhaka (`Asia/Dhaka`)
  - Calculation method: Muslim World League
  - Madhab: Hanafi
  - Reminder style: Standard (primary + escalations at +10m, +20m, +35m)
  - Snooze options: 10m / 20m / 30m
- Adhan audio downloaded to `Resources/Audio/adhan.mp3` (playable now via UI)
- Two runnable executables:
  - `NamazReminderCLI` (prints today’s prayer times + a schedule preview)
  - `NamazReminderMenuBar` (minimal menu bar app showing today’s prayer times)
- Settings:
  - Stored locally in `settings.json` (prefers Application Support; falls back to `.namaz-reminder/settings.json` in repo)
- Reminders (current approach):
  - In-app timers schedule popups (Stop/Snooze/Prayed) and optional adhan playback
  - System notifications are not used yet in this SPM executable setup
- Menu bar display:
  - Shows 5 compact lines (one per prayer) with status markers for adhan/reminders/prayed

## How the alarm works

At each prayer time, the app triggers an in-app popup immediately. If **Enable adhan sound** is ON, adhan starts playing at the same moment the popup appears. The popup message tells you what to do (for example: “Go and do prayer of Asr”), and you can either **Stop adhan** (stops sound right away), **Snooze** (10m / 20m / 30m, which re-triggers the same popup + optional adhan after the selected delay), or mark **Prayed** (dismisses the popup and stops any further reminders for that prayer). If your Mac is asleep when the trigger time happens, the app will not play adhan during sleep; once you wake the Mac, the schedule is rebuilt for the next upcoming prayer. If the Mac is only locked / on screensaver, the popup + adhan can still trigger.

## Menu legend (5 lines)

Each prayer line is rendered as:

`A· R00 │ Fajr    │  3:50 AM │ P·`

- `A✓` / `A·`: adhan sound started for that prayer today, or not yet
- `R00`: how many reminder triggers fired for that prayer today (primary/escalations/snoozes)
- `P✓` / `P·`: prayed marked for that prayer today, or not yet

## Requirements

- macOS 13+ (MenuBarExtra is used for the menu bar app)
- Swift toolchain available (`swift --version` should work)

## How to run

### Start the menu bar app (copy/paste)

1) Open the Terminal app
2) Copy/paste this (it will download the repo and run the menu bar app):

```bash
git clone https://github.com/smizibon/namaz-reminder.git
cd namaz-reminder
swift build --disable-sandbox -c release
mkdir -p dist/Resources/Audio
cp .build/release/NamazReminderCLI dist/
cp .build/release/NamazReminderMenuBar dist/
cp Resources/Audio/adhan.mp3 dist/Resources/Audio/
cp Resources/Audio/ATTRIBUTION.md dist/Resources/Audio/
./dist/NamazReminderMenuBar
```

You should see a menu bar item named **Namaz** appear in the top bar. Click it to view prayer times and open **Settings**.

To quit: click **Namaz** → **Quit**.

### Updating / rebuilding

When new changes arrive:

```bash
cd namaz-reminder
git pull
swift build --disable-sandbox -c release
cp .build/release/NamazReminderCLI dist/
cp .build/release/NamazReminderMenuBar dist/
./dist/NamazReminderMenuBar
```

### CLI (optional, quick verification)

```bash
swift run --disable-sandbox NamazReminderCLI
```

This prints today’s prayer times for Dhaka and a preview of “Standard” reminder times.

### Popup + snooze verification

- In the menu bar popover, click **Test popup in 10s**, or open **Settings → Testing**
- If **Enable adhan sound** is ON in Settings, adhan will play at popup time
- The popup includes:
  - Stop adhan
  - Snooze 10m / 20m / 30m
  - Prayed

## Where the executables are

SwiftPM outputs compiled binaries under:

- `.build/debug/` for debug builds
- `.build/release/` for release builds

Examples:

- `.build/debug/NamazReminderCLI`
- `.build/debug/NamazReminderMenuBar`

## Optional: a dedicated `dist/` folder for binaries

If you want a stable folder to grab the executables from, you can build release binaries and copy them into `dist/`.

1) Build release:

```bash
swift build --disable-sandbox -c release
```

2) Copy the binaries into `dist/`:

```bash
mkdir -p dist
cp .build/release/NamazReminderCLI dist/
cp .build/release/NamazReminderMenuBar dist/
```

3) Copy resources so `dist/` runs standalone:

```bash
mkdir -p dist/Resources/Audio
cp Resources/Audio/adhan.mp3 dist/Resources/Audio/
cp Resources/Audio/ATTRIBUTION.md dist/Resources/Audio/
```

4) Run:

```bash
./dist/NamazReminderMenuBar
```

## Audio (Adhan)

- Folder: `Resources/Audio/`
- Current file: `Resources/Audio/adhan.mp3`
- Attribution/license: `Resources/Audio/ATTRIBUTION.md`

Note: The audio file is used for local playback now. When running from `dist/`, the player looks for `Resources/Audio/adhan.mp3` relative to the repo, or you can override with `NAMAZ_REMINDER_ADHAN_PATH=/full/path/to/adhan.mp3`.

## Project structure

- `Package.swift`: Swift Package Manager manifest (includes `batoulapps/adhan-swift`)
- `Sources/NamazCore`: core logic (city list, prayer times, schedule planning)
- `Sources/NamazReminderCLI`: CLI tool
- `Sources/NamazReminderMenuBar`: menu bar app shell
- `Sources/**/CONTEXT.md`: short “context” notes per folder

## Current limitations (intentional, for now)

- No macOS system notifications yet (we use an in-app popup window for Stop/Snooze/Prayed)
- City list is Bangladesh-only and currently includes only Dhaka
- No Xcode project yet (SPM-only scaffold)

## Planned features (next)

- Optionally migrate reminders to macOS system notifications once this becomes a proper app bundle (Xcode project)
- Standard escalation reminders (stop at next prayer / cutoff)
- Run-at-login
