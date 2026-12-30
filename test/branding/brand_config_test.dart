import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/branding/brand_config.dart';
import 'package:meshcore_open/branding/brand_presets.dart';
import 'package:meshcore_open/models/custom_theme.dart';

void main() {
  test('stock look stays the default when no brand config is loaded', () {
    expect(BrandConfig.current.isActive, isFalse);
    expect(BrandConfig.current.theme, isNull);
    expect(BrandConfig.current.logoAsset, isNull);
    expect(BrandConfig.current.titleOr('MeshCore Open'), 'MeshCore Open');
  });

  test('preptorum uses the drive palette in light and dark', () {
    final dark = BrandPresets.byId('preptorum');
    expect(dark, isNotNull);
    expect(dark!.id, BrandPresets.preptorumId);
    expect(dark.background, BrandPresets.preptorum.background);
    expect(dark.accent, BrandPresets.preptorum.accent);
    expect(
      BrandPresets.preptorumLight.background,
      BrandPresets.preptorumLight.background,
    );
    expect(CustomTheme.presetById(dark.id), isNull);
    expect(BrandPresets.isPreptorum('preptorum'), isTrue);
  });

  test('default pubspec and web files carry no Preptorum brand assets', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec.contains('brands/preptorum'), isFalse);
    expect(pubspec.contains('assets/branding'), isFalse);
    final manifest = File('web/manifest.json').readAsStringSync();
    expect(manifest.contains('Preptorum'), isFalse);
    final index = File('web/index.html').readAsStringSync();
    expect(index.contains('Preptorum'), isFalse);
    expect(File('brands/preptorum/logo-light.png').existsSync(), isTrue);
    expect(File('brands/preptorum/logo-navy.png').existsSync(), isTrue);
  });
}
