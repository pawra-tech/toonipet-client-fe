import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';

/// 디자인 토큰으로 구성한 앱 테마. 다크 모드는 지원하지 않는다.
abstract final class AppTheme {
  /// 상태바: 배경은 투명하게 두어 각 화면 배경이 그대로 비치고, 아이콘·시계는 항상 어두운색.
  /// 앱은 라이트 테마뿐이므로 기기가 다크 모드여도 밝은 배경 위에서 보이도록 고정한다.
  static const systemUiOverlay = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark, // Android 아이콘 색
    statusBarBrightness: Brightness.light, // iOS는 "배경이 밝다"로 지정해야 아이콘이 어두워진다
    // Android 하단 시스템 내비게이션 바도 투명하게 해 앱 배경이 그 아래까지 이어지게 한다 (edge-to-edge).
    // 기본값이면 Android 15+ 3버튼 내비에 반투명 회색 막이 깔려, 그 바로 위에 놓인 바텀내비가 시스템 바에 붙어 보인다.
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarContrastEnforced: false,
  );

  /// 앱 시작 시 시스템 바 표시 방식. Android 14 이하도 15+처럼 시스템 바 아래까지 그린다
  /// (하단 여백은 SafeArea·바텀내비가 시스템 여백만큼 띄운다).
  static Future<void> applySystemUiMode() =>
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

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
    // AppBar가 있는 화면도 같은 상태바 스타일을 쓰도록 맞춘다.
    appBarTheme: const AppBarTheme(systemOverlayStyle: systemUiOverlay),
    splashColor: AppColors.overlayPressed,
    highlightColor: AppColors.overlayHover,
  );
}
