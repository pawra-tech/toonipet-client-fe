import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/components/badge/app_badge.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_gradients.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';

/// 홈 하단의 반려동물 상태 카드 (이름 · 레벨 · 경험치 진행률). 가로로 꽉 채우며 화면 좌우 여백은 부모가 준다.
class PetStatusCard extends StatelessWidget {
  const PetStatusCard({
    super.key,
    required this.name,
    required this.level,
    required this.progress,
  });

  final String name;
  final int level;

  /// 다음 레벨까지의 진행률 (0.0 ~ 1.0). 범위를 벗어나면 잘라서 그린다.
  final double progress;

  static const barHeight = 26.0;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    // 꽉 차기 전에는 100%로 보이지 않도록 내림한다. 0.57 * 100 = 56.999…처럼 부동소수점 오차로
    // 한 칸 내려가지 않게 아주 작은 값을 더한다.
    final percent = (clamped * 100 + 1e-9).floor();
    final textStyle = AppTypography.heading2Bold.copyWith(
      color: AppColors.textSecondary,
    );

    return Semantics(
      container: true,
      label: '$name, 레벨 $level, 경험치 $percent%',
      excludeSemantics: true,
      child: Container(
        width: double.infinity,
        // Figma: 이름 위 22, 이름 줄(27) → 바 10, 바(26) 아래 27, 좌우 26 = 높이 112
        // TODO(#7): 바 아래 패딩 Figma 27은 패딩 토큰에 없어 임시로 26(p13) 사용 (높이 111). 디자이너 확인 후 보정
        padding: const EdgeInsets.fromLTRB(
          AppPadding.p13,
          AppPadding.p11,
          AppPadding.p13,
          AppPadding.p13,
        ),
        decoration: BoxDecoration(
          color: AppColors.surfacePrimary,
          borderRadius: BorderRadius.circular(AppRadius.r8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                // 이름+뱃지 묶음이 남는 폭을 모두 차지해야 퍼센트가 오른쪽 끝에 붙는다.
                // (Flexible과 Spacer를 나란히 두면 남는 폭을 반씩 나눠 퍼센트가 가운데로 밀린다)
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textStyle,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s6),
                      AppBadge(label: 'LV.$level', size: AppBadgeSize.m),
                    ],
                  ),
                ),
                // TODO(#7): 이름이 길어 말줄임되면 LV 뱃지와 퍼센트가 붙는다. Figma에 이 경우 간격이 없어 디자이너 확인 후 최소 간격 추가
                Text('$percent%', style: textStyle),
              ],
            ),
            const SizedBox(height: AppSpacing.s5),
            _ProgressBar(progress: clamped),
          ],
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(AppRadius.r8));

    return Container(
      height: PetStatusCard.barHeight,
      decoration: const BoxDecoration(
        color: AppColors.surfaceTertiary,
        borderRadius: radius,
      ),
      // 채움 폭이 바 높이(26)보다 좁으면(약 8% 미만) Flutter가 채움 모서리를 폭/2로 줄여 세로 막대가 되고,
      // 트랙의 둥근 끝 바깥으로 삐져나온다. 트랙 모양으로 잘라 어떤 진행률에서도 트랙 안에만 그린다.
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: progress,
        heightFactor: 1,
        child: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: AppGradients.progress,
            borderRadius: radius,
          ),
        ),
      ),
    );
  }
}
