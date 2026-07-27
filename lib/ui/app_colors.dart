import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Source palette ──────────────────────────────────────
  static const _shade900 = Color(0xFF21222D); // darkest
  static const _shade700 = Color(0xFF958CE8);
  static const _shade500 = Color(0xFFACD1FD);
  static const _shade300 = Color(0xFFDBDBE5);
  static const _shade100 = Color(0xFFDBDBE5); // lightest (only 4 colors given)

  // ── Base ────────────────────────────────────────────────
  static const background = _shade100;
  static const text = _shade900; // headings, primary text
  static const muted = _shade700; // subtitles, timestamps
  static const card = _shade300; // neutral card / chip fill
  static const border = _shade700; // hairline borders
  static const navBg = _shade900; // bottom nav background

  // ── Primary ─────────────────────────────────────────────
  static const primary = _shade700; // main accent
  static const primaryDark = _shade900; // gradient end / pressed state
  static const primaryTint = Color(0x14958CE8); // primary @ 8% opacity fill

  // ── Monochrome "accents" — same hue, different weights ──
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
