import 'package:flutter/material.dart';

import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_motion.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';

/// 선택 여부는 [isSelected]로 바깥에서 관리하고, [onTap]이 null이면 비활성이다.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.onTap,
    this.isSelected = false,
    this.type = AppChipType.fill,
    this.size = AppChipSize.m,
  });

  final String label;
  final VoidCallback? onTap;
  final bool isSelected;
  final AppChipType type;
  final AppChipSize size;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onTap != null;
    final colors = !isEnabled
        ? type.disabled
        : (isSelected ? type.selected : type.normal);
    final textStyle = isSelected && isEnabled
        ? size.selectedTextStyle
        : size.textStyle;

    return Semantics(
      button: true,
      selected: isSelected,
      enabled: isEnabled,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: AppMotion.buttonState,
          curve: AppMotion.curve,
          height: size.height,
          // Container는 테두리 두께만큼 안쪽 여백을 자동으로 더하므로, 테두리가 있으면
          // 그만큼 빼서 Outline도 Fill과 같은 크기를 유지한다.
          padding: EdgeInsets.symmetric(
            horizontal:
                size.horizontalPadding -
                (colors.border == null ? 0 : AppBorderWidth.base),
          ),
          // 테두리는 박스 안쪽에 그려진다. 크기 보정은 위 padding에서 한다.
          decoration: BoxDecoration(
            color: colors.background,
            borderRadius: BorderRadius.circular(AppRadius.full),
            border: colors.border == null
                ? null
                : Border.all(color: colors.border!, width: AppBorderWidth.base),
          ),
          // alignment 대신 widthFactor: 1인 Center를 써야 가로가 최대 폭까지 늘어나지 않고
          // 라벨 폭 + 패딩에 맞춰진다. 세로만 가운데 정렬한다.
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textStyle.copyWith(color: colors.foreground),
            ),
          ),
        ),
      ),
    );
  }
}

/// 칩 상태 하나의 색 묶음.
class AppChipColors {
  const AppChipColors({
    required this.background,
    required this.foreground,
    this.border,
  });

  final Color background;
  final Color foreground;
  final Color? border;
}

enum AppChipType {
  fill(
    normal: AppChipColors(
      background: AppColors.surfacePrimary,
      foreground: AppColors.textTertiary,
    ),
    selected: AppChipColors(
      background: AppColors.surfaceInversedLighter,
      foreground: AppColors.textInversed,
    ),
    disabled: AppChipColors(
      background: AppColors.surfaceDisabled,
      foreground: AppColors.textDisabled,
    ),
  ),
  outline(
    normal: AppChipColors(
      background: AppColors.surfacePrimary,
      foreground: AppColors.textTertiary,
      border: AppColors.borderTertiary,
    ),
    selected: AppChipColors(
      background: AppColors.surfaceBrandSecondary,
      foreground: AppColors.textBrand,
      border: AppColors.borderBrand,
    ),
    disabled: AppChipColors(
      background: AppColors.surfacePrimary,
      foreground: AppColors.textDisabled,
      border: AppColors.borderDisabled,
    ),
  );

  const AppChipType({
    required this.normal,
    required this.selected,
    required this.disabled,
  });

  final AppChipColors normal;
  final AppChipColors selected;
  final AppChipColors disabled;
}

enum AppChipSize {
  l(
    height: 44,
    horizontalPadding: AppPadding.p8,
    textStyle: AppTypography.body1Regular,
    selectedTextStyle: AppTypography.body1Bold,
  ),
  m(
    height: 38,
    horizontalPadding: AppPadding.p7,
    textStyle: AppTypography.body2Regular,
    selectedTextStyle: AppTypography.body2Bold,
  ),
  s(
    height: 30,
    horizontalPadding: AppPadding.p6,
    textStyle: AppTypography.body4Regular,
    selectedTextStyle: AppTypography.body4Bold,
  );

  const AppChipSize({
    required this.height,
    required this.horizontalPadding,
    required this.textStyle,
    required this.selectedTextStyle,
  });

  final double height;
  final double horizontalPadding;
  final TextStyle textStyle;
  final TextStyle selectedTextStyle;
}
