import 'dart:convert';

import 'offline_map_config.dart';

/// Preptorum light and dark styles for the Protomaps basemap v4 schema.
class PreptorumMapStyle {
  PreptorumMapStyle._();

  static String build({
    required OfflineMapConfig config,
    required Uri base,
    required bool dark,
    required bool labels,
    required bool sprites,
  }) {
    final palette = dark ? _dark : _light;
    final layers = <Map<String, Object?>>[
      {
        'id': 'background',
        'type': 'background',
        'paint': {'background-color': palette.background},
      },
      _fill(
        'earth',
        'earth',
        palette.earth,
        filter: ['==', r'$type', 'Polygon'],
      ),
      _fill('landcover', 'landcover', palette.landcover),
      _fill(
        'water',
        'water',
        palette.water,
        filter: ['==', r'$type', 'Polygon'],
      ),
      {
        'id': 'water-outline',
        'type': 'line',
        'source': 'protomaps',
        'source-layer': 'water',
        'filter': ['==', r'$type', 'Polygon'],
        'paint': {
          'line-color': palette.waterOutline,
          'line-width': 1,
          'line-opacity': 0.7,
        },
      },
      _line(
        'water-river',
        'water',
        palette.water,
        1.4,
        filter: ['==', 'kind', 'river'],
      ),
      _fill('buildings', 'buildings', palette.buildings, opacity: 0.55),
      _line(
        'roads-minor',
        'roads',
        palette.roadMinor,
        1.2,
        filter: ['==', 'kind', 'minor_road'],
      ),
      _line(
        'roads-major-casing',
        'roads',
        palette.roadCasing,
        3.2,
        filter: ['==', 'kind', 'major_road'],
      ),
      _line(
        'roads-major',
        'roads',
        palette.roadMajor,
        2.2,
        filter: ['==', 'kind', 'major_road'],
      ),
      _line(
        'roads-highway-casing',
        'roads',
        palette.roadCasing,
        4.2,
        filter: ['==', 'kind', 'highway'],
      ),
      _line(
        'roads-highway',
        'roads',
        palette.roadMajor,
        3,
        filter: ['==', 'kind', 'highway'],
      ),
    ];
    if (labels) {
      layers.add({
        'id': 'places',
        'type': 'symbol',
        'source': 'protomaps',
        'source-layer': 'places',
        'filter': ['==', 'kind', 'locality'],
        'layout': {
          'text-field': [
            'coalesce',
            ['get', 'name:en'],
            ['get', 'name'],
          ],
          'text-font': ['Noto Sans Regular'],
          'text-size': 13,
        },
        'paint': {
          'text-color': palette.label,
          'text-halo-color': palette.labelHalo,
          'text-halo-width': 1.4,
        },
      });
    }

    final style = <String, Object?>{
      'version': 8,
      'name': dark ? 'Preptorum dark' : 'Preptorum light',
      'sources': {
        'protomaps': {
          'type': 'vector',
          'url': config.pmtilesSourceUrl(base),
          'minzoom': 0,
          'maxzoom': 14,
          'attribution': '© OpenStreetMap contributors · Protomaps',
        },
      },
      'layers': layers,
    };
    if (labels) {
      style['glyphs'] = config.glyphsTemplate(base);
    }
    if (sprites) {
      style['sprite'] = config.spriteUrl(base, dark: dark);
    }
    return jsonEncode(style);
  }

  static Map<String, Object?> _fill(
    String id,
    String sourceLayer,
    String color, {
    Object? filter,
    double opacity = 1,
  }) {
    return {
      'id': id,
      'type': 'fill',
      'source': 'protomaps',
      'source-layer': sourceLayer,
      'filter': ?filter,
      'paint': {'fill-color': color, 'fill-opacity': opacity},
    };
  }

  static Map<String, Object?> _line(
    String id,
    String sourceLayer,
    String color,
    double width, {
    Object? filter,
  }) {
    return {
      'id': id,
      'type': 'line',
      'source': 'protomaps',
      'source-layer': sourceLayer,
      'filter': ?filter,
      'paint': {'line-color': color, 'line-width': width},
    };
  }
}

class _Palette {
  const _Palette({
    required this.background,
    required this.earth,
    required this.landcover,
    required this.water,
    required this.waterOutline,
    required this.buildings,
    required this.roadMinor,
    required this.roadMajor,
    required this.roadCasing,
    required this.label,
    required this.labelHalo,
  });

  final String background;
  final String earth;
  final String landcover;
  final String water;
  final String waterOutline;
  final String buildings;
  final String roadMinor;
  final String roadMajor;
  final String roadCasing;
  final String label;
  final String labelHalo;
}

/// Dark slate land, brighter roads, cream labels, gold major roads.
const _dark = _Palette(
  background: '#1b2836',
  earth: '#243444',
  landcover: '#2c4038',
  water: '#163044',
  waterOutline: '#c9a55c',
  buildings: '#314454',
  roadMinor: '#9bb0c3',
  roadMajor: '#e0c07a',
  roadCasing: '#0e1822',
  label: '#f7f1e4',
  labelHalo: '#1b2836',
);

/// Cream daytime style.
const _light = _Palette(
  background: '#f7f4ef',
  earth: '#efe8dc',
  landcover: '#e4ead8',
  water: '#c5d7de',
  waterOutline: '#6b4a12',
  buildings: '#e4ddd2',
  roadMinor: '#ffffff',
  roadMajor: '#6b4a12',
  roadCasing: '#d9cbb8',
  label: '#1c1917',
  labelHalo: '#f7f4ef',
);
