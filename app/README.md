# Novelist app

The Flutter app for [Novelist](../README.md): web, macOS, Windows, Linux, Android and iOS from one code
base. It talks to a Novelist server over the REST API in `../openapi/openapi.json`.

```sh
cd app
flutter pub get
flutter analyze && flutter test
flutter run -d chrome        # or macos, windows, linux, an emulator
```

Layout: `lib/core` (routing, networking, storage), `lib/design` (theme and shared widgets),
`lib/features/<area>` (one folder per area of the product), `lib/l10n` (English and Bangla strings).

Status: skeleton. The plan and progress are in the repository's issues (milestones F0 to F8).

