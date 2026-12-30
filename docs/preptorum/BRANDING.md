# Install-time branding

The stock MeshCore Open look stays the default. Branding is off unless one of these is set.

## dart-defines

```bash
flutter build web --dart-define=BRAND_THEME=preptorum --dart-define=BRAND_NAME="Preptorum Mesh"
```

| Define | Meaning |
|---|---|
| `BRAND_THEME` | Named theme: a built-in preset (`ocean`, `forest`, …) or `preptorum` |
| `BRAND_NAME` | Window / about title |
| `BRAND_LOGO` | Asset path for the about-screen logo |
| `BRAND_FONT` | Bundled font family (the stock fonts are Inter and JetBrains Mono) |
| `BRAND_CONFIG` | JSON object with the same keys as `brand.json` |

## Web `brand.json` / `config.json`

On web the app also reads a same-origin `brand.json`, then `config.json`. Missing files are ignored. dart-defines override the file.

```json
{
  "appName": "Preptorum Mesh",
  "theme": "preptorum",
  "background": "#0B1F3A",
  "accent": "#2BB3A8",
  "logo": "assets/images/mesh-icon.png",
  "fontFamily": "Inter"
}
```

`theme` uses the existing custom-theme system (name + background + accent). `preptorum` is an example preset (navy/teal placeholders). A user can still pick another theme in Settings; that choice wins over the install default.

See `assets/branding/preptorum.json` and `web/brand.json.example`.
