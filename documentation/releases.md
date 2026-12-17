# Downloads and releases

Every release is published at <https://github.com/sabadia/novelist/releases> and builds the same version of the
server and the apps. Versions follow [Semantic Versioning](https://semver.org/); release notes are in the
[changelog](project/changelog.md).

## What a release contains

| Artifact | Where | What it is |
|---|---|---|
| Server image | `ghcr.io/sabadia/novelist:X.Y.Z` (also `X.Y` and `latest`), `linux/amd64` and `linux/arm64` | The API, worker and operator commands in one image, with the web app inside. An SBOM and build provenance are attached |
| Python package | [PyPI `novelist`](https://pypi.org/project/novelist/) | The server, the worker and the command line. Also attached to the release as a wheel and an sdist |
| Web app | `novelist-web.zip` | The same web build the image serves, for hosting yourself with `NOVELIST_APP_DIR` |
| Linux app | `novelist-app-linux-x64-vX.Y.Z.tar.gz` | The desktop app, 64-bit |
| Windows app | `novelist-app-windows-x64-vX.Y.Z.zip` | The desktop app, 64-bit |
| macOS app | `novelist-app-macos-vX.Y.Z.dmg` and `.zip` | The desktop app |
| Android app | `novelist-app-android-vX.Y.Z.apk` | An installable package, **signed** with the project's key |
| iOS app | `novelist-app-ios-unsigned-vX.Y.Z.ipa` | **Unsigned**: it must be sideloaded |
| `SHA256SUMS` | The release | The SHA-256 of each app file |

Apps built before 1.3.0 are not attached to those releases; use the latest.

## Verify what you downloaded

=== "Checksum"

    ```sh
    sha256sum -c SHA256SUMS --ignore-missing       # macOS: shasum -a 256 -c SHA256SUMS --ignore-missing
    ```

    `SHA256SUMS` lists the app files (the Android, iOS, Linux, macOS and Windows files). The web zip and the
    Python package are not in it; PyPI publishes hashes for its files.

=== "Provenance (GitHub CLI)"

    The app files, `SHA256SUMS` and the image carry a build attestation that ties them to this repository's
    release workflow:

    ```sh
    gh attestation verify novelist-app-linux-x64-v1.3.0.tar.gz --repo sabadia/novelist
    gh attestation verify oci://ghcr.io/sabadia/novelist:1.3.0 --repo sabadia/novelist
    ```

    The command exits with status 0 when the file matches an attestation made by that repository.

=== "Android signature"

    ```sh
    apksigner verify --print-certs novelist-app-android-v1.3.0.apk
    ```

    The signing certificate's SHA-256 digest must be
    `7e2a97cee84a57f5c7dde63dfbfccc05258fb9257640d3522ebb6c964c7857ed`. A different digest means the APK
    was not signed with the project's key. The same key signs every release, so updates install over each
    other.

## Opening an unsigned app

The desktop and iOS builds are **not signed** yet, because that needs paid developer accounts. The operating
system therefore warns, and you open them anyway once you have checked the file as above.

| Platform | Install and first open |
|---|---|
| **macOS** | Open the `.dmg`, drag the app (named `novelist_app`) to Applications. The first time, right-click it and choose **Open** (or **System Settings → Privacy & Security → Open Anyway**) because the developer cannot be verified |
| **Windows** | Unzip anywhere and run `novelist_app.exe`. SmartScreen says "unknown publisher": choose **More info → Run anyway** |
| **Linux** | `tar -xzf novelist-app-linux-x64-*.tar.gz` and run `./novelist_app`. It needs GTK 3 and libsecret installed; without a running keyring service it cannot remember your token and says so |
| **Android** | Open the `.apk` (allow installing from that app when asked) or `adb install novelist-app-android-*.apk`. Application id `cloud.slog.novelist_app` |
| **iOS / iPadOS 15+** | An `.ipa` that is not signed cannot be installed from the App Store or TestFlight. Sideload it with a tool such as AltStore or Sideloadly, using your own Apple ID |
| **Any browser** | No install: open your server's address. The web app is served by the API |

None of the desktop apps or the iOS app has been run on real hardware by the maintainers for this release: CI
builds them on each platform, and the web build is what the end-to-end tests drive. Report what you find.

## Which server does an app work with?

An app asks the server `GET /v1/info` before it signs in. The server says the oldest app it supports
(`app.min_version`) and its API version. The app tells you to update when the server needs a newer app (`min_version`; this server's is `1.0.0`) or speaks a different API version. A server can also name a newest supported app (`max_version`), and the app then warns when it is newer; this server does not send one. You do not need to sign out and in again after an update.

## Upgrading

1. **Back up first**: [Backups and restores](guides/operating.md#backups-and-restores).
2. Server: with Compose, change `NOVELIST_VERSION` (or pull `latest`) and `docker compose up -d`; the
   `migrate` service runs before the API and worker start. With pip, `uv tool upgrade novelist` and
   `novelist db migrate`. With the repository's deploy script: `deploy/deploy.sh X.Y.Z`, which backs up, pulls,
   migrates, runs the smoke test and puts the previous image back if it fails.
3. Apps: install the new file over the old one. A web app updates when the server does.

A rollback restores the previous image but **not** the database schema; to go back past a migration, restore
the backup into an empty database. Read the changelog first: it names breaking changes.

## How releases are made

Commit titles follow [Conventional Commits](https://www.conventionalcommits.org/) and a bot keeps one release
pull request up to date with the version bump and the changelog. Merging it tags the release and the release
workflow then builds and publishes: the wheel (PyPI), the image, the web app, and the apps for each platform,
and attaches checksums and attestations. The workflow can rebuild just the apps for a tag (`apps_only`). See
[Development](development.md#releases).

## Support policy

Fixes land on `main` and in the latest `1.x` release; older releases are not patched. The `/v1` REST contract
is stable within `1.x`: CI blocks a breaking API change unless it is deliberate and labelled. The command line is
meant to stay stable too, but nothing checks its options or output automatically.
