import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';

/// 홈 상단의 바로가기 버튼 (예: 꾸미기). [hasNewBadge]면 라벨 오른쪽 위에 빨간 점을 띄운다.
class QuickMenuButton extends StatelessWidget {
  const QuickMenuButton({
    super.key,
    required this.label,
    required this.image,
    required this.onTap,
    this.hasNewBadge = false,
  });

  final String label;

  final Widget image;
  final VoidCallback onTap;
  final bool hasNewBadge;

  /// Figma 카드 폭. 큰 글씨에서 라벨이 길어지면 이보다 넓어진다.
  static const minWidth = 73.0;

  // Figma: 위 12 + 그림 33 + 간격 8 + 라벨 줄높이 24 + 아래 12 = 높이 89.
  // 그림 영역은 셔츠 SVG 원본 크기(38×33)이고 카드 가운데에 놓여 좌우가 약 17.5가 된다 (Figma 17.8).
  static const _imageHeight = 33.0;
  static const _imageSize = Size(38, _imageHeight);
  static const _labelTop = AppPadding.p6 + _imageHeight + AppSpacing.s4;
  static const _badgeSize = 4.0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: hasNewBadge ? '$label, 새 소식 있음' : label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minWidth: minWidth),
          decoration: BoxDecoration(
            color: AppColors.surfacePrimary,
            borderRadius: BorderRadius.circular(AppRadius.r6),
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppPadding.p7,
                  AppPadding.p6,
                  AppPadding.p7,
                  AppPadding.p6,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox.fromSize(size: _imageSize, child: image),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      label,
                      maxLines: 1,
                      style: AppTypography.body1Medium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (hasNewBadge)
                // Figma: 점은 카드 오른쪽에서 12, 라벨 윗선에 맞춘다.
                const Positioned(
                  top: _labelTop,
                  right: AppPadding.p6,
                  child: SizedBox.square(
                    dimension: _badgeSize,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.iconRed,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
