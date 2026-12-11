import 'package:flutter/material.dart';

import '../utils/login_colors.dart';

enum AppLogoVariant { luar, dalam }

class AppLogo extends StatelessWidget {
  static const luarAssetPath = 'assets/images/pivot.png';
  static const dalamAssetPath = 'assets/images/pivot_logo.png';

  final double size;
  final AppLogoVariant variant;

  const AppLogo({
    super.key,
    required this.size,
    this.variant = AppLogoVariant.dalam,
  });

  String get _assetPath =>
      variant == AppLogoVariant.luar ? luarAssetPath : dalamAssetPath;

  @override
  Widget build(BuildContext context) {
    final px = (size * MediaQuery.devicePixelRatioOf(context)).round();

    return Image.asset(
      _assetPath,
      width: size,
      height: size,
      cacheWidth: px,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      isAntiAlias: true,
      semanticLabel: 'Logo Peta Masa Depanku',
      errorBuilder: (_, __, ___) => Icon(
        Icons.explore,
        size: size,
        color: LoginColors.link,
      ),
    );
  }
}
