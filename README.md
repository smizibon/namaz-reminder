# Namaz Reminder (macOS, local-only)

Personal-use, privacy-first Namaz (Salah) reminder project for macOS. Everything runs locally: no accounts, no backend, no tracking.

## Quick start (copy/paste)

This runs on macOS 13+.

### 1) Install the required tools (one time)

Copy/paste:

```bash
xcode-select --install
```

### 2) Download + run the menu bar app

Copy/paste:

```bash
git clone https://github.com/smizibon/namaz-reminder.git
cd namaz-reminder
swift build --disable-sandbox -c release
mkdir -p dist/Resources/Audio
cp .build/release/NamazReminderMenuBar dist/
cp Resources/Audio/adhan.mp3 dist/Resources/Audio/
cp Resources/Audio/ATTRIBUTION.md dist/Resources/Audio/
./dist/NamazReminderMenuBar
```

You should see a menu bar item named **Namaz** appear in the top bar.

### 3) Generate a click-to-run app (.app)

Copy/paste:

```bash
cd namaz-reminder
bash scripts/make-app.sh
open dist/NamazReminder.app
```

If macOS blocks it (unsigned): right-click the app → **Open** → **Open** (one time).

### How to use

- Click **Namaz** in the top bar to see the 5 prayer lines.
- Open **Settings** to adjust reminder offsets and test popup/adhan.
- Quit anytime: **Namaz → Quit**.

### Update to the latest version (later)

Copy/paste:

```bash
cd namaz-reminder
git pull
bash scripts/make-app.sh
open dist/NamazReminder.app
```

## What this app does

- Runs fully locally (no account, no server)
- Shows 5 compact prayer lines in the menu bar with reminder status
- Plays adhan (optional) and shows a popup with Stop / Snooze / Prayed
- Uses fixed location (Bangladesh-only list; Dhaka by default)

## How reminders work

- The menu shows the reminder trigger time (prayer time + your offset) so it’s focused on reminding you.
- Settings show actual prayer times side-by-side with offset and calculated reminder time.
- Offsets are adjusted in ±5 minute steps with a -120m..+120m range.
- If your Mac is asleep, adhan will not play; on wake the schedule is rebuilt.

## Menu legend (advanced)

Example line:

`A· R00 │ Fajr    │  3:50 AM │ P·`

- `A✓` / `A·`: adhan started for that prayer today, or not yet
- `R00`: how many reminder triggers fired for that prayer today (primary/escalations/snoozes)
- `P✓` / `P·`: prayed marked for that prayer today, or not yet

## Developer notes (optional)

- Feature flags:
  - Enable testing UI (shows “Test popup in 10s” and the Settings “Testing” section):

```bash
NAMAZ_REMINDER_TEST_UI=1 swift run --disable-sandbox NamazReminderMenuBar
```

- Logs (for crash debugging):
  - Disabled by default
  - Enable with:

```bash
NAMAZ_REMINDER_LOG=1 swift run --disable-sandbox NamazReminderMenuBar
```

  - Log file: `~/Library/Application Support/NamazReminder/app.log`
  - Includes basic lifecycle logs and logs around opening Settings.

- Run without building `dist/` (fast dev loop):

```bash
swift run --disable-sandbox NamazReminderMenuBar
```

- CLI verification:

```bash
swift run --disable-sandbox NamazReminderCLI
```

- Settings file:
  - Prefers Application Support; falls back to `.namaz-reminder/settings.json` in repo.
- Audio override:
  - `NAMAZ_REMINDER_ADHAN_PATH=/full/path/to/adhan.mp3`
- Key folders:
  - `Sources/NamazCore` (core logic)
  - `Sources/NamazReminderMenuBar` (menu bar app)
  - `Sources/NamazReminderCLI` (CLI tool)

## License

This project is released under the MIT License (see `LICENSE`). You are free to use, copy, modify, and share it.

Original goal of this repo:
- A fully local, personal macOS reminder app to help the original author remember adhan/reminder times and stay motivated to pray (Namaz).

Note about the bundled adhan audio:
- The audio file in `Resources/Audio/` has its own attribution/license described in `Resources/Audio/ATTRIBUTION.md`.
