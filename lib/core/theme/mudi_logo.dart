import 'package:flutter/material.dart';

class MudiLogoAssets {
  MudiLogoAssets._();

  static const String isotipoTeal = 'assets/images/mudi_isotipo_teal.png';
  static const String isotipoWhite = 'assets/images/mudi_isotipo_white.png';
  static const String horizontalColor =
      'assets/images/mudi_logo_horizontal.png';
  static const String horizontalWhite =
      'assets/images/mudi_logo_horizontal_white.png';
}

class MudiIsotipo extends StatelessWidget {
  const MudiIsotipo({
    super.key,
    this.size = 28,
    this.onDark = false,
  });

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      onDark ? MudiLogoAssets.isotipoWhite : MudiLogoAssets.isotipoTeal,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      isAntiAlias: true,
    );
  }
}

class MudiWordmark extends StatelessWidget {
  const MudiWordmark({
    super.key,
    this.height = 28,
    this.onDark = false,
  });

  final double height;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      onDark ? MudiLogoAssets.horizontalWhite : MudiLogoAssets.horizontalColor,
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      isAntiAlias: true,
    );
  }
}
