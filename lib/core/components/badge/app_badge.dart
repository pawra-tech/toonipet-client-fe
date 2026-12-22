import 'package:flutter/widgets.dart';

import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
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
    this.leadingIcon,
  });

  final String label;
  final AppBadgeColor color;
  final AppBadgeSize size;

  /// 라벨 앞 아이콘. null이면 아이콘 없이 라벨만 보여 준다.
  /// Figma `Badge`에는 없는 확장으로, 미션 보상 뱃지(뼈다귀 + 포인트)에 쓴다.
  /// Fill 스타일이 있는 아이콘은 Fill로 그린다 (Figma 보상 뱃지의 뼈다귀가 Fill).
  final AppIcons? leadingIcon;

  // TODO(#26): Figma 보상 뱃지 아이콘은 14×14. AppIconSize에 없어 s(16)로 대체, 디자이너 확인 후 xs 추가 검토
  static const _iconSize = AppIconSize.s;

  @override
  Widget build(BuildContext context) {
    final leadingIcon = this.leadingIcon;
    return Container(
      // 큰 글씨에서 라벨이 잘리지 않도록 높이는 최소값으로만 둔다.
      constraints: BoxConstraints(minHeight: size.height),
      padding: EdgeInsets.symmetric(horizontal: size.horizontalPadding),
      decoration: BoxDecoration(
        color: color.background,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      // alignment 대신 widthFactor·heightFactor: 1인 Center를 써야 크기가 내용 + 패딩에 맞춰진다.
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leadingIcon != null) ...[
              AppIcon(
                leadingIcon,
                size: _iconSize,
                isFilled: leadingIcon.hasFill,
                color: color.foreground,
              ),
              const SizedBox(width: AppSpacing.s1),
            ],
            Text(
              label,
              maxLines: 1,
              style: size.textStyle.copyWith(color: color.foreground),
            ),
          ],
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
