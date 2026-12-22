import 'package:flutter/widgets.dart';
import 'package:toonipet_client_fe/core/components/badge/app_badge.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';

/// 뼈다귀 아이콘이 붙은 미션 보상 뱃지. 공통 `AppBadge`(s)에 앞 아이콘을 켠 모양이다.
/// 미션 카드와 미션 상세가 "받을 보상 / 받은 보상" 표기 규칙을 함께 쓰도록 한곳에 둔다.
class RewardBadge extends StatelessWidget {
  const RewardBadge({super.key, required this.point, this.isEarned = false});

  final int point;

  /// 이미 받은 보상이면 회색으로 "+N 획득"이라고 쓴다 (완료한 미션).
  final bool isEarned;

  @override
  Widget build(BuildContext context) {
    return AppBadge(
      label: isEarned ? '+$point 획득' : '+$point',
      color: isEarned ? AppBadgeColor.gray : AppBadgeColor.brand,
      leadingIcon: AppIcons.bone,
    );
  }
}
