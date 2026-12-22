import 'package:flutter/painting.dart';

import 'package:toonipet_client_fe/core/theme/app_palette.dart';

/// Figma `Color · Semantic` 토큰. 위젯에서는 이 클래스의 색상만 사용한다.
/// Figma 이름과 camelCase 변환이 다른 경우(대소문자·공백·오타 등 표기 차이)에만 해당 필드 주석에 원래 이름을 남긴다.
abstract final class AppColors {
  // Text
  static const textPrimary = AppPalette.gray950;
  static const textSecondary = AppPalette.gray700;
  static const textTertiary = AppPalette.gray600;
  static const textQuaternary = AppPalette.gray500;
  static const textQuinary = AppPalette.gray400;
  static const textBrand = AppPalette.brand500;
  static const textInversed = AppPalette.gray000;
  static const textDisabled = AppPalette.gray500;
  static const textRed = AppPalette.red500;

  // Surface
  static const surfacePrimary = AppPalette.gray000;
  static const surfaceSecondary = AppPalette.gray100;
  static const surfaceTertiary = AppPalette.gray200;
  static const surfaceQuaternary = AppPalette.gray400;
  static const surfaceSubtle = AppPalette.gray050;
  static const surfaceBrand = AppPalette.brand500;

  /// Figma: `surface-brand-Secondary`
  static const surfaceBrandSecondary = AppPalette.brand100;

  static const surfaceBrandTertiary = AppPalette.brand300;
  static const surfaceBrandQuaternary = AppPalette.brand400;
  static const surfaceDisabled = AppPalette.gray200;
  static const surfaceInversed = AppPalette.gray800;
  static const surfaceInversedStrong = AppPalette.gray950;

  /// gray-800의 60% 투명도 (대응하는 primitive 없음)
  static const surfaceInversedAlpha60 = Color(0x991A222B);
  static const surfaceInversedLighter = AppPalette.gray600;
  static const surfaceDanger = AppPalette.red600;

  // Icon
  static const iconPrimary = AppPalette.gray950;
  static const iconSecondary = AppPalette.gray700;
  static const iconTertiary = AppPalette.gray600;
  static const iconQuaternary = AppPalette.gray400;
  static const iconBrand = AppPalette.brand500;
  static const iconInversed = AppPalette.gray000;
  static const iconDisabled = AppPalette.gray400;
  static const iconGreen = AppPalette.green400;
  static const iconRed = AppPalette.red500;

  // Border
  static const borderPrimary = AppPalette.gray400;
  static const borderSecondary = AppPalette.gray300;
  static const borderTertiary = AppPalette.gray200;
  static const borderBrand = AppPalette.brand500;

  /// Figma: `border-brand subtle` (공백 포함)
  static const borderBrandSubtle = AppPalette.brand200;
  static const borderStrong = AppPalette.gray700;
  static const borderStrongLighter = AppPalette.gray500;
  static const borderInversed = AppPalette.gray000;
  static const borderDisabled = AppPalette.gray100;

  // System
  static const systemSuccessBg = AppPalette.green50;
  static const systemSuccessText = AppPalette.green600;
  static const systemSuccessBorder = AppPalette.green300;
  static const systemFailBg = AppPalette.red50;
  static const systemFailText = AppPalette.red500;
  static const systemFailBorder = AppPalette.red300;

  // Overlay
  static const overlayHover = AppPalette.blackAlpha10;
  static const overlayPressed = AppPalette.blackAlpha20;
  static const overlayDimSubtle = AppPalette.blackAlpha20;
  static const overlayScrim = AppPalette.blackAlpha40;
  static const overlayScrimHeavy = AppPalette.blackAlpha60;
  static const overlayHoverInversed = AppPalette.whiteAlpha5;
  static const overlayPressedInverse = AppPalette.whiteAlpha20;
  static const overlayDimSubtleInverse = AppPalette.whiteAlpha10;
  static const overlayScrimInverse = AppPalette.whiteAlpha60;
  static const overlayScrimHeavyInverse = AppPalette.whiteAlpha80;

  /// Figma: `overlay-login-Pressed`
  static const overlayLoginPressed = AppPalette.blackAlpha8;

  // Shadow
  /// Figma Motion `메뉴`: 더보기 메뉴 그림자 6% (blur 8). Color 보드에 그림자 토큰이 없어 Motion 규칙 값으로 둔다.
  static const shadowMenu = AppPalette.blackAlpha6;
}

/// Figma `Opacity` 토큰 (Figma 값 40/60/80 → 0~1 비율).
abstract final class AppOpacity {
  static const disabled = 0.4;
  static const muted = 0.6;
  static const semiOpaque = 0.8;
}
