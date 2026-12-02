import 'package:flutter/material.dart';

import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';

/// 디자인 토큰으로 구성한 앱 테마. 다크 모드는 지원하지 않는다.
abstract final class AppTheme {
  static final light = ThemeData(
    brightness: Brightness.light,
    fontFamily: AppTypography.fontFamily,
    scaffoldBackgroundColor: AppColors.surfacePrimary,
    // 색을 지정하지 않은 AppIcon의 기본색. 없으면 Flutter 기본값(검정 87%)이 쓰인다.
    iconTheme: const IconThemeData(color: AppColors.iconPrimary),
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.surfaceBrand,
      onPrimary: AppColors.textInversed,
      secondary: AppColors.surfaceBrandSecondary,
      onSecondary: AppColors.textBrand,
      error: AppColors.surfaceDanger,
      onError: AppColors.textInversed,
      surface: AppColors.surfacePrimary,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textTertiary,
      outline: AppColors.borderPrimary,
      outlineVariant: AppColors.borderTertiary,
      inverseSurface: AppColors.surfaceInversed,
      onInverseSurface: AppColors.textInversed,
      scrim: AppColors.overlayScrim,
      // Material 3의 elevation 색 입힘(주황빛 틴트) 비활성화
      surfaceTint: Colors.transparent,
    ),
    // Material 위젯 기본 텍스트 스타일 매핑. 화면에서는 AppTypography를 직접 쓰는 것을 우선한다.
    textTheme:
        const TextTheme(
          titleLarge: AppTypography.title2Bold, // AppBar 제목
          titleMedium: AppTypography.heading2Bold,
          bodyLarge: AppTypography.body1Regular,
          bodyMedium: AppTypography.body3Regular, // Text 위젯 기본값
          bodySmall: AppTypography.caption1Regular,
          labelLarge: AppTypography.labelM, // 버튼
          labelMedium: AppTypography.labelS,
          labelSmall: AppTypography.caption1Medium,
        ).apply(
          bodyColor: AppColors.textPrimary,
          displayColor: AppColors.textPrimary,
        ),
    splashColor: AppColors.overlayPressed,
    highlightColor: AppColors.overlayHover,
  );
}
