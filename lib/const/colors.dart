import 'package:flutter/material.dart';

// ---- Ordbek brand ---------------------------------------------------------
// The same palette the buyer app shipped, so the two apps read as one shop.
// The old names stay as aliases so every screen already using them follows the
// palette without being rewritten.
const Color brandColor = Color(0xFF0E7C66);

/// Text and icons that sit on a brand-coloured surface. This stays white in
/// both appearances: the surface under it is teal either way.
const Color onBrand = Color(0xFFFFFFFF);
const Color brandDark = Color(0xFF0A5C4C);
const Color brandSoft = Color(0xFFE3F3EE);
const Color accentColor = Color(0xFFFFB020);

const Color purpleColor = brandColor;
const Color golden = Color(0xFFFFA800);
const Color red = Color(0xFFE53935);
const Color green = brandColor;

// ---- Light and dark ------------------------------------------------------
// The neutrals are getters, not compile-time constants: a constant cannot
// change when the phone is in dark mode, which is why half of the app went
// black and half stayed white. Every screen that already says `whiteColor` or
// `inkColor` now follows the brightness the app is running in.
//
// The brand colours stay const: a teal is a teal in the dark, and keeping them
// const keeps every const gradient in the app compiling.

Brightness _brightness = Brightness.light;

Brightness get ordbekBrightness => _brightness;

set ordbekBrightness(Brightness value) => _brightness = value;

bool get isDark => _brightness == Brightness.dark;

Color get whiteColor => isDark ? const Color(0xFF14201E) : const Color(0xFFFEFEFE);
Color get white => whiteColor;
Color get surfaceColor => isDark ? const Color(0xFF0C1514) : const Color(0xFFF5F7F7);
Color get inkColor => isDark ? const Color(0xFFEAF2F0) : const Color(0xFF0F1B1A);
Color get lightGrey => isDark ? const Color(0xFF1C2A28) : const Color(0xFFEFF1F1);
Color get darkGrey => isDark ? const Color(0xFFC7D6D2) : const Color(0xFF3E4447);
Color get fontGrey => isDark ? const Color(0xFF9DB0AC) : const Color(0xFF6B7377);
Color get darkFontGrey => isDark ? const Color(0xFFC7D6D2) : const Color(0xFF3E4447);
Color get textfieldGrey => isDark ? const Color(0xFF2A3A37) : const Color(0xFFF1F4F5);
