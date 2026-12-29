import 'package:emart_seller/const/colors.dart';
import 'package:emart_seller/theme/palette.dart';
import 'package:flutter/material.dart';

/// Ordbek's look in one place: type, colour, corners and shadow.
///
/// The buyer app's system, carried over so the two halves of the shop match.
/// Tajawal carries Arabic and Latin, so one family covers both and Arabic never
/// falls back to the phone's own font.
class Ordbek {
  const Ordbek._();

  static const String font = 'Tajawal';

  static const Radius radius = Radius.circular(18);
  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(18));
  static const BorderRadius pillRadius = BorderRadius.all(Radius.circular(99));

  static List<BoxShadow> get softShadow => const [
        BoxShadow(
          color: Color(0x14000000),
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get liftShadow => const [
        BoxShadow(
          color: Color(0x1F0E7C66),
          blurRadius: 24,
          offset: Offset(0, 12),
        ),
      ];

  static const LinearGradient brandGradient = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [brandColor, brandDark],
  );

  static TextStyle get display => TextStyle(
        fontFamily: font,
        fontSize: 26,
        height: 1.25,
        fontWeight: FontWeight.w700,
        color: inkColor,
      );

  static TextStyle get title => TextStyle(
        fontFamily: font,
        fontSize: 18,
        height: 1.3,
        fontWeight: FontWeight.w700,
        color: inkColor,
      );

  static TextStyle get body => TextStyle(
        fontFamily: font,
        fontSize: 14,
        height: 1.45,
        fontWeight: FontWeight.w400,
        color: darkFontGrey,
      );

  static TextStyle get caption => TextStyle(
        fontFamily: font,
        fontSize: 12,
        height: 1.3,
        fontWeight: FontWeight.w500,
        color: fontGrey,
      );

  static TextStyle get price => TextStyle(
        fontFamily: font,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: brandColor,
      );

  /// The theme for one brightness.
  ///
  /// Light is exactly what the app drew before the palette existed: the same
  /// constants, handed to the screens through the theme so dark mode can hand
  /// them different ones.
  static ThemeData theme([Brightness brightness = Brightness.light]) {
    final bool dark = brightness == Brightness.dark;
    final Palette p = dark ? Palette.dark : Palette.light;
    // Pinned to Material 2 on purpose. The app was built on it, and the newer
    // SDKs default ThemeData to Material 3, which would restyle every button,
    // field and card under the shop's feet. This upgrade moves the SDK, not the
    // look.
    final base = dark
        ? ThemeData.dark(useMaterial3: false)
        : ThemeData.light(useMaterial3: false);
    return base.copyWith(
      brightness: brightness,
      extensions: <ThemeExtension<dynamic>>[p],
      colorScheme: base.colorScheme.copyWith(
        brightness: brightness,
        primary: p.brand,
        secondary: p.accent,
        surface: p.card,
      ),
      scaffoldBackgroundColor: p.surface,
      textTheme: base.textTheme.apply(fontFamily: font),
      appBarTheme: AppBarTheme(
        backgroundColor: p.surface,
        surfaceTintColor: p.surface,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: p.ink),
        titleTextStyle: TextStyle(
          fontFamily: font,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: p.ink,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: p.card,
        selectedItemColor: p.brand,
        unselectedItemColor: p.muted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: TextStyle(
            fontFamily: font, fontSize: 11, fontWeight: FontWeight.w700),
        unselectedLabelStyle: TextStyle(fontFamily: font, fontSize: 11),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.brand,
        foregroundColor: p.onBrand,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.brand,
          foregroundColor: p.onBrand,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: const RoundedRectangleBorder(borderRadius: pillRadius),
          textStyle: const TextStyle(
            fontFamily: font,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: whiteColor,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: pillRadius,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: pillRadius,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: pillRadius,
          borderSide: const BorderSide(color: brandColor, width: 1.4),
        ),
        // A hint on the field's own fill: fontGrey measured 4.37:1 there,
        // just under the readable line.
        hintStyle: TextStyle(fontFamily: font, color: darkFontGrey),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: inkColor,
        contentTextStyle: TextStyle(fontFamily: font, color: whiteColor),
      ),
    );
  }
}
