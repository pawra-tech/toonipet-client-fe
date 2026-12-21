import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/components/badge/app_badge.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';

/// 뼈다귀 아이콘이 붙은 미션 보상 뱃지. 공통 `AppBadge`(s)와 같은 모양에 아이콘만 더한다.
/// 미션 카드와 미션 상세가 함께 쓴다.
class RewardBadge extends StatelessWidget {
  const RewardBadge({super.key, required this.point, this.isEarned = false});

  final int point;

  /// 이미 받은 보상이면 회색으로 "+N 획득"이라고 쓴다 (완료한 미션).
  final bool isEarned;

  @override
  Widget build(BuildContext context) {
    const size = AppBadgeSize.s;
    final color = isEarned ? AppBadgeColor.gray : AppBadgeColor.brand;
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
            isEarned ? '+$point 획득' : '+$point',
            maxLines: 1,
            style: size.textStyle.copyWith(color: color.foreground),
          ),
        ],
      ),
    );
  }
}
