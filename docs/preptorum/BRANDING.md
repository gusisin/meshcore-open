# Install-time branding

The stock MeshCore Open look stays the default. Branding is off unless one of these is set.

Preptorum files live in `brands/preptorum/` and are **not** listed in the default `pubspec.yaml` assets. A default build and an upstream pull request therefore ship no Preptorum logo, favicon, or manifest name.

## Preptorum build

```bash
scripts/apply_brand_preptorum.sh apply
flutter build web --release --no-web-resources-cdn --base-href / \
  --dart-define=BRAND_THEME=preptorum --dart-define=BRAND_NAME="Preptorum Mesh"
scripts/apply_brand_preptorum.sh restore
```

The apply script copies the official logos into the web favicon and manifest icons, sets the web name to Preptorum Mesh, and adds `brands/preptorum/` to the asset bundle for that build only. Restore puts the stock MeshCore web files back.

## dart-defines

| Define | Meaning |
|---|---|
| `BRAND_THEME` | Named theme: a built-in preset (`ocean`, `forest`, …) or `preptorum` |
| `BRAND_NAME` | Window / about title |
| `BRAND_LOGO` | Asset path for the wordmark on dark surfaces |
| `BRAND_FONT` | Font family. Preptorum uses Segoe UI, with the site fallback stack |
| `BRAND_CONFIG` | JSON object with the same keys as `brand.json` |

## Look

`preptorum` follows the drive and site palette:

- Dark: page `#141414`, accent `#c9a55c`
- Light: page `#f7f4ef`, accent `#6b4a12`

Those two colours go through the existing custom-theme builder. Light and dark follow the appearance setting. Cards use a 12px radius and buttons a 10px radius, matching the MeshCore drive stylesheet.

The About screen says the build is based on MeshCore Open and is not an official MeshCore release. MIT and BSD notices stay on the licences page.

## Web `brand.json` / `config.json`

On web the app also reads a same-origin `brand.json`, then `config.json`. Missing files are ignored. dart-defines override the file.

A user can still pick another theme in Settings; that choice wins over the install default.
