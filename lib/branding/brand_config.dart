import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/custom_theme.dart';
import 'brand_presets.dart';
import 'brand_config_fetch_stub.dart'
    if (dart.library.js_interop) 'brand_config_fetch_web.dart';

/// Install-time look. Empty by default so the stock MeshCore theme is unchanged.
class BrandConfig {
  const BrandConfig({
    this.appName,
    this.theme,
    this.logoAsset,
    this.fontFamily,
  });

  static BrandConfig current = const BrandConfig();

  final String? appName;
  final CustomTheme? theme;
  final String? logoAsset;
  final String? fontFamily;

  bool get isActive =>
      appName != null ||
      theme != null ||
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
    return BrandConfig(
      appName: name.isNotEmpty ? name : config.appName,
      theme: theme.isNotEmpty ? _themeNamed(theme, config.theme) : config.theme,
      logoAsset: logo.isNotEmpty ? logo : config.logoAsset,
      fontFamily: font.isNotEmpty ? font : config.fontFamily,
    );
  }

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
    return BrandConfig(
      appName: json['appName'] as String? ?? json['title'] as String?,
      theme: theme,
      logoAsset: json['logo'] as String?,
      fontFamily: json['fontFamily'] as String?,
    );
  }

  static BrandConfig _merge(BrandConfig overlay, BrandConfig base) {
    // dart-defines win over the JSON file.
    return BrandConfig(
      appName: overlay.appName ?? base.appName,
      theme: overlay.theme ?? base.theme,
      logoAsset: overlay.logoAsset ?? base.logoAsset,
      fontFamily: overlay.fontFamily ?? base.fontFamily,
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

/// Bundled example used by `--dart-define=BRAND_THEME=preptorum`.
Future<String> loadPreptorumExample() =>
    rootBundle.loadString('assets/branding/preptorum.json');
