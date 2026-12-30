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
    // The official wordmark is wide. On a phone app bar, show only the
    // drive mark so the screen title still fits.
    final compact = MediaQuery.sizeOf(context).width < 600;
    final image = Image.asset(
      asset,
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      semanticLabel: brand.titleOr('Preptorum'),
    );
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: compact
          ? ClipRect(
              child: Align(
                alignment: Alignment.centerLeft,
                widthFactor: 0.30,
                child: image,
              ),
            )
          : image,
    );
  }
}
