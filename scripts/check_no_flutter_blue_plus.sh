#!/usr/bin/env bash
# Fail if flutter_blue_plus (direct or transitive) is declared or resolved.
# flutter_blue_plus requires a paid commercial licence for for-profit use.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
failed=0

check_file() {
  local file="$1"
  if [[ ! -f "$file" ]]; then
    return 0
  fi
  if grep -Eiq 'flutter_blue_plus' "$file"; then
    echo "error: $file mentions flutter_blue_plus:" >&2
    grep -Ein 'flutter_blue_plus' "$file" >&2 || true
    failed=1
  fi
}

check_file "$root/pubspec.yaml"
check_file "$root/pubspec.lock"
check_file "$root/pubspec_overrides.yaml"

if [[ "$failed" -ne 0 ]]; then
  echo "flutter_blue_plus must not appear in pubspec.yaml or pubspec.lock." >&2
  exit 1
fi

echo "No flutter_blue_plus packages in pubspec.yaml or pubspec.lock."
