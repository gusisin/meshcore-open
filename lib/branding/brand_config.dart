import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../maps/offline_map_config.dart';
import '../models/custom_theme.dart';
import 'brand_presets.dart';
import 'brand_config_fetch_stub.dart'
    if (dart.library.js_interop) 'brand_config_fetch_web.dart';

/// Install-time look. Empty by default so the stock MeshCore theme is unchanged.
class BrandConfig {
  const BrandConfig({
    this.appName,
    this.theme,
    this.lightTheme,
    this.darkTheme,
    this.logoAsset,
    this.logoAssetLight,
    this.fontFamily,
    this.offlineMap,
    this.preferOfflineMap = false,
    this.zeroInfrastructure = false,
  });

  static BrandConfig current = const BrandConfig();

  final String? appName;
  final CustomTheme? theme;

  /// Light and dark pair. When both are set, the install follows the
  /// user's light/dark setting instead of locking to one brightness.
  final CustomTheme? lightTheme;
  final CustomTheme? darkTheme;
  final String? logoAsset;

  /// Wordmark for light surfaces. [logoAsset] is used on dark surfaces.
  final String? logoAssetLight;
  final String? fontFamily;

  /// Offline PMTiles basemap. Null hides the option.
  final OfflineMapConfig? offlineMap;

  /// When true, the stock automatic raster choice opens the offline map.
  final bool preferOfflineMap;

  /// Drive / no-internet install. Third-party network calls stay off.
  final bool zeroInfrastructure;

  bool get isPreptorum =>
      theme?.id == BrandPresets.preptorumId ||
      darkTheme?.id == BrandPresets.preptorumId;

  /// Preptorum builds and zero-infrastructure installs make no third-party
  /// network calls unless a later change turns one back on.
  bool get restrictThirdPartyNetwork => zeroInfrastructure || isPreptorum;

  bool get hideMeshCoreLogos => isPreptorum;

  bool get hasPairedThemes => lightTheme != null && darkTheme != null;

  bool get isActive =>
      appName != null ||
      theme != null ||
      lightTheme != null ||
      darkTheme != null ||
      logoAsset != null ||
      fontFamily != null;

  String titleOr(String fallback) =>
      (appName != null && appName!.trim().isNotEmpty)
      ? appName!.trim()
      : fallback;

  /// Loads dart-defines, then on web a same-origin `brand.json` or `config.json`.
  static Future<BrandConfig> load() async {
    var config = _fromDefines();
    if (kIsWeb) {
      final remote = await fetchBrandJson();
      if (remote != null) {
        config = _merge(config, _fromJson(remote));
      }
    }
    current = config;
    return config;
  }

  static BrandConfig _fromDefines() {
    const raw = String.fromEnvironment('BRAND_CONFIG');
    var config = raw.isEmpty ? const BrandConfig() : _fromJson(_decode(raw));
    const name = String.fromEnvironment('BRAND_NAME');
    const theme = String.fromEnvironment('BRAND_THEME');
    const logo = String.fromEnvironment('BRAND_LOGO');
    const font = String.fromEnvironment('BRAND_FONT');
    final named = theme.isNotEmpty ? theme : null;
    final resolved = named != null
        ? _themeNamed(named, config.theme)
        : config.theme;
    final pair = named != null && BrandPresets.isPreptorum(named);
    return BrandConfig(
      appName: name.isNotEmpty
          ? name
          : (config.appName ?? (pair ? 'Mesh Client' : null)),
      theme: resolved,
      lightTheme: pair ? BrandPresets.preptorumLight : config.lightTheme,
      darkTheme: pair ? BrandPresets.preptorum : config.darkTheme,
      logoAsset: logo.isNotEmpty
          ? logo
          : (config.logoAsset ?? (pair ? _preptorumLogoDark : null)),
      logoAssetLight:
          config.logoAssetLight ?? (pair ? _preptorumLogoLight : null),
      fontFamily: font.isNotEmpty
          ? font
          : (config.fontFamily ?? (pair ? 'Segoe UI' : null)),
      offlineMap:
          config.offlineMap ??
          (pair ? OfflineMapConfig.preptorumDefaults : null),
      preferOfflineMap: config.preferOfflineMap || pair,
      zeroInfrastructure: config.zeroInfrastructure || pair,
    );
  }

