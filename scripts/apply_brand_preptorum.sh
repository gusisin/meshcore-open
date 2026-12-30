#!/usr/bin/env bash
# Bundle the Preptorum brand for one build, or restore the stock web files.
# The default tree stays free of Preptorum trademarks.
set -euo pipefail
cd "$(dirname "$0")/.."

mode="${1:-apply}"
state=".dart_tool/brand_preptorum_backup"

restore() {
  if [[ ! -d "$state" ]]; then
    echo "No Preptorum brand backup to restore."
    return 0
  fi
  cp "$state/pubspec.yaml" pubspec.yaml
  cp "$state/index.html" web/index.html
  cp "$state/manifest.json" web/manifest.json
  cp "$state/favicon.png" web/favicon.png
  cp -a "$state/icons/." web/icons/
  rm -f web/brand.json
  rm -rf "$state"
  echo "Restored the stock MeshCore web files."
}

if [[ "$mode" == "restore" ]]; then
  restore
  exit 0
fi

if [[ "$mode" != "apply" ]]; then
  echo "Usage: $0 [apply|restore]" >&2
  exit 2
fi

if [[ -d "$state" ]]; then
  echo "Preptorum brand is already applied."
  exit 0
fi

mkdir -p "$state/icons"
cp pubspec.yaml "$state/pubspec.yaml"
cp web/index.html "$state/index.html"
cp web/manifest.json "$state/manifest.json"
cp web/favicon.png "$state/favicon.png"
cp -a web/icons/. "$state/icons/"

if ! grep -q 'brands/preptorum/' pubspec.yaml; then
  python3 - << 'PY'
from pathlib import Path
p = Path('pubspec.yaml')
text = p.read_text()
needle = '    - assets/images/\n'
insert = needle + '    - brands/preptorum/\n    - brands/preptorum/icons/\n'
if needle not in text:
    raise SystemExit('pubspec.yaml assets block not found')
p.write_text(text.replace(needle, insert, 1))
PY
fi

cp brands/preptorum/favicon.png web/favicon.png
cp brands/preptorum/icons/Icon-192.png web/icons/Icon-192.png
cp brands/preptorum/icons/Icon-512.png web/icons/Icon-512.png
cp brands/preptorum/icons/Icon-maskable-192.png web/icons/Icon-maskable-192.png
cp brands/preptorum/icons/Icon-maskable-512.png web/icons/Icon-maskable-512.png
cp brands/preptorum/brand.json web/brand.json

python3 - << 'PY'
from pathlib import Path
html = Path('web/index.html').read_text()
html = html.replace('content="MeshCore Open"', 'content="Preptorum Mesh"')
html = html.replace('<title>MeshCore Open</title>', '<title>Preptorum Mesh</title>')
html = html.replace('content="#F4F6F8"', 'content="#F7F4EF"')
html = html.replace('content="#0B1220"', 'content="#141414"')
html = html.replace('background: #F4F6F8;', 'background: #F7F4EF;')
html = html.replace('background: #0B1220;', 'background: #141414;')
html = html.replace('background: #2F6EA8;', 'background: #6B4A12;')
html = html.replace('background: #0EA5E9;', 'background: #C9A55C;')
Path('web/index.html').write_text(html)

manifest = Path('web/manifest.json').read_text()
manifest = manifest.replace('MeshCore Open', 'Preptorum Mesh')
manifest = manifest.replace('#0B1220', '#141414')
Path('web/manifest.json').write_text(manifest)
PY

echo "Applied the Preptorum brand for this build."
