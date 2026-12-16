import 'package:freezed_annotation/freezed_annotation.dart';

part 'growth.freezed.dart';

/// 아바타의 레벨과 경험치 (API-006 성장 상태).
@freezed
abstract class Growth with _$Growth {
  const Growth._();

  const factory Growth({
    required int level,

    /// 현재 레벨에서 쌓은 경험치
    required int currentXp,

    /// 다음 레벨까지 필요한 경험치
    required int nextLevelXp,
    required String avatarImageUrl,
  }) = _Growth;

  /// 다음 레벨까지의 진행률 (0.0 ~ 1.0). 명세상 앱이 `currentXp / nextLevelXp`로 계산한다.
  double get progress {
    // TODO(#7): 최고 레벨일 때의 응답 규칙이 명세에서 미정. 그 전까지 nextLevelXp가 0 이하면 꽉 찬 것으로 본다
    if (nextLevelXp <= 0) return 1;
    return (currentXp / nextLevelXp).clamp(0.0, 1.0);
  }
}
