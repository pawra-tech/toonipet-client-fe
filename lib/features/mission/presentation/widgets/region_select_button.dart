import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';

/// 미션 화면 상단의 지역 선택 버튼 (위치 아이콘 · 지역명 · 화살표).
/// [isOpen]이면 지역 선택 패널가 열린 상태로 주황 강조와 위쪽 화살표를 보여 준다.
class RegionSelectButton extends StatelessWidget {
  const RegionSelectButton({
    super.key,
    required this.label,
    required this.onTap,
    this.isOpen = false,
  });

  /// 표시할 지역명 (예: "인천광역시 연수구").
  final String label;
  final VoidCallback onTap;
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final textColor = isOpen ? AppColors.textBrand : AppColors.textSecondary;
    final arrowColor = isOpen ? AppColors.iconBrand : AppColors.iconTertiary;

    return Semantics(
      button: true,
      expanded: isOpen,
      label: '지역 선택, $label',
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            AppPadding.p4,
            AppPadding.p3,
            AppPadding.p5,
            AppPadding.p3,
          ),
          decoration: BoxDecoration(
            color: isOpen
                ? AppColors.surfaceBrandSecondary
                : AppColors.surfaceSecondary,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          // 테두리는 위에 덧그려 열고 닫을 때 버튼 크기가 바뀌지 않게 한다
          // (decoration의 테두리는 Container 안쪽 여백에 더해진다).
          foregroundDecoration: isOpen
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(
                    color: AppColors.borderBrand,
                    width: AppBorderWidth.base,
                  ),
                )
              : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppIcon(
                AppIcons.mapPin,
                size: AppIconSize.s,
                isFilled: true,
                color: AppColors.iconBrand,
              ),
              const SizedBox(width: AppSpacing.s1),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body4Medium.copyWith(color: textColor),
                ),
              ),
              const SizedBox(width: AppSpacing.s1),
              AppIcon(
                isOpen ? AppIcons.chevronUp : AppIcons.chevronDown,
                size: AppIconSize.s,
                color: arrowColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
