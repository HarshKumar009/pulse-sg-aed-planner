import 'package:flutter/material.dart';
import 'app_colors.dart';

// =============================================================================
// PulseSG Design System — Type Scale
// All base sizes are scaled at runtime via Responsive.sp() at call sites.
// =============================================================================
class AppStyles {
  AppStyles._();

  // -- Display --
  static const TextStyle displayLarge = TextStyle(
    fontSize: 22.0,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    letterSpacing: 0.2,
  );

  // -- Titles --
  static const TextStyle titleLarge = TextStyle(
    fontSize: 18.0,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    letterSpacing: 0.1,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 15.0,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // -- Alias (widget backward-compat) --
  static const TextStyle headerTitle = titleLarge;
  static const TextStyle cardTitle   = titleMedium;

  // -- Body --
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 13.0,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 11.0,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
    height: 1.3,
  );

  // -- Alias --
  static const TextStyle cardSubtitle = bodySmall;

  // -- Labels & Badges --
  static const TextStyle labelBold = TextStyle(
    fontSize: 11.0,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    letterSpacing: 0.4,
  );

  // -- Alias --
  static const TextStyle badgeText = labelBold;

  // -- Metric/Data Values --
  static const TextStyle metricValue = TextStyle(
    fontSize: 14.0,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  static const TextStyle metricLabel = TextStyle(
    fontSize: 9.5,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
  );

  // -- Disclaimer / Caption --
  static const TextStyle caption = TextStyle(
    fontSize: 8.5,
    fontWeight: FontWeight.normal,
    fontStyle: FontStyle.italic,
    color: AppColors.textSecondary,
    height: 1.3,
  );

  // -- Safety Banner --
  static const TextStyle safetyDisclaimerText = TextStyle(
    fontSize: 9.2,
    fontWeight: FontWeight.w600,
    color: AppColors.safetyBannerText,
    height: 1.25,
  );

  // -- Rank Reason / Rationale --
  static const TextStyle rankReason = TextStyle(
    fontSize: 10.5,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  // -- Chip Label (Sim time overlay) --
  static const TextStyle chipLabel = TextStyle(
    fontSize: 10.5,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  // -- Dialog body row label --
  static const TextStyle dialogLabel = TextStyle(
    fontSize: 12.0,
    fontWeight: FontWeight.bold,
    color: AppColors.textSecondary,
  );

  static const TextStyle dialogValue = TextStyle(
    fontSize: 12.0,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
}