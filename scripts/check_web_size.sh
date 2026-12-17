#!/usr/bin/env bash
# Fails when the Flutter web build grows past its budget. Run after
# `flutter build web --release`; the argument is the build folder.
# Measured 2026-12-17: main.dart.js 4.46 MB (1.2 MB gzipped), assets 7.3 MB.
set -euo pipefail
dir="${1:-app/build/web}"
js_max=$((5500 * 1024))        # main.dart.js, raw bytes
gz_max=$((1600 * 1024))        # main.dart.js, gzipped
assets_max=$((9500))           # assets/, kilobytes
js=$(wc -c < "$dir/main.dart.js")
gz=$(gzip -9 -c "$dir/main.dart.js" | wc -c)
assets=$(du -sk "$dir/assets" | cut -f1)
echo "main.dart.js ${js} B (budget ${js_max}), gzipped ${gz} B (budget ${gz_max}), assets ${assets} KB (budget ${assets_max})"
fail=0
[ "$js" -le "$js_max" ] || { echo "main.dart.js is over its budget"; fail=1; }
[ "$gz" -le "$gz_max" ] || { echo "main.dart.js gzipped is over its budget"; fail=1; }
[ "$assets" -le "$assets_max" ] || { echo "assets/ is over its budget"; fail=1; }
exit $fail
