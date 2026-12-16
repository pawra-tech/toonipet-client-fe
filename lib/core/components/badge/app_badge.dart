import 'package:flutter/widgets.dart';

import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';

/// Figma `공통 컴포넌트 › Badge`. 레벨·상태 등을 짧게 표시하는 표시용(탭 불가) 뱃지.
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.label,
    this.color = AppBadgeColor.gray,
    this.size = AppBadgeSize.s,
  });

  final String label;
  final AppBadgeColor color;
  final AppBadgeSize size;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size.height,
      padding: EdgeInsets.symmetric(horizontal: size.horizontalPadding),
      decoration: BoxDecoration(
        color: color.background,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      // alignment 대신 widthFactor: 1인 Center를 써야 가로가 라벨 폭 + 패딩에 맞춰진다.
      child: Center(
        widthFactor: 1,
        child: Text(
          label,
          maxLines: 1,
          style: size.textStyle.copyWith(color: color.foreground),
        ),
      ),
    );
  }
}

enum AppBadgeColor {
  brand(
    background: AppColors.surfaceBrandQuaternary,
    foreground: AppColors.textInversed,
  ),
  brandSubtle(
    background: AppColors.surfaceBrandSecondary,
    foreground: AppColors.textBrand,
  ),
  gray(
    background: AppColors.surfaceTertiary,
    foreground: AppColors.textTertiary,
  ),
  neutral(
    background: AppColors.surfaceQuaternary,
    foreground: AppColors.textInversed,
  ),
  success(
    background: AppColors.systemSuccessBg,
    foreground: AppColors.systemSuccessText,
  ),
  danger(
    background: AppColors.systemFailBg,
    foreground: AppColors.systemFailText,
  );

  const AppBadgeColor({required this.background, required this.foreground});

  final Color background;
  final Color foreground;
}

enum AppBadgeSize {
  /// Figma Layout Rules: 뱃지 텍스트 Caption-1-Medium, 패딩 p1 / p4.
  s(
    height: 20,
    horizontalPadding: AppPadding.p4,
    textStyle: AppTypography.caption1Medium,
  ),
  m(
    height: 26,
    horizontalPadding: AppPadding.p5,
    textStyle: AppTypography.body4Medium,
  );

  const AppBadgeSize({
    required this.height,
    required this.horizontalPadding,
    required this.textStyle,
  });

  final double height;
  final double horizontalPadding;
  final TextStyle textStyle;
}
