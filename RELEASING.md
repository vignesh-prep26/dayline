# Releasing an update

1. Make the change, bump the version in `pubspec.yaml` (`x.y.z+N`, N must increase) and
   bump `kAppVersion` / `kAppBuild` in `lib/update.dart` to match.
2. Build: `flutter build apk --release`.
3. Publish a GitHub release `v<x.y.z>` on `vignesh-prep26/dayline` with the APK renamed
   `dayline-<x.y.z>.apk`.
4. Update `version.json` in the repo: version, buildNumber, apkUrl, releaseNotes.
5. Users get the "update available" banner the next time they open the app.

Signing: `android/key.properties` + `keys/dayline-release.jks` (both gitignored).
Vault entry "Dayline release keystore" holds the store password.
