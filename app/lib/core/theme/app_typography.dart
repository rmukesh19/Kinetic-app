import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Exact typography scale matching the Kinetic design-ui screens.
/// Uses Plus Jakarta Sans (geometric grotesque matching the headings & body).
@immutable
abstract final class AppTypography {
  static TextStyle _base({
    required double size,
    required FontWeight weight,
    required double height,
    double letterSpacing = 0,
    Color color = AppColors.textPrimary,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  /// Brand wordmark "kinetic."
  static TextStyle get wordmark => _base(
        size: 27,
        weight: FontWeight.w800,
        height: 1.0,
        letterSpacing: -0.9,
        color: AppColors.primary,
      );

  /// Welcome display headline: "A little stronger every day."
  static TextStyle get displayHero => _base(
        size: 38,
        weight: FontWeight.w800,
        height: 1.06,
        letterSpacing: -1.3,
      );

  /// Main screen title: "Welcome back", "Hi, Maya.", "My plan"
  static TextStyle get screenTitle => _base(
        size: 32,
        weight: FontWeight.w800,
        height: 1.12,
        letterSpacing: -0.95,
      );

  /// Dark hero card headline: "Knee mobility", "Right knee recovery"
  static TextStyle get heroCardTitle => _base(
        size: 28,
        weight: FontWeight.w800,
        height: 1.15,
        letterSpacing: -0.7,
        color: Colors.white,
      );

  /// Big metric figure: "2 / 3", "4 / 10", "3 of 3", "12 min", "2", "8", "30 s"
  static TextStyle get statValue => _base(
        size: 26,
        weight: FontWeight.w800,
        height: 1.15,
        letterSpacing: -0.6,
      );

  /// Large time display on Visit details: "10:30 AM"
  static TextStyle get heroTime => _base(
        size: 36,
        weight: FontWeight.w800,
        height: 1.1,
        letterSpacing: -1.0,
        color: Colors.white,
      );

  /// Uppercase eyebrow: "PHYSIO AT YOUR PACE", "MONDAY, 14 SEPTEMBER"
  static TextStyle get eyebrow => _base(
        size: 11.5,
        weight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 0.95,
        color: AppColors.primary,
      );

  /// Uppercase eyebrow on dark card: "WEEK 2 / DAY 1", "BOOKING CONFIRMED"
  static TextStyle get eyebrowOnDark => _base(
        size: 11.5,
        weight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 0.95,
        color: AppColors.lime,
      );

  /// Subtitle paragraph under screen title
  static TextStyle get subtitle => _base(
        size: 15.5,
        weight: FontWeight.w400,
        height: 1.45,
        color: AppColors.textSecondary,
      );

  /// Section title: "This week", "Also today", "Today's exercises", "Settings"
  static TextStyle get sectionTitle => _base(
        size: 19.5,
        weight: FontWeight.w800,
        height: 1.25,
        letterSpacing: -0.35,
      );

  /// Card title: "Move with less pain", "Heel slides", "Daily check-in"
  static TextStyle get cardTitle => _base(
        size: 16,
        weight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.2,
      );

  /// Card secondary description
  static TextStyle get cardBody => _base(
        size: 13.5,
        weight: FontWeight.w400,
        height: 1.38,
        color: AppColors.textSecondary,
      );

  /// Form label above text field: "Email address", "Password"
  static TextStyle get inputLabel => _base(
        size: 13.5,
        weight: FontWeight.w700,
        height: 1.3,
        color: AppColors.textPrimary,
      );

  /// Form input text
  static TextStyle get inputText => _base(
        size: 15,
        weight: FontWeight.w400,
        height: 1.3,
        color: AppColors.textPrimary,
      );

  /// Button label (primary dark / lime)
  static TextStyle get button => _base(
        size: 15.5,
        weight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.1,
        color: Colors.white,
      );

  /// Text action link: "I already have an account", "View progress", "Sign out"
  static TextStyle get textLink => _base(
        size: 14.5,
        weight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.1,
        color: AppColors.primary,
      );

  /// Pill badge label: "Step 1 of 2", "Exercise 1 of 3", "4/10"
  static TextStyle get pill => _base(
        size: 12.5,
        weight: FontWeight.w700,
        height: 1.15,
        color: AppColors.primary,
      );

  /// Body text for instructions, chat bubbles, notes
  static TextStyle get body => _base(
        size: 14.5,
        weight: FontWeight.w400,
        height: 1.45,
        color: AppColors.textPrimary,
      );

  /// Small caption / timestamp / scale caption
  static TextStyle get caption => _base(
        size: 12.5,
        weight: FontWeight.w500,
        height: 1.3,
        color: AppColors.textMuted,
      );

  /// Bottom navigation label
  static TextStyle navLabel(bool selected) => _base(
        size: 11.5,
        weight: selected ? FontWeight.w700 : FontWeight.w500,
        height: 1.2,
        color: selected ? AppColors.textPrimary : AppColors.textSecondary,
      );
}
