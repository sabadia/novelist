# 0011. The Flutter app: one code base, a shadcn look, bundled fonts

**Status:** accepted and built. The app shipped with releases 1.2.0 and 1.3.0 for web, Windows, macOS, Linux, Android and iOS; the screens,
the Admin area, the English and Bangla interface and the accessibility work are in. Where a statement below was not checked on a platform it
says so, and [the app guide](../guides/app.md#what-is-not-verified) lists what is still unchecked.

## Context
Novelist has a REST API and a command line. People who write novels need an app: every feature visible, all configuration reachable
from the app, light and dark following the system, a classic black-and-white look that can take any accent colour, and both English
and Bangla, on every platform they use.

## Decision
- **One Flutter app** in `app/` of this repository, for web, macOS, Windows, Linux, Android and iOS. One repository means one version
  train and one contract: a change to the API and the app that uses it land together.
- **Look:** the `shadcn_ui` package (a port of shadcn/ui) on `ShadApp.router`. Mode follows the system by default. The accent
  defaults to the operating system's accent colour where there is one (the `system_theme` package), else classic monochrome (zinc);
  it can be a shadcn preset or any colour the person picks. A chosen colour is moved towards white or black only as far as needed so a
  button reads at 3:1 against the page and its label at 4.5:1; error colours never change. Settings are saved per device, and a
  damaged saved value falls back to the default instead of stopping the app.
- **State and routing:** Riverpod (hand-written providers: code generation was dropped because its lint plugin conflicts with
  `custom_lint` and it adds a build step) and `go_router`.
- **API client:** generated from `openapi/openapi.json` with the pinned OpenAPI Generator (`dart-dio`, built_value), committed in
  `app/packages/novelist_client`, regenerated and compared in CI. The json_serializable flavour was tried and rejected: its generated
  code failed to format under `build_runner` with the current Dart.
- **Editor:** scene prose is plain text, so the editor is Flutter's own text input, not a rich-text package (the candidates either
  lack web and desktop support or are pre-1.0, and a rich-text model risks Bangla input problems for no gain).
- **Fonts are bundled, never fetched:** Inter for Latin, Noto Sans Bengali for interface Bangla and as the fallback for every text
  style, Noto Serif Bengali for reading. All are variable fonts under the SIL Open Font License; the licences are next to them in
  `app/assets/fonts`. Without an explicit fallback a web build downloads fonts from a Google server at run time, which fails offline
  and tells a third party what is being written.
- **Release:** builds for every platform attached to the GitHub release with checksums and attestations. The desktop and iOS builds are unsigned;
  signed builds are a later step because they need paid certificates and accounts. The Android APK is signed with the project's own key. The web build
  is served by the API image.

## What was checked about Bangla
- **Shaping works in the Flutter text engine on macOS:** conjuncts (ক্ষ, জ্ঞ, ত্র, শ্রী, ঙ্গ) are drawn as single glyphs in both Noto
  fonts; a test fails if their width equals the sum of their parts. A rendered page with mixed English and Bangla in the interface
  font, the Bangla font and the reading serif looked right (inspected by eye, not kept as a golden: pixel goldens differ between
  operating systems).
- **Not checked, and to be checked in the end-to-end suite and by hand:** the same on Windows, Linux, Android, iOS and in the web
  build; typing Bangla with each platform's keyboard (input methods); selection and caret movement across conjuncts; line breaking in
  long paragraphs; that a web build makes no request to another host.

## Consequences
- About 2.3 MB of fonts ship in every build. The web build is large (the renderer is about 40 MB unpacked), which a size budget in CI
  will watch.
- The app depends on a third-party port of shadcn. Its components live behind `lib/design`, so a replacement would touch one folder.
- A pull request that changes the API must also commit the regenerated client, which needs Java and Node locally.

## Revisit when
The shadcn port lacks a component we need and cannot be extended; Bangla input is unreliable on a platform; the web build's size
makes first load unacceptable; or the generated client cannot be kept compiling.
