import 'package:flutter/material.dart';
import 'package:flutter_map_maplibre/flutter_map_maplibre.dart';
import 'package:http/http.dart' as http;
import 'package:maplibre/maplibre.dart';
import 'package:url_launcher/url_launcher.dart';

import '../maps/offline_map_config.dart';
import '../maps/offline_map_network.dart';
import '../maps/preptorum_map_style.dart';

/// Vector basemap from a local PMTiles archive, under the Flutter markers.
class OfflineMapLayer extends StatefulWidget {
  const OfflineMapLayer({super.key, required this.config});

  final OfflineMapConfig config;

  @override
  State<OfflineMapLayer> createState() => _OfflineMapLayerState();
}

class _OfflineMapLayerState extends State<OfflineMapLayer> {
  String? _style;
  bool _dark = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (_style == null || dark != _dark) {
      _dark = dark;
      _load(dark);
    }
  }

  Future<void> _load(bool dark) async {
    final base = Uri.base;
    OfflineMapNetwork.begin(hosts: widget.config.allowedHosts(base));
    // Log and refuse foreign hosts. Do not intercept allowed requests:
    // PMTiles needs the map library's own HTTP Range reads.
    MapLibreNetwork.requestTransform = (url, kind) {
      if (!OfflineMapNetwork.allow(url)) {
        debugPrint('[offline-map] blocked $url');
        return const RequestChange(url: 'offline-map-blocked://foreign');
      }
      debugPrint('[offline-map] $url');
      return null;
    };
    final labels = await _exists(
      widget.config.resolve(
        '${widget.config.glyphsUrl}/Noto Sans Regular/0-255.pbf',
        base,
      ),
    );
    final sprites = await _exists(
      Uri.parse('${widget.config.spriteUrl(base, dark: dark)}.json'),
    );
    if (!mounted || dark != _dark) return;
    setState(() {
      _style = PreptorumMapStyle.build(
        config: widget.config,
        base: base,
        dark: dark,
        labels: labels,
        sprites: sprites,
      );
    });
  }

  Future<bool> _exists(Uri url) async {
    if (!OfflineMapNetwork.allow(url.toString())) return false;
    try {
      final response = await http.get(url);
      return response.statusCode == 200 && response.bodyBytes.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    MapLibreNetwork.requestTransform = null;
    OfflineMapNetwork.end();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = _style;
    if (style == null) {
      return const ColoredBox(color: Color(0x00000000));
    }
    return SizedBox.expand(
      child: MapLibreLayer(
        style: MapStyle.json(style),
        systemFonts: false,
        localIdeographs: false,
        onError: (event) =>
            debugPrint('[offline-map] error ${event.kind} ${event.message}'),
      ),
    );
  }
}

/// Always-visible offline basemap credit.
class OfflineMapAttribution extends StatelessWidget {
  const OfflineMapAttribution({super.key});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall;
    return Material(
      color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.86),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            InkWell(
              onTap: () => launchUrl(
                Uri.parse('https://www.openstreetmap.org/copyright'),
                mode: LaunchMode.externalApplication,
              ),
              child: Text('© OpenStreetMap contributors', style: style),
            ),
            Text(' · Protomaps', style: style),
          ],
        ),
      ),
    );
  }
}
