#!/usr/bin/env bash
# Generate the Dart (dio, built_value) client the app uses from openapi/openapi.json, into
# app/packages/novelist_client, and prove it compiles. The result is committed, so app developers
# need neither Java nor Node; CI regenerates it and fails if the committed copy is out of date.
#
#   scripts/generate_app_client.sh
#
# Needs Java, Node and the Dart SDK. The generator version is pinned in clients/dart/openapitools.json,
# so a new release of the generator cannot change the output by itself. The generated code has unused
# imports (warnings); an analyzer *error* fails the script.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
out="$root/app/packages/novelist_client"
rm -rf "$out"

cd "$root/clients/dart"
# The generator jar is downloaded from Maven Central on first use, which sometimes answers 429 (rate
# limit) to a shared CI address; try again a few times, waiting longer each time.
for attempt in 1 2 3 4 5; do
  if npx --yes @openapitools/openapi-generator-cli@2.44.1 generate \
    -i "$root/openapi/openapi.json" -g dart-dio -o "$out" \
    --global-property=apiTests=false,modelTests=false,apiDocs=false,modelDocs=false \
    --additional-properties=pubName=novelist_client; then
    break
  fi
  if [ "$attempt" = 5 ]; then
    echo "The generator failed five times." >&2
    exit 1
  fi
  echo "Generator failed (attempt $attempt); retrying in $((attempt * 30)) seconds." >&2
  rm -rf "$out"
  sleep $((attempt * 30))
done

cd "$out"
dart pub get
dart run build_runner build --delete-conflicting-outputs
dart analyze --no-fatal-warnings
rm -f pubspec.lock README.md git_push.sh .travis.yml
rm -rf .dart_tool
echo "The generated Dart client compiles: $out"
