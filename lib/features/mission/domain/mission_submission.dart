import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_status.dart';

part 'mission_submission.freezed.dart';

/// 인증 사진 제출 결과. 제출 후 바뀐 미션 상태와 받은 보상(검토 전이면 0).
@freezed
abstract class MissionSubmission with _$MissionSubmission {
  const MissionSubmission._();

  const factory MissionSubmission({
    required MissionStatus status,
    // TODO(#29): 화면시안에는 미션 보상으론 뼈다귀 포인트인데 API 명세에는 rewardXp로 되어있음 확인 필요
    required int earnedXp,
  }) = _MissionSubmission;
}
