import 'package:flutter/material.dart';

import '../branding/brand_config.dart';

/// Wordmark for an active brand preset. Empty when no brand logo is configured,
/// so the stock MeshCore screens stay unchanged.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.height = 28});

  final double height;

  @override
  Widget build(BuildContext context) {
    final brand = BrandConfig.current;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final asset = dark
        ? brand.logoAsset
        : (brand.logoAssetLight ?? brand.logoAsset);
    if (asset == null || asset.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Image.asset(
        asset,
        height: height,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        semanticLabel: brand.titleOr('Preptorum'),
      ),
    );
  }
}
