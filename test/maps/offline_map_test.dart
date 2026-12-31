import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/branding/brand_config.dart';
import 'package:meshcore_open/maps/offline_map_config.dart';
import 'package:meshcore_open/maps/offline_map_network.dart';
import 'package:meshcore_open/maps/preptorum_map_style.dart';

void main() {
  tearDown(() {
    BrandConfig.current = const BrandConfig();
    OfflineMapNetwork.end();
    OfflineMapNetwork.requested.clear();
  });

  test('stock config hides the offline map', () {
    expect(BrandConfig.current.offlineMap, isNull);
    expect(OfflineMapConfig.fromJson(null), isNull);
  });

  test('offline style requests only the configured local origin', () {
    const config = OfflineMapConfig.preptorumDefaults;
    final base = Uri.parse('http://127.0.0.1:8193/');
    final style =
        jsonDecode(
              PreptorumMapStyle.build(
                config: config,
                base: base,
                dark: true,
                labels: true,
                sprites: true,
              ),
            )
            as Map<String, dynamic>;

    expect(
      style['glyphs'],
      'http://127.0.0.1:8193/maps/assets/fonts/{fontstack}/{range}.pbf',
    );
    expect(
      style['sprite'],
      'http://127.0.0.1:8193/maps/assets/sprites/v4/dark',
    );
    final source = (style['sources'] as Map)['protomaps'] as Map;
    expect(source['url'], 'pmtiles://http://127.0.0.1:8193/maps/uk.pmtiles');

    final hosts = config.allowedHosts(base);
    expect(hosts, {'127.0.0.1'});

    OfflineMapNetwork.begin(hosts: hosts);
    final urls = <String>[
      source['url'] as String,
      (style['glyphs'] as String)
          .replaceAll('{fontstack}', 'Noto Sans Regular')
          .replaceAll('{range}', '0-255'),
      '${style['sprite']}.json',
      '${style['sprite']}.png',
    ];
    for (final url in urls) {
      final bare = url.startsWith('pmtiles://') ? url.substring(10) : url;
      expect(OfflineMapNetwork.allow(bare), isTrue, reason: bare);
    }
    expect(
      OfflineMapNetwork.allow('https://tile.openstreetmap.org/1/0/0.png'),
      isFalse,
    );
    expect(
      OfflineMapNetwork.allow('https://cdn.jsdelivr.net/npm/maplibre'),
      isFalse,
    );
    expect(OfflineMapNetwork.foreignRequests(), isNotEmpty);
  });

  test('light and dark styles use the Protomaps v4 source layers', () {
    final base = Uri.parse('http://127.0.0.1:8193/');
    for (final dark in [false, true]) {
      final style =
          jsonDecode(
                PreptorumMapStyle.build(
                  config: OfflineMapConfig.preptorumDefaults,
                  base: base,
                  dark: dark,
                  labels: false,
                  sprites: false,
                ),
              )
              as Map<String, dynamic>;
      expect(style.containsKey('glyphs'), isFalse);
      final layers = (style['layers'] as List).cast<Map>();
      final sourceLayers = {
        for (final layer in layers)
          if (layer['source-layer'] != null) layer['source-layer'],
      };
      expect(
        sourceLayers,
        containsAll(['earth', 'water', 'roads', 'buildings']),
      );
    }
  });
}
