# Offline map (on this drive)

The stock build hides this basemap. It appears when `offlineMap.pmtilesUrl` is set in `config.json` or `brand.json`, and the Preptorum preset turns it on with these defaults:

| Setting | Default |
|---|---|
| PMTiles | `/maps/uk.pmtiles` |
| Glyphs | `/maps/assets/fonts/{fontstack}/{range}.pbf` |
| Sprites | `/maps/assets/sprites/v4/light` and `/maps/assets/sprites/v4/dark` |

Map those paths to the drive archive and the `basemaps-assets` folder (`fonts/` and `sprites/`). The archive is read with HTTP Range requests. The server must support Range.

The Local / Online / Both control still chooses node markers. The basemap is chosen in Settings → Raster Tile Source → Offline map (on this drive). On a Preptorum build, the automatic raster choice opens that offline map.

Light and dark follow the app appearance. If the glyph file is missing, place labels stay off. The map always shows `© OpenStreetMap contributors` (linked to the OSM copyright page) and `Protomaps`.

Web is the supported target for this change. The MapLibre runtime is served from `mln/` in the web build, not from a CDN. Android, iOS, Windows, and Linux can use the same Flutter MapLibre layer, but they have not been run here. The MapLibre package requires macOS 14.3, and the macOS app targets that version.

`scripts/vendor_maplibre_web.sh` downloads `@maplibre/native-ffi` and `@maplibre/native-ffi-runtime-webgl` 0.202612.5 (BSD-2-Clause) into the ignored `web/mln/` folder before a web build.
