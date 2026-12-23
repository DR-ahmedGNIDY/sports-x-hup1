import 'package:flutter/material.dart';

/// Brand palette for the SXH identity: ink, paper and mint — the same
/// palette as the website (`website/src/styles/site.css`); keep the two in
/// step. Status colours carry meaning only and are never used as branding.
abstract final class AppColors {
  // Brand mint. [mint] is a *fill* (or an accent on black) and always takes
  // [onMint] text; it is too pale to be text on a light surface — that is
  // what [mintDark] is for.
  static const Color mint = Color(0xFF7DC7B7);
  static const Color mintLight = Color(0xFFA6E3D6);
  static const Color mintDark = Color(0xFF2E7F70);
  static const Color onMint = Color(0xFF04110E);

  // Neutral scale — dark end
  static const Color black = Color(0xFF0A0A0A);
  static const Color charcoal = Color(0xFF141414);
  static const Color slate = Color(0xFF1C1C1C);
  static const Color graphite = Color(0xFF262626);

  // Neutral scale — light end
  static const Color grey = Color(0xFF6B6B70);
  static const Color greyLight = Color(0xFF9A9A9F);
  static const Color silver = Color(0xFFE6E6E8);
  static const Color mist = Color(0xFFF1F1F2);
  static const Color offWhite = Color(0xFFF4F4F5);
  static const Color white = Color(0xFFFFFFFF);

  // Semantic
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  // Player Profile dark palette.
  static const Color profileBg = black;
  static const Color profileSurface = charcoal;
  static const Color profileText = Color(0xFFFAFAFA);
  static const Color profileAccent = mint;

  /// Neon green — active/current-status highlights on the Player Profile.
  static const Color profileNeonGreen = Color(0xFF39FF88);

  /// Gold — achievements/trophies accent on the Player Profile.
  static const Color profileGold = Color(0xFFF5B82E);
}
