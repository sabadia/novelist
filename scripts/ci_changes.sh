#!/usr/bin/env bash
# Decide which halves of CI a change needs. Reads the changed paths on stdin, one per line, and
# prints `backend=true|false` and `app=true|false`, ready for $GITHUB_OUTPUT.
#
# The rule fails safe: a file runs the backend unless it is known to belong to the app alone, so a
# new or unexpected file is never left untested.
set -euo pipefail

# Records that travel with almost every commit and that no job reads.
neutral='^\.intentline/'
# Nothing the backend is built or tested from.
app_only='^(app/|clients/|scripts/generate_app_client\.sh$|\.github/actions/setup-flutter/)'
# Everything the app is built or tested from: its own files, the contract its client is generated
# from, and the CI definition itself.
app_inputs='^(app/|clients/|openapi/|scripts/generate_app_client\.sh$|scripts/ci_changes\.sh$|\.github/actions/|\.github/workflows/ci\.yml$)'

files=$(cat)
if [[ -z "${files//[[:space:]]/}" ]]; then
  printf 'backend=true\napp=true\n' # nothing to go by: run everything
  exit 0
fi

files=$(grep -Ev "$neutral" <<<"$files" || true)
backend=false
app=false
if [[ -n "$files" ]] && grep -Evq "$app_only" <<<"$files"; then backend=true; fi
if grep -Eq "$app_inputs" <<<"$files"; then app=true; fi
printf 'backend=%s\napp=%s\n' "$backend" "$app"
