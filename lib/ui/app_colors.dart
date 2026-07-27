import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Monochrome green ramp (source palette) ─────────────
  static const _shade900 = Color(0xFF0F2A1D); // darkest
  static const _shade700 = Color(0xFF375534);
  static const _shade500 = Color(0xFF6B9071);
  static const _shade300 = Color(0xFFAEC3B0);
  static const _shade100 = Color(0xFFE3EED4); // lightest

  // ── Base ────────────────────────────────────────────────
  static const background = Colors.white;
  static const text = _shade900; // headings, primary text
  static const muted = _shade500; // subtitles, timestamps
  static const card = _shade100; // neutral card / chip fill
  static const border = _shade300; // hairline borders
  static const navBg = _shade900; // bottom nav background

  // ── Primary ─────────────────────────────────────────────
  static const primary = _shade700; // main accent
  static const primaryDark = _shade900; // gradient end / pressed state
  static const primaryTint = Color(0x14375534); // primary @ 8% opacity fill

  // ── Monochrome "accents" — same hue, different weights ──
  // No hue variety in a monochrome system, so categories are told
  // apart by shade + a left-border/icon weight instead of color.
  static const accentDeep = _shade900; // Keynote
  static const accentStrong = _shade700; // Workshops / Tech
  static const accentMid = _shade500; // Cultural / Clubs
  static const accentSoft = _shade300; // Sports / Campus Map
  static const accentPale = _shade100; // Marketplace / Announcements badge

  static const categoryColors = <String, Color>{
    'Keynote': accentDeep,
    'Workshops': accentStrong,
    'Cultural': accentMid,
    'Sports': accentSoft,
    'Marketplace': accentPale,
    'Tech': accentStrong,
  };
}