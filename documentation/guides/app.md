# The app

The Novelist app is a client of the [REST API](api.md), as the command line is. It runs in a browser (served by the
API itself), and has builds for Linux, Windows, macOS, Android and iOS. The screens, the English and Bangla interface, the light and dark
themes and the owner's administration area are described here. What has not been checked is listed at the
[end](#what-is-not-verified).

## A first look

![A novel's overview in the light theme](../assets/screens/overview-light.png)

The overview: progress, counts, spend and a button to write the next scenes. On a wide window the navigation is a
side bar; on a phone it is a bar at the bottom.

![The library in the dark theme](../assets/screens/library-dark.png)
![The outline in the light theme](../assets/screens/outline-light.png)
![The owner's Admin status page](../assets/screens/admin-status-dark.png)
![A novel's overview on a phone, in the dark theme](../assets/screens/phone-overview-dark.png)

*These images are rendered by the app's own tests from synthetic data, to show the look; they are not a recording
of a real server. Light and dark follow the system unless you choose.*

## Getting it

| Where | What you get |
|---|---|
| The web app | Open the server's own address in a browser. It is in the published container image from 1.3.0 on (see [the web app](operating.md#the-web-app)); `GET /v1/info` shows `features.web_app`. |
| GitHub release assets | From 1.3.0 on: `novelist-app-linux-x64-*.tar.gz`, `novelist-app-windows-x64-*.zip`, `novelist-app-macos-*.dmg` (and `.zip`), `novelist-app-android-*.apk`, `novelist-app-ios-unsigned-*.ipa`, `novelist-web.zip`, and a `SHA256SUMS` file. The app files and `SHA256SUMS` carry a build attestation (`gh attestation verify FILE --repo sabadia/novelist`). 1.3.0 is the first release with them. |
| From source | [Building the app](#building-it-yourself). |

The desktop and iOS release files are **not signed** (there is no developer account yet), so the system warns:
macOS says the developer cannot be verified (open it once with right click, Open, or in System Settings,
Privacy and Security, Open Anyway); Windows SmartScreen says "unknown publisher" (More info, Run anyway); an iOS
`.ipa` cannot be installed from the App Store or TestFlight and has to be sideloaded with a tool such as AltStore
or Sideloadly. The Android APK is signed with the project's own key, and Android asks to allow installing from
the browser or file manager you used. Check a download against `SHA256SUMS` (`sha256sum -c SHA256SUMS`).

## Signing in

The app needs a server you run (see [Getting started](../getting-started.md)) and a token or a pairing code from
its owner.

1. Enter the server's address and press **Check server**. `https://` is expected. `http://` is accepted, and for
   an address that is not this machine or a private network the app warns that the token and your writing would
   cross the network unencrypted.
2. Choose **Token** (paste the `nvl_…` token) or **Pairing code** (ten letters and digits such as `K7M2P-9QXDT`;
   it works once, within ten minutes).
3. **Remember me on this device** keeps the token in the operating system's secure storage. In a browser it is
   off by default, because the stored token is only lightly protected there; leave it off on a shared computer.

The app checks the server's version first: it tells you when the server needs a newer app, or uses an API version
this app cannot talk to. A token the server no longer accepts (revoked or expired) sends you back to this screen.
**Settings, Servers** lists the saved servers and lets you forget one. To switch, use **Switch server** in the
command palette (below), or sign out and pick a saved server on this screen.

**What your token allows.** An *owner* token sees everything and the **Admin** area. An *editor* token writes in
the novels it was granted; a *viewer* token reads them. The app hides what a role cannot do, but the server is
the authority: a forbidden action is refused with a message, never silently.

## The library and a novel

The library lists the novels your token reaches. **New novel** asks for a title, the language (English or Bangla,
fixed once chosen), the premise and a style guide. Each field shows the server's own length limit.

A novel has these tabs: **Overview** (progress, counts, spend, what is running and the next step), **Outline**
(chapters and scenes; new ones are added at the end only), **Bible** (characters, places, items, groups, rules,
arcs, plot threads and foreshadowing), **Canon** (search the established facts, state one, close or retract one),
**Read**, **Write** (edit a scene's prose and keep its revision history; saving creates a new revision, and a
change someone else made meanwhile opens a comparison instead of overwriting it), **Jobs** (the live progress of
setup, generation, repair and export, with approvals and the budget), **Review** (scenes that need review after a
change, and repairs to approve or reject), **Branches**, **Exports** (Markdown, EPUB or DOCX, downloadable for 24
hours), **Brief**, and **Spend and models** (editors and owners only: what the novel has spent, its cap, and the model tier of each
role). A viewer sees the other tabs read-only.
On a phone the same screens stack; the navigation moves to a bar at the bottom.

**Ctrl+K** (Cmd+K on a Mac) opens a command palette: go to the library or Settings, change the theme, switch
server, sign out.

### Generating

Setup asks for the number of chapters and scenes per chapter, whether to pause for your approval after the bible
and after the outline, and an optional spending limit. Writing asks which chapters, a mode (*on its own*, *pause
for approval* after each scene or chapter, or *write together*, which stops before each unwritten scene so you can
direct it or write it yourself) and an optional spending limit. A job that reaches a spending cap pauses; raise the cap and resume it. Start buttons are disabled with the
reason when the server has no model configured. Nothing the app shows during a job contains the prose: events carry
counts only.

## Explicit fiction

Only when the server has it on (`NOVELIST_ADULT_CONTENT`) **and** the owner allowed your token. Otherwise none of
this appears. Then the create dialog and the **Brief** tab gain the content settings (rating, genre, form, themes
allowed, dialect, dialogue style, the youngest age a character may have, chapter length), the outline of an explicit novel lets you plan
a **heat** level from 0 to 4 for each scene, an explicit novel carries an **18+** mark, and the first time on a
device you are asked to confirm that you are an adult. **Settings** can hide explicit novels from the library on
that device. The safety floor and its error codes are explained in [Adult fiction](adult-fiction.md); the app
turns each refusal into a plain sentence.

## Administration (owner)

The **Admin** entry exists for owner tokens only. Its sections:

- **Status:** whether a worker is running, how many jobs wait, whether any model tier is set up, the
  configuration version, and the secret-store warnings. When no worker runs or no model is set up, a slim banner
  says so on every page except Status.
- **Access:** tokens: make one (name, role, optional expiry, explicit-novel consent), see when each expires and
  which novels it reaches, change those grants, revoke. A new token's secret is shown **once**. **Pair a device**
  makes a one-time code and a QR code; the QR holds a `novelist://pair?server=…&code=…` link. The app does not open
  such links yet, so type or paste the code on the other device.
- **Providers:** the connections to model providers (kind, address, key). A key is written, never read back; the
  server needs `NOVELIST_SECRET_KEY` to keep one. A connection a saved configuration uses cannot be deleted.
- **Models:** the chain of models for each tier (the first is tried first, the rest are fallbacks), the embedding
  model, the optional safety classifier, and the statement that a model may write explicit fiction. **Check** shows
  the server's findings without saving; a configuration that cannot work is refused with its findings (the list is
  in [Operating](operating.md#model-configuration-in-the-database)). A saved configuration applies to the next job.
- **Limits:** the two rate limits.
- **Changes:** who changed which fields of the configuration (names of fields, never values).

## Appearance and language

**Settings, Appearance:** theme (system, light, dark), accent colour (the system's own, black and white, twelve
presets or a custom hex colour that is adjusted slightly if text on it would be hard to read), and density.
**Language:** System, English or Bangla for the app's own text; a novel's language is separate. These are kept on the
device only. Bangla is set in fonts bundled with the app, so it does not depend on the device's fonts.

## When something goes wrong

The app shows the server's problem in a sentence, with the request id to quote when asking the operator. The common
ones: *the server has no model configured* (an owner sets one up under Admin, Models); *no worker is running* (jobs
wait until one starts); *someone changed this elsewhere* (reload before saving again); *the export has expired*
(make a new one); rate limits (the app tells you how long to wait). The full list of codes is in the
[error reference](../reference/errors.md).

## Building it yourself

The app is in `app/` and uses Flutter 3.50.3 (the version CI uses).

```sh
cd app
flutter pub get
flutter run -d chrome            # or macos, linux, windows, an Android or iOS device
flutter test                     # the whole app suite
flutter build web --release --no-web-resources-cdn      # what the image serves
```

`app/packages/novelist_client` is generated from `openapi/openapi.json` and committed;
`scripts/generate_app_client.sh` regenerates it and CI checks it is current. `scripts/check_web_size.sh` holds the
web build to a size budget. An Android release build is signed with the key in the environment variables
`ANDROID_KEYSTORE_FILE`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` and `ANDROID_KEY_PASSWORD` or a
git-ignored `android/key.properties`; without them it uses the debug key, which is not for distribution.
Building for macOS and iOS needs a Mac with Xcode. CI compile-checks all five targets (Linux, Windows, macOS,
Android, iOS) and also builds the Android release APK.

### Releases and signing

Each release builds the web app (into the image and as `novelist-web.zip`) and the app for Linux, Windows, macOS,
Android and iOS, and attaches them with a checksum file and build provenance; the Android APK is signed with the
project's own key (the 1.3.0 APK's signing certificate was compared with the key's fingerprint). Signed desktop and store releases are a later step that needs paid
developer accounts: macOS Developer ID and notarisation, a Windows code-signing certificate, Apple TestFlight and
the Play Store. Until then the warnings above apply.

## Keyboard and accessibility

- **Everything is reachable from the keyboard.** Tab and Shift+Tab move between controls; Enter or Space presses
  the one with focus, which shows a ring. A test visits the library, Settings, every novel tab and every Admin page (not the sign-in screen or the
  dialogs) and fails if a control that answers a tap has no keyboard stop.
- **Ctrl+K** (Cmd+K on a Mac) opens the command palette: go to the library or Settings, change the theme,
  switch server, sign out. Arrow keys choose, Enter runs, Escape closes.
- **Screen readers** hear a name for every button and tab (a test fails for an unnamed one), and the selected
  state of tabs and rows.
- **Text size.** The app follows the system's text scale; every screen was laid out and checked at 100% and
  200% in English and at 100%, 150% and 200% in Bangla, on a 360 px wide phone.
- **Contrast and targets.** Text and error colours are held to a 4.5:1 contrast in every accent and in light
  and dark; tap targets are at least 24 by 24 px (WCAG 2.2 AA). Android's own guideline asks for 48 px, which
  the compact buttons do not meet.
- **Motion.** The app's own animation is the loading skeleton, which stops when the system asks for reduced motion. Components from the UI library (dialogs, sheets, toasts) have their own short transitions that are not switched off.

## What is not verified

The app has been run against a simulated server in tests, not yet against a real server by a person on each
platform. The files attached to 1.3.0 were built, checksummed and attested by the release workflow, but nobody has
installed them: the web build inside the image was only checked to be served (the page, the fallback for deep links,
the security headers, 404 for a missing file), not opened in a browser. Not checked: Windows and Linux at run time
(CI builds them); a real phone; screen readers (VoiceOver, TalkBack, NVDA); the order Tab visits things in (that
every control can be reached and pressed from the keyboard is tested, the order is Flutter's reading order and
has not been judged by a person); the Bangla wording by a native reader; text enlarged through the operating
system rather than in a test; scrolling speed on a 300-chapter novel (only lazy building is tested).
