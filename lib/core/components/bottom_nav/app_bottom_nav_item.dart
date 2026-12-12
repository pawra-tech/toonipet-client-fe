import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/components/app_icon.dart';
import 'package:toonipet_client_fe/core/components/bottom_nav/app_bottom_nav.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';

// TODO(#6): go_router 도입 시 Shell(lib/core/route/)로 이동
const navDestinations = [
  (icon: AppIcons.home, label: '홈'),
  (icon: AppIcons.flag, label: '미션'),
  (icon: AppIcons.basket, label: '상점'),
  (icon: AppIcons.user, label: '마이'),
];

/// [AppBottomNav]의 탭 한 칸. 선택 배경(인디케이터)은 바가 그리므로 여기서는 그리지 않는다.
class AppBottomNavItem extends StatelessWidget {
  const AppBottomNavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final AppIcons icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  static const _maxLabelTextScale = 1.3;

  // Figma 탭 프레임: 아이콘 영역 29(아이콘 아래 정렬, 위 여백 5) + 라벨 영역 25(가운데 정렬).
  // 둘의 합이 칸 높이 54와 같아야 한다. 라벨 영역은 1.3배 글자(줄높이 약 21)까지 담는다.
  static const _iconAreaHeight = 29.0;
  static const _labelAreaHeight = AppBottomNav.itemHeight - _iconAreaHeight;

  @override
  Widget build(BuildContext context) {
    assert(icon.hasFill);
    // container가 없으면 Row 안의 탭들이 한 접근성 노드로 합쳐져 탭별 선택 상태를 읽지 못한다.
    return Semantics(
      container: true,
      selected: isSelected,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: AppBottomNav.itemHeight,
          child: Column(
            children: [
              SizedBox(
                height: _iconAreaHeight,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  // TODO(#6): 선택 아이콘은 Figma에서 Semantic에 없는 gray900, iconPrimary로 통일. 디자이너 확인 후 반영
                  child: AppIcon(
                    icon,
                    isFilled: isSelected,
                  ),
                ),
              ),
              SizedBox(
                height: _labelAreaHeight,
                child: Center(child: _itemLabel()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _itemLabel() {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _maxLabelTextScale,
      child: Text(
        label,
        style: AppTypography.caption1Regular.copyWith(
          color: AppColors.textPrimary,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
