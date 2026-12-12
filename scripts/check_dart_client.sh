#!/usr/bin/env bash
# Generate the Dart (dio) client for a Flutter app from openapi/openapi.json and prove it compiles.
#
#   scripts/check_dart_client.sh [OUTPUT_DIR]
#
# Needs Java, Node and the Dart SDK. The generator version is pinned in clients/dart/openapitools.json,
# so a new release of the generator cannot break the build by itself. The generated code has unused
# imports (warnings); an analyzer *error* fails the check.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
out="${1:-$(mktemp -d)/novelist_client}"
rm -rf "$out"

cd "$root/clients/dart"
npx --yes @openapitools/openapi-generator-cli@2.44.1 generate \
  -i "$root/openapi/openapi.json" -g dart-dio -o "$out" \
  --additional-properties=pubName=novelist_client

cd "$out"
dart pub get
dart run build_runner build
dart analyze --no-fatal-warnings
echo "The generated Dart client compiles: $out"
