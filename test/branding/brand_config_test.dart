import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/branding/brand_config.dart';
import 'package:meshcore_open/branding/brand_presets.dart';
import 'package:meshcore_open/models/custom_theme.dart';

void main() {
  test('stock look stays the default when no brand config is loaded', () {
    expect(BrandConfig.current.isActive, isFalse);
    expect(BrandConfig.current.theme, isNull);
    expect(BrandConfig.current.titleOr('MeshCore Open'), 'MeshCore Open');
  });

  test('preptorum is a named custom theme preset', () {
    final theme = BrandPresets.byId('preptorum');
    expect(theme, isNotNull);
    expect(theme!.id, BrandPresets.preptorumId);
    expect(theme.background, BrandPresets.preptorum.background);
    expect(theme.accent, BrandPresets.preptorum.accent);
    expect(CustomTheme.presetById(theme.id), isNull);
  });
}
