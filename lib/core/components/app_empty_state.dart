import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_button_size.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_solid_button.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';

// TODO(#6): Figma 보드 설명에는 아이콘이 있으나 예시가 없음. 종류·크기·색·제목과의 간격 디자이너 확인 후 선택 파라미터로 추가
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

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTypography.heading2Bold.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        if (description != null) ...[
          const SizedBox(height: AppSpacing.s1),
          Text(
            description,
            textAlign: TextAlign.center,
            style: AppTypography.body2Regular.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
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
    );
  }
}
