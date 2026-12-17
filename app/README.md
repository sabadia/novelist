# Novelist app

The Flutter app for [Novelist](../README.md): **web, Windows, macOS, Linux, Android and iOS** from one code base.
It is a client of a Novelist server and talks to it only through the REST API described by
[`../openapi/openapi.json`](../openapi/openapi.json). Using it is described in the
[app guide](https://novelist.slog.cloud/guides/app/); this page is for people working on it.

## Run it

You need Flutter **3.50.3** (the version CI uses) and a Novelist server to sign in to
([Getting started](https://novelist.slog.cloud/getting-started/)).

```sh
cd app
flutter pub get
flutter run -d chrome        # or macos, windows, linux, an emulator or a device
```

On the first screen enter the server's address and a token or a pairing code.

## Check it

```sh
flutter analyze
dart format --output=none --set-exit-if-changed lib/core lib/design lib/features lib/l10n/l10n.dart lib/app.dart lib/main.dart test integration_test
flutter test                       # about 600 widget and unit tests; add --coverage for a report
```

| What | Where |
|---|---|
| Widget and unit tests, on a fake server | `test/` (`test/support` has the harness, `FakeServer` and fixtures) |
| Every screen at phone width, in English and Bangla, at large text sizes | `test/layout_sweep_test.dart` |
| Accessibility: named controls, target sizes, contrast, light and dark | `test/a11y_test.dart`, `test/design/accent_test.dart` |
| Keyboard: every control has a Tab stop and Enter or Space presses it | `test/keyboard_test.dart` |
| English and Bangla strings stay in step | `test/l10n_test.dart` |
| Every API operation has an entry in the app's feature map | `test/feature_map_test.dart` against `lib/feature_map.dart` |
| **The app against a real API, worker and database** | `integration_test/real_server_test.dart`, run by [`scripts/e2e_app.sh`](../scripts/e2e_app.sh) |

The end-to-end run needs an empty throwaway PostgreSQL with pgvector: `NOVELIST_DATABASE_URL=... scripts/e2e_app.sh`
(default device `flutter-tester`; CI uses `linux` under a virtual screen). It calls no model.

## Layout

```text
lib/
  main.dart, app.dart     start-up and the root widget
  core/                   routing, networking and the generated client's wrapper, errors, the server-sent-event
                          follower, locale and preferences
  design/                 the theme (accent, light and dark), shared widgets (loading, empty and error states,
                          Pressable), contrast helpers, typography
  features/<area>/        auth, shell, novels, manuscript, jobs, bible, canon, review, branches, exports,
                          spend, admin, adult, settings
  l10n/                   app_en.arb and app_bn.arb, and the generated localizations
  feature_map.dart        which screen covers which API operation
packages/novelist_client  the generated Dart client (committed; regenerate with scripts/generate_app_client.sh)
assets/fonts/             Inter, Noto Sans Bengali and Noto Serif Bengali (bundled, never fetched), with their licences
integration_test/         the real-server end-to-end test
android/ ios/ linux/ macos/ windows/ web/   the platform runners
```

## Decisions worth knowing

- **State and routing:** Riverpod (hand-written providers, no code generation) and `go_router`.
- **Look:** the `shadcn_ui` package. The mode follows the system; the accent is the system's, black and white, a
  preset or any colour (moved only as far as needed to stay readable).
- **API client:** generated from the OpenAPI contract, committed, regenerated and compared in CI.
- **Editor:** scene prose is plain text in a `ShadTextarea`; there is no rich-text editor.
- **Fonts are bundled** so a web build never contacts a third party and Bangla renders without the device's fonts.
- **Release:** the apps are built by the release workflow for every platform; the desktop and iOS builds are
  unsigned and the Android APK is signed with the project's key
  ([Downloads and releases](https://novelist.slog.cloud/releases/)).

The reasoning, and what was and was not checked about Bangla, is in
[ADR 0011](../documentation/adr/0011-flutter-app.md).

## Adding or changing a screen

1. Put it under `lib/features/<area>`; use `AsyncView` for loading, empty and error states so they are consistent.
2. Add the strings to **both** `app_en.arb` and `app_bn.arb` (`flutter gen-l10n`); `l10n_test.dart` fails otherwise.
3. Name every icon button (`semanticLabel`), use `Pressable` instead of a bare `GestureDetector`, and add the
   screen to the sweeps in `test/layout_sweep_test.dart` and `test/a11y_test.dart`.
4. If it covers an API operation, add it to `lib/feature_map.dart`.
5. Test it against `FakeServer` and, if it talks to the server in a new way, extend `integration_test`.
