import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';

/// 보유 포인트를 뼈다귀 그림과 함께 보여 주는 칩 (표시 전용).
///
/// Figma 구조를 그대로 따른다: 38×38 뼈다귀 칸이 73×36 흰 칩의 왼쪽(칩은 x 14부터)을 덮고,
/// 숫자는 뼈다귀 칸에서 12 떨어진다. 위젯 크기는 Figma 컴포넌트 프레임(뼈다귀 칸 + 칩)과 같다.
class PointChip extends StatelessWidget {
  const PointChip({super.key, required this.point});

  final int point;

  static const chipHeight = 36.0;
  static const _boneSlot = 38.0;
  static const _chipLeft = AppSpacing.s7;

  // 칩 왼쪽 패딩 36 = 칩 시작(14) 기준으로 뼈다귀 칸(38) + 간격 12가 되는 자리.
  static const _labelLeftPadding = AppPadding.p17;

  // 뼈다귀 SVG(42×45)는 흰 외곽선을 포함해 38 칸보다 크므로, 같은 중심에 맞춰 바깥으로 넘친다.
  static const _boneAssetSize = Size(42, 45);
  static const _boneAsset = 'assets/images/point_bone.svg';

  @override
  Widget build(BuildContext context) {
    // TODO(#7): 천 단위 구분(1,000) 표기 여부 디자이너·기획 확인
    final label = '$point';

    return Semantics(
      container: true,
      label: '포인트 $label',
      excludeSemantics: true,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: _chipLeft,
              top: (_boneSlot - chipHeight) / 2,
              bottom: (_boneSlot - chipHeight) / 2,
            ),
            child: Container(
              height: chipHeight,
              padding: const EdgeInsets.only(
                left: _labelLeftPadding,
                right: AppPadding.p4,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfacePrimary,
                borderRadius: BorderRadius.circular(AppRadius.r5),
              ),
              // alignment를 쓰면 Container가 가로로 최대한 늘어나므로 widthFactor: 1인 Center로 숫자 폭에 맞춘다.
              // 칩 높이(36)가 고정이라 앱 전체 상한이 없는 곳(Widgetbook·단독 사용)에서도 직접 제한한다.
              child: Center(
                widthFactor: 1,
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: AppTypography.maxTextScaleFactor,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: AppTypography.body1Bold.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: (_boneSlot - _boneAssetSize.width) / 2,
            top: (_boneSlot - _boneAssetSize.height) / 2,
            child: SvgPicture.asset(
              _boneAsset,
              width: _boneAssetSize.width,
              height: _boneAssetSize.height,
            ),
          ),
        ],
      ),
    );
  }
}
