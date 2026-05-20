import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTypography {
  static TextStyle get displayLarge => GoogleFonts.notoSans(fontSize: 32, fontWeight: FontWeight.bold);
  static TextStyle get displayMedium => GoogleFonts.notoSans(fontSize: 28, fontWeight: FontWeight.bold);
  static TextStyle get displaySmall => GoogleFonts.notoSans(fontSize: 24, fontWeight: FontWeight.bold);
  static TextStyle get headlineLarge => GoogleFonts.notoSans(fontSize: 22, fontWeight: FontWeight.w600);
  static TextStyle get headlineMedium => GoogleFonts.notoSans(fontSize: 20, fontWeight: FontWeight.w600);
  static TextStyle get headlineSmall => GoogleFonts.notoSans(fontSize: 18, fontWeight: FontWeight.w600);
  static TextStyle get titleLarge => GoogleFonts.notoSans(fontSize: 16, fontWeight: FontWeight.w600);
  static TextStyle get titleMedium => GoogleFonts.notoSans(fontSize: 14, fontWeight: FontWeight.w500);
  static TextStyle get titleSmall => GoogleFonts.notoSans(fontSize: 12, fontWeight: FontWeight.w500);
  static TextStyle get bodyLarge => GoogleFonts.notoSans(fontSize: 16, fontWeight: FontWeight.normal);
  static TextStyle get bodyMedium => GoogleFonts.notoSans(fontSize: 14, fontWeight: FontWeight.normal);
  static TextStyle get bodySmall => GoogleFonts.notoSans(fontSize: 12, fontWeight: FontWeight.normal);
  static TextStyle get labelLarge => GoogleFonts.notoSans(fontSize: 14, fontWeight: FontWeight.w500);
  static TextStyle get labelMedium => GoogleFonts.notoSans(fontSize: 12, fontWeight: FontWeight.w500);
  static TextStyle get labelSmall => GoogleFonts.notoSans(fontSize: 10, fontWeight: FontWeight.w500);
}
