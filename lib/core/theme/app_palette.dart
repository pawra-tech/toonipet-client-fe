import 'package:flutter/painting.dart';

/// Figma `Color · Primitive` 토큰.
///
/// 원시 색상표이므로 위젯에서 직접 쓰지 않고 [AppColors]의 semantic 토큰을 사용한다.
abstract final class AppPalette {
  // Brand
  static const brand50 = Color(0xFFFDF8ED);
  static const brand100 = Color(0xFFFDF0D5);
  static const brand200 = Color(0xFFFCDCA2);
  static const brand300 = Color(0xFFFEC784);
  static const brand400 = Color(0xFFFFAC54);
  static const brand500 = Color(0xFFFF9320);
  static const brand600 = Color(0xFFFF8400);
  static const brand700 = Color(0xFFDA5E00);
  static const brand800 = Color(0xFF9A3600);
  static const brand900 = Color(0xFF662700);
  static const brand950 = Color(0xFF2E1106);

  // Gray Scale
  static const gray000 = Color(0xFFFFFFFF);
  static const gray050 = Color(0xFFF5F7F9);
  static const gray100 = Color(0xFFF1F4F7);
  static const gray200 = Color(0xFFE7ECF2);
  static const gray300 = Color(0xFFD7DEE6);
  static const gray400 = Color(0xFFB9C7D5);
  static const gray500 = Color(0xFFA6B7C8);
  static const gray600 = Color(0xFF576A7E);
  static const gray700 = Color(0xFF263343);
  static const gray800 = Color(0xFF1A222B);
  static const gray900 = Color(0xFF0F1419);
  static const gray950 = Color(0xFF000000);

  // Green
  static const green50 = Color(0xFFE6FCEE);
  static const green100 = Color(0xFFBFF7D2);
  static const green200 = Color(0xFF8AEFAF);
  static const green300 = Color(0xFF52E88A);
  static const green400 = Color(0xFF26E26A);
  static const green500 = Color(0xFF00DD4B);
  static const green600 = Color(0xFF00C443);
  static const green700 = Color(0xFF00A638);
  static const green800 = Color(0xFF00872E);
  static const green900 = Color(0xFF006623);

  // Red (Figma: color-feedback-red-*)
  static const red50 = Color(0xFFFFF2EE);
  static const red100 = Color(0xFFFFE1D8);
  static const red200 = Color(0xFFFFC2B1);
  static const red300 = Color(0xFFFF9D83);
  static const red400 = Color(0xFFF97553);
  static const red500 = Color(0xFFF04D29);
  static const red600 = Color(0xFFDB3C19);
  static const red700 = Color(0xFFBC2B0D);
  static const red800 = Color(0xFF9A2009);
  static const red900 = Color(0xFF781807);

  // Black Alpha
  static const blackAlpha5 = Color(0x0D000000);
  static const blackAlpha6 = Color(0x0F000000);
  static const blackAlpha8 = Color(0x14000000);
  static const blackAlpha10 = Color(0x1A000000);
  static const blackAlpha20 = Color(0x33000000);
  static const blackAlpha40 = Color(0x66000000);
  static const blackAlpha60 = Color(0x99000000);
  static const blackAlpha80 = Color(0xCC000000);

  // White Alpha
  static const whiteAlpha5 = Color(0x0DFFFFFF);
  static const whiteAlpha10 = Color(0x1AFFFFFF);
  static const whiteAlpha20 = Color(0x33FFFFFF);
  static const whiteAlpha40 = Color(0x66FFFFFF);
  static const whiteAlpha60 = Color(0x99FFFFFF);
  static const whiteAlpha80 = Color(0xCCFFFFFF);
}
