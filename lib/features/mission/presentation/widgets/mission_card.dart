import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:toonipet_client_fe/core/components/badge/app_badge.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';

/// 미션 카드에 표시하는 진행 상태. Figma `미션 컴포넌트 › Mission Card`의 State.
enum MissionCardStatus {
  /// 아직 시작하지 않은 미션. 보상 뱃지만 보인다.
  available,

  /// 시작했고 인증·검토를 기다리는 미션.
  waiting,

  /// 완료한 미션. 썸네일에 완료 표시를 덮고 보상을 "획득"으로 표기한다.
  completed,
}

/// 미션 목록의 카드 한 장 (썸네일 · 제목 · 설명 · 상태·보상 뱃지). 가로로 꽉 채우며 화면 좌우 여백은 부모가 준다.
class MissionCard extends StatelessWidget {
  const MissionCard({
    super.key,
    required this.title,
    required this.summary,
    required this.rewardPoint,
    required this.thumbnail,
    this.status = MissionCardStatus.available,
    this.onTap,
  });

  final String title;

  /// 미션 내용 한 줄 요약 (`Mission.summary`)
  final String summary;

  /// 완료 시 받는(받은) 뼈다귀 포인트.
  final int rewardPoint;

  /// 미션 대표 이미지. 서버 이미지는 `NetworkImage`, 샘플은 `AssetImage`로 넘긴다.
  final ImageProvider thumbnail;
  final MissionCardStatus status;
  final VoidCallback? onTap;

  static const thumbnailSize = 74.0;

  @override
  Widget build(BuildContext context) {
    final isCompleted = status == MissionCardStatus.completed;
    final statusLabel = switch (status) {
      MissionCardStatus.available => null,
      MissionCardStatus.waiting => '대기중',
      MissionCardStatus.completed => '완료',
    };
    final rewardLabel = isCompleted ? '+$rewardPoint 획득' : '+$rewardPoint';

    return Semantics(
      container: true,
      button: onTap != null,
      // 하위 의미 정보를 묶어 버리므로 탭 동작도 여기서 직접 알린다.
      onTap: onTap,
      label: [
        title,
        summary,
        ?statusLabel,
        isCompleted ? '뼈다귀 $rewardPoint개 획득' : '보상 뼈다귀 $rewardPoint개',
      ].join(', '),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.all(AppPadding.p8),
          decoration: BoxDecoration(
            color: AppColors.surfacePrimary,
            borderRadius: BorderRadius.circular(AppRadius.r7),
          ),
          child: Row(
            children: [
              _Thumbnail(image: thumbnail, isCompleted: isCompleted),
              const SizedBox(width: AppSpacing.s6),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // TODO(#26): 긴 제목·설명을 한 줄 말줄임으로 자를지 디자이너·기획 확인
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body1Bold.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Text(
                      summary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body4Regular.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    // 큰 글씨에서 뱃지가 한 줄을 넘으면 다음 줄로 내린다.
                    Wrap(
                      spacing: AppSpacing.s2,
                      runSpacing: AppSpacing.s2,
                      children: [
                        if (statusLabel != null) AppBadge(label: statusLabel),
                        _RewardBadge(
                          label: rewardLabel,
                          color: isCompleted
                              ? AppBadgeColor.gray
                              : AppBadgeColor.brand,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.image, required this.isCompleted});

  final ImageProvider image;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.r3),
      child: SizedBox.square(
        dimension: MissionCard.thumbnailSize,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image(
              image: image,
              fit: BoxFit.cover,
              // TODO(#26): 이미지 로드 실패 시 대체 화면 디자이너 확인. 그 전까지는 빈 회색 칸
              errorBuilder: (context, error, stackTrace) =>
                  const ColoredBox(color: AppColors.surfaceTertiary),
            ),
            if (isCompleted) ...[
              const ColoredBox(color: AppColors.overlayScrim),
              const Center(child: _CompletedMark()),
            ],
          ],
        ),
      ),
    );
  }
}

/// 완료 표시: 주황 원 안에 흰 체크. Figma에서 아이콘 세트가 아니라 원과 체크 벡터로 만든 요소라
/// 체크는 Figma에서 내보낸 SVG를 쓰고 색만 토큰으로 입힌다.
class _CompletedMark extends StatelessWidget {
  const _CompletedMark();

  static const _circleSize = 32.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _circleSize,
      height: _circleSize,
      decoration: const BoxDecoration(
        color: AppColors.surfaceBrand,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: SvgPicture.asset(
        'assets/images/mission_check.svg',
        colorFilter: const ColorFilter.mode(
          AppColors.iconInversed,
          BlendMode.srcIn,
        ),
      ),
    );
  }
}

/// 뼈다귀 아이콘이 붙은 보상 뱃지. 공통 `AppBadge`(s)와 같은 모양에 아이콘만 더한다.
class _RewardBadge extends StatelessWidget {
  const _RewardBadge({required this.label, required this.color});

  final String label;
  final AppBadgeColor color;

  @override
  Widget build(BuildContext context) {
    const size = AppBadgeSize.s;
    return Container(
      height: size.height,
      padding: EdgeInsets.symmetric(horizontal: size.horizontalPadding),
      decoration: BoxDecoration(
        color: color.background,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // TODO(#26): Figma는 14×14. AppIconSize에 없어 s(16)로 대체, 디자이너 확인 후 xs 추가 검토
          AppIcon(
            AppIcons.bone,
            size: AppIconSize.s,
            isFilled: true,
            color: color.foreground,
          ),
          const SizedBox(width: AppSpacing.s1),
          Text(
            label,
            maxLines: 1,
            style: size.textStyle.copyWith(color: color.foreground),
          ),
        ],
      ),
    );
  }
}