  static const _preptorumLogoDark = 'brands/preptorum/logo-light.png';
  static const _preptorumLogoLight = 'brands/preptorum/logo-navy.png';

  static BrandConfig _fromJson(Map<String, dynamic>? json) {
    if (json == null) return const BrandConfig();
    final themeName = json['theme'] as String?;
    CustomTheme? theme;
    if (json['background'] is String && json['accent'] is String) {
      theme = CustomTheme(
        id: '${CustomTheme.presetIdPrefix}${themeName ?? 'brand'}',
        name: (json['themeName'] as String?) ?? themeName ?? 'Brand',
        background:
            parseHexColor(json['background']) ?? const Color(0xFF0B1220),
        accent: parseHexColor(json['accent']) ?? const Color(0xFF0EA5E9),
      );
    } else if (themeName != null && themeName.isNotEmpty) {
      theme = _themeNamed(themeName, null);
    }
    final pair = themeName != null && BrandPresets.isPreptorum(themeName);
    CustomTheme? lightTheme;
    CustomTheme? darkTheme;
    if (pair) {
      lightTheme = BrandPresets.preptorumLight;
      darkTheme = BrandPresets.preptorum;
      theme ??= BrandPresets.preptorum;
    }
    if (json['lightBackground'] is String && json['lightAccent'] is String) {
      lightTheme = CustomTheme(
        id: BrandPresets.preptorumLightId,
        name: 'Preptorum Light',
        background:
            parseHexColor(json['lightBackground']) ?? const Color(0xFFF7F4EF),
        accent: parseHexColor(json['lightAccent']) ?? const Color(0xFF6B4A12),
      );
    }
    return BrandConfig(
      appName:
          json['appName'] as String? ??
          json['title'] as String? ??
          (pair ? 'Mesh Client' : null),
      theme: theme,
      lightTheme: lightTheme,
      darkTheme: darkTheme,
      logoAsset: json['logo'] as String?,
      logoAssetLight: json['logoLight'] as String?,
      fontFamily: json['fontFamily'] as String?,
      offlineMap:
          OfflineMapConfig.fromJson(json['offlineMap']) ??
          (pair ? OfflineMapConfig.preptorumDefaults : null),
      preferOfflineMap: pair || json['offlineMap'] is Map,
      zeroInfrastructure:
          pair ||
          json['zeroInfrastructure'] == true ||
          json['offlineOnly'] == true,
    );
  }

  static BrandConfig _merge(BrandConfig overlay, BrandConfig base) {
    // dart-defines win over the JSON file.
    return BrandConfig(
      appName: overlay.appName ?? base.appName,
      theme: overlay.theme ?? base.theme,
      lightTheme: overlay.lightTheme ?? base.lightTheme,
      darkTheme: overlay.darkTheme ?? base.darkTheme,
      logoAsset: overlay.logoAsset ?? base.logoAsset,
      logoAssetLight: overlay.logoAssetLight ?? base.logoAssetLight,
      fontFamily: overlay.fontFamily ?? base.fontFamily,
      offlineMap: overlay.offlineMap ?? base.offlineMap,
      preferOfflineMap: overlay.preferOfflineMap || base.preferOfflineMap,
      zeroInfrastructure: overlay.zeroInfrastructure || base.zeroInfrastructure,
    );
  }

  static CustomTheme? _themeNamed(String name, CustomTheme? fallback) {
    return BrandPresets.byId(name) ?? fallback;
  }

  static Map<String, dynamic>? _decode(String raw) {
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }
}

/// Example brand file. It is bundled only when the preptorum preset is applied.
Future<String> loadPreptorumExample() =>
    rootBundle.loadString('brands/preptorum/brand.json');
