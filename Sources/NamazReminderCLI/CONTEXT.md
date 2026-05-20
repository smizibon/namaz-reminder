# NamazReminderCLI (context)

Command-line verification tool.

Purpose:
- Print prayer times for the selected city (default Dhaka)
- Print a preview of reminder schedule times using persisted settings

Used to validate calculation/scheduling without needing the macOS UI running.

Key files:
- `main.swift`: CLI entry point + argument parsing

Useful flags:
- `--print-settings-path`: prints the resolved settings.json path
- `--reset-settings`: resets settings.json back to defaults
