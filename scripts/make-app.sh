#!/usr/bin/env bash

set -euo pipefail

swift build --disable-sandbox -c release

mkdir -p dist/NamazReminder.app/Contents/MacOS
mkdir -p dist/NamazReminder.app/Contents/Resources/Audio

cp -f .build/release/NamazReminderMenuBar dist/NamazReminder.app/Contents/MacOS/
cp -f Resources/Audio/adhan.mp3 dist/NamazReminder.app/Contents/Resources/Audio/
cp -f Resources/Audio/ATTRIBUTION.md dist/NamazReminder.app/Contents/Resources/Audio/

cat > dist/NamazReminder.app/Contents/Info.plist << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key><string>en</string>
  <key>CFBundleExecutable</key><string>NamazReminderMenuBar</string>
  <key>CFBundleIdentifier</key><string>com.smizibon.namaz-reminder</string>
  <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
  <key>CFBundleName</key><string>Namaz Reminder</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>0.1</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSUIElement</key><true/>
</dict>
</plist>
PLIST

chmod +x dist/NamazReminder.app/Contents/MacOS/NamazReminderMenuBar
