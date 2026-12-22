import 'package:flutter/material.dart';

/// The supplied A Square logo, used where the original brand asset is needed.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, required this.height, this.inverted = false});

  final double height;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      inverted
          ? 'assets/brand/asquare_logo_white.png'
          : 'assets/brand/asquare_logo.png',
      height: height,
      width: height * 2,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );
  }
}

/// App logo mark (replaces old Asquare Campus monogram).
class Asquare CampusMark extends StatelessWidget {
  const Asquare CampusMark({super.key, this.size = 38});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      height: size,
      width: size * 2.6,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );
  }
}

/// Logo lockup (text removed; logo only).
class Asquare CampusLockup extends StatelessWidget {
  const Asquare CampusLockup({
    super.key,
    this.markSize = 38,
    this.subtitle,
    this.showMark = true,
    this.inverted = false,
  });

  final double markSize;
  final String? subtitle;
  final bool showMark;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    if (!showMark) return const SizedBox.shrink();
    return Asquare CampusMark(size: markSize);
  }
}
