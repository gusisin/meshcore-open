/// Configurable offline PMTiles basemap. Hidden unless a URL is set.
class OfflineMapConfig {
  const OfflineMapConfig({
    required this.pmtilesUrl,
    required this.glyphsUrl,
    required this.spritesUrl,
  });

  /// Same-origin or absolute URL of the `.pmtiles` archive.
  final String pmtilesUrl;

  /// Base URL of glyph folders. The style requests
  /// `{glyphsUrl}/{fontstack}/{range}.pbf`.
  final String glyphsUrl;

  /// Base URL of sprite folders. The style requests
  /// `{spritesUrl}/v4/light` and `{spritesUrl}/v4/dark` (plus `.json` / `.png`).
  final String spritesUrl;

  static const sourceId = 'offline_pmtiles';

  static const preptorumDefaults = OfflineMapConfig(
    pmtilesUrl: '/maps/uk.pmtiles',
    glyphsUrl: '/maps/assets/fonts',
    spritesUrl: '/maps/assets/sprites',
  );

  static OfflineMapConfig? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final pmtiles = raw['pmtilesUrl'];
    if (pmtiles is! String || pmtiles.trim().isEmpty) return null;
    final glyphs = raw['glyphsUrl'];
    final sprites = raw['spritesUrl'];
    return OfflineMapConfig(
      pmtilesUrl: pmtiles.trim(),
      glyphsUrl: glyphs is String && glyphs.trim().isNotEmpty
          ? glyphs.trim()
          : preptorumDefaults.glyphsUrl,
      spritesUrl: sprites is String && sprites.trim().isNotEmpty
          ? sprites.trim()
          : preptorumDefaults.spritesUrl,
    );
  }

  /// Resolves a configured path against [base], usually the page origin.
  Uri resolve(String url, Uri base) => base.resolve(url);

  String glyphsTemplate(Uri base) =>
      '${_trimSlash(resolve(glyphsUrl, base))}/{fontstack}/{range}.pbf';

  String spriteUrl(Uri base, {required bool dark}) =>
      '${_trimSlash(resolve(spritesUrl, base))}/v4/${dark ? 'dark' : 'light'}';

  String pmtilesSourceUrl(Uri base) => 'pmtiles://${resolve(pmtilesUrl, base)}';

  /// Hosts the offline style is allowed to request. Relative URLs use [base].
  Set<String> allowedHosts(Uri base) {
    return {
      for (final url in [pmtilesUrl, glyphsUrl, spritesUrl])
        resolve(url, base).host,
    }..removeWhere((host) => host.isEmpty);
  }

  static String _trimSlash(Uri uri) {
    final text = uri.toString();
    return text.endsWith('/') ? text.substring(0, text.length - 1) : text;
  }
}
