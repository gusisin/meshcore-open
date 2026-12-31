#!/usr/bin/env python3
"""Fail if THIRD-PARTY-NOTICES is missing or does not cover pubspec.lock."""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
NOTICES = ROOT / "THIRD-PARTY-NOTICES"
WEB_NOTICES = ROOT / "web" / "THIRD-PARTY-NOTICES"
LOCK = ROOT / "pubspec.lock"

REQUIRED = [
    "Copyright (c) 2025 zjs81",
    "Navideck Labs",
    "universal_ble",
    "zxing-wasm",
    "zxing-cpp",
    "Apache License",
    "Flutter SDK",
    "Dart SDK",
    "maplibre",
    "The Preptorum name and logos are not licensed under the MIT licence.",
]


def lock_names() -> list[str]:
    names = []
    for line in LOCK.read_text(encoding="utf-8").splitlines():
        m = re.match(r"^  ([A-Za-z0-9_]+):$", line)
        if m:
            names.append(m.group(1))
    return names


def main() -> int:
    problems: list[str] = []
    if not NOTICES.is_file():
        problems.append("THIRD-PARTY-NOTICES is missing")
    if not WEB_NOTICES.is_file():
        problems.append("web/THIRD-PARTY-NOTICES is missing")
    if not LOCK.is_file():
        problems.append("pubspec.lock is missing")
    if problems:
        print("\n".join(problems), file=sys.stderr)
        return 1
    text = NOTICES.read_text(encoding="utf-8")
    web = WEB_NOTICES.read_text(encoding="utf-8")
    if text != web:
        problems.append("web/THIRD-PARTY-NOTICES does not match THIRD-PARTY-NOTICES")
    for needle in REQUIRED:
        if needle.lower() not in text.lower():
            problems.append(f"notices do not mention {needle}")
    missing = [name for name in lock_names() if f"## {name} " not in text]
    if missing:
        problems.append("notices do not cover lockfile packages: " + ", ".join(missing))
    # Flutter's own NOTICES asset does not replace this file for vendored web code.
    notices_asset = ROOT / "build" / "web" / "assets" / "NOTICES"
    if notices_asset.is_file():
        asset = notices_asset.read_text(encoding="utf-8", errors="replace")
        if "zxing-wasm" not in asset and "zxing-wasm" not in text:
            problems.append("vendored zxing-wasm is not covered")
        if "native-ffi" not in asset and "MapLibre web runtime" not in text:
            problems.append("vendored mln/ MapLibre runtime is not covered")
    if problems:
        print("\n".join(problems), file=sys.stderr)
        return 1
    print(f"THIRD-PARTY-NOTICES covers {len(lock_names())} lockfile packages.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
