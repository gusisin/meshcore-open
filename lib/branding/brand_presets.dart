import 'package:flutter/material.dart';

import '../models/custom_theme.dart';

/// Optional install-time themes. These sit beside the built-in presets and
/// are unused unless a brand config names one.
class BrandPresets {
  BrandPresets._();

  static const preptorumId = '${CustomTheme.presetIdPrefix}preptorum';

  /// Placeholder Preptorum navy/teal. Colours stay configurable in brand.json.
  static const preptorum = CustomTheme(
    id: preptorumId,
    name: 'Preptorum',
    background: Color(0xFF0B1F3A),
    accent: Color(0xFF2BB3A8),
  );

  static const List<CustomTheme> all = [preptorum];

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
