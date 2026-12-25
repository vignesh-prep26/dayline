# Dayline

Six-track daily tracker for 2027. Flutter app for Android, built for personal use.

Tracks: FMGE subjects, trading concepts, trading career (with trade journal), family,
health and mind, social media output. Each track has an editable 2027 goal, "a good
week", a daily entry (what you did, minutes, 1-5 rating, note), and a streak.

- Everything is stored locally on the phone as JSON. No account, works offline.
- Settings exports a full JSON backup, entries CSV, and trades CSV through the share sheet.
- The app checks `version.json` in this repo at launch and offers the new APK when a
  higher build number is published.

## Build

```
flutter pub get
flutter build apk --release
```

Release signing reads `android/key.properties` (not in the repo). The keystore lives at
`keys/dayline-release.jks`; the store password is in the vault entry
"Dayline release keystore". Losing the keystore means future updates cannot be installed
over this app, only as a new app id.

## Layout

- `lib/data.dart` - models, local storage, streaks, CSV/JSON export
- `lib/meta.dart` - track definitions (names, hints, colours, social formats)
- `lib/pages/` - today, track detail, trade journal, family, health, settings
- `lib/widgets/` - shared cards and the quick log sheet
- `lib/update.dart` - version.json check
