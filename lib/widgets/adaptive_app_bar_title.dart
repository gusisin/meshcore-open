import 'package:flutter/material.dart';

import '../branding/brand_config.dart';
import 'brand_logo.dart';

/// App bar title that honors the system font size. Long titles are
/// ellipsized instead of being shrunk to fit.
class AdaptiveAppBarTitle extends StatelessWidget {
  final String text;

  const AdaptiveAppBarTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final label = Text(text, maxLines: 1, overflow: TextOverflow.ellipsis);
    if (BrandConfig.current.logoAsset == null) return label;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const BrandLogo(height: 22),
        Flexible(child: label),
      ],
    );
  }
}
