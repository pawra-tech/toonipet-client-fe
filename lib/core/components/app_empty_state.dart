import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_button_size.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_solid_button.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';

// TODO(#6): Figma 컴포넌트에 Icon 교체 속성(기본 flag)은 있으나 실제 아이콘 레이어가 없음. 종류·크기·색·위치 디자이너 확인 후 선택 파라미터로 추가
/// 목록이 비었을 때 보여 주는 안내 (제목 · 설명 · 선택 버튼). 가운데 정렬이며 위치는 부모가 정한다.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.title,
    this.description,
    this.actionLabel,
    this.onAction,
  }) : assert(
         (actionLabel == null) == (onAction == null),
         'actionLabel과 onAction은 함께 지정해야 합니다.',
       );

  final String title;
  final String? description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final description = this.description;
    final actionLabel = this.actionLabel;

    // Figma 컴포넌트 오토레이아웃: 위 패딩 52, 제목·설명 묶음과 버튼 사이 16, 나머지 패딩 0.
    return Padding(
      padding: const EdgeInsets.only(top: AppPadding.p21),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.heading2Bold.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          // 제목(줄높이 27)과 설명(22)은 간격 없이 붙는다 (Figma 묶음 높이 49).
          if (description != null)
            Text(
              description,
              textAlign: TextAlign.center,
              style: AppTypography.body2Regular.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          if (actionLabel != null) ...[
            const SizedBox(height: AppSpacing.s8),
            AppSolidButton(
              label: actionLabel,
              variant: SolidButtonVariant.secondary,
              size: AppButtonSize.m,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}
