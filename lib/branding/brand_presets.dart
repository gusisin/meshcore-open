import 'package:flutter/material.dart';

import '../models/custom_theme.dart';

/// Optional install-time themes. These sit beside the built-in presets and
/// are unused unless a brand config names one.
class BrandPresets {
  BrandPresets._();

  static const preptorumId = '${CustomTheme.presetIdPrefix}preptorum';
  static const preptorumLightId =
      '${CustomTheme.presetIdPrefix}preptorum-light';

  /// Preptorum dark look. Page and button colours come from the drive and
  /// site palette (`#141414` / `#c9a55c`).
  static const preptorum = CustomTheme(
    id: preptorumId,
    name: 'Preptorum',
    background: Color(0xFF141414),
    accent: Color(0xFFC9A55C),
  );

  /// Preptorum light look (`#f7f4ef` / `#6b4a12`).
  static const preptorumLight = CustomTheme(
    id: preptorumLightId,
    name: 'Preptorum Light',
    background: Color(0xFFF7F4EF),
    accent: Color(0xFF6B4A12),
  );

  static const List<CustomTheme> all = [preptorum, preptorumLight];

  static bool isPreptorum(String id) {
    final normalized = id.startsWith(CustomTheme.presetIdPrefix)
        ? id
        : '${CustomTheme.presetIdPrefix}$id';
    return normalized == preptorumId ||
        normalized == preptorumLightId ||
        id == 'preptorum';
  }

  static CustomTheme? byId(String id) {
    final normalized = id.startsWith(CustomTheme.presetIdPrefix)
        ? id
        : '${CustomTheme.presetIdPrefix}$id';
    for (final preset in all) {
      if (preset.id == normalized || preset.id.endsWith(id)) return preset;
    }
    return CustomTheme.presetById(normalized) ?? CustomTheme.presetById(id);
  }
}
