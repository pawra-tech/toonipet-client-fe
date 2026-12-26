import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission.dart';

/// 미션 목록의 활동 미션 / 장소 미션 탭. 두 탭이 폭을 반씩 나누고 선택한 탭 아래에 선을 긋는다.
class MissionTabBar extends StatelessWidget {
  const MissionTabBar({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final MissionType selected;
  final ValueChanged<MissionType> onSelect;

  /// Figma 실측: 탭 46 + 아래 선 1(`AppBorderWidth.base`)
  static const height = 47.0;

  static String labelOf(MissionType type) => switch (type) {
    MissionType.activity => '활동 미션',
    MissionType.place => '장소 미션',
  };

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final type in MissionType.values)
          Expanded(
            child: _Tab(
              label: labelOf(type),
              isSelected: type == selected,
              onTap: () => onSelect(type),
            ),
          ),
      ],
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected
                    ? AppColors.borderStrong
                    : AppColors.borderDisabled,
                width: AppBorderWidth.base,
              ),
            ),
          ),
          // 큰 글씨에서는 글자 높이만큼 늘어나도록 최소 높이로 두고, 높이는 글자에 맞춘다(heightFactor 1).
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: MissionTabBar.height),
            child: Align(
              heightFactor: 1,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: AppTypography.body3Bold.copyWith(
                  color: isSelected
                      ? AppColors.textSecondary
                      : AppColors.textQuinary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
