import 'package:flutter/material.dart';

// =============================================================================
// PulseSG Design System — Color Tokens
// "Calm command center": deep navy surface + amber gold accent.
// Single source of truth — edit here, not in widget files.
// =============================================================================
class AppColors {
  AppColors._();

  // -- Surfaces --
  static const Color background     = Color(0xFF0D1B2A); // Deep navy scaffold
  static const Color surface        = Color(0xFF14243A); // Cards, sheets, dialogs
  static const Color surfaceElevated= Color(0xFF1C3150); // Chips, nav overlays

  // -- Primary Accent (Gold / Amber — used SPARINGLY) --
  static const Color primary        = Color(0xFFF59E0B); // Active state, CTAs
  static const Color primaryDark    = Color(0xFFD97706); // Pressed / header accent
  static const Color onPrimary      = Color(0xFF0D1B2A); // Text on amber backgrounds

  // -- Safety-State Status (safety-legible, colorblind-distinguishable) --
  static const Color statusOpen      = Color(0xFF059669); // Teal-green — STATED OPEN
  static const Color statusClosed    = Color(0xFFDC2626); // Red — STATED CLOSED
  static const Color statusAmbiguous = Color(0xFFB45309); // Amber-brown — ABSTAINED

  // -- Safety Banner --
  static const Color safetyBannerBg  = Color(0xFF7F1D1D); // Deep crimson strip
  static const Color safetyBannerText= Color(0xFFFEF2F2); // Near-white on crimson

  // -- Text (on dark surfaces) --
  static const Color textPrimary   = Color(0xFFF1F5F9); // High-emphasis
  static const Color textSecondary = Color(0xFF94A3B8); // Secondary / caption
  static const Color textMuted     = Color(0xFF475569); // Disabled / muted

  // -- Structural --
  static const Color border     = Color(0xFF1E3A5F);
  static const Color divider    = Color(0xFF1E3A5F);
  static const Color cardShadow = Color(0x33000000);

  // -- Legacy aliases (kept for backward-compat during refactor) --
  static const Color openBadge   = statusOpen;
  static const Color closedBadge = statusClosed;
  static const Color accent      = primary;
}