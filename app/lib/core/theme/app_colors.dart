import 'package:flutter/material.dart';

/// Exact color tokens extracted from the 20 Kinetic design-ui screens.
@immutable
abstract final class AppColors {
  // Brand & Surfaces
  static const Color background = Color(0xFFF3F6EE);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color primary = Color(0xFF133A30);
  static const Color primaryPressed = Color(0xFF0E2C24);
  static const Color lime = Color(0xFFDCF28C);
  static const Color limeDark = Color(0xFFCEE77A);

  // Tints & Containers
  static const Color sageTint = Color(0xFFE7EDE3);
  static const Color sageSelected = Color(0xFFE5ECE1);
  static const Color sageBorder = Color(0xFF2B4E43);
  static const Color iconSage = Color(0xFFE5ECE2);
  static const Color chipUnselected = Color(0xFFE7EDE3);
  static const Color lavender = Color(0xFFECE8F8);
  static const Color lavenderIcon = Color(0xFF3A2D6E);
  static const Color lavenderTitle = Color(0xFF281E52);
  static const Color lavenderBody = Color(0xFF4A4367);
  static const Color warmTint = Color(0xFFF7EEE1);

  // Text
  static const Color textPrimary = Color(0xFF14211D);
  static const Color textSecondary = Color(0xFF4E5C56);
  static const Color textMuted = Color(0xFF6B7772);
  static const Color textOnDarkMuted = Color(0xFFD6E3DC);

  // Borders & Controls
  static const Color border = Color(0xFFE1E6DC);
  static const Color inputBorder = Color(0xFFD5DCD1);
  static const Color trackOff = Color(0xFFD5DDD4);
  static const Color progressTrack = Color(0xFFE1E8DC);
  static const Color darkBadge = Color(0xFF2C5046);
  static const Color chartGrid = Color(0xFFE5EAE1);
  static const Color chartFillTop = Color(0x3D133A30);
  static const Color chartFillBottom = Color(0x0D133A30);
  static const Color navShadow = Color(0x0E133A30);
  static const Color danger = Color(0xFFB33939);
}
