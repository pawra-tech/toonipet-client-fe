import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_status.dart';

part 'mission_detail.freezed.dart';

/// 미션 상세(펼침 시트)의 정보. 종류(type)는 화면에 쓰지 않아 두지 않고, 필요하면 목록의 `Mission.type`을 넘긴다.
@freezed
abstract class MissionDetail with _$MissionDetail {
  const MissionDetail._();

  const factory MissionDetail({
    required int id,
    required String title,

    /// 제목 아래 설명 문구
    required String description,
    required String imageUrl,

    /// "미션 내용" 칸의 본문
    required String content,

    /// "달성 조건" 칸의 본문
    required String completionCondition,
    required MissionStatus status,
    // TODO(#28): 화면시안에는 미션 보상으론 뼈다귀 포인트인데 API 명세에는 rewardXp로 되어있음 확인 필요
    required int rewardXp,
  }) = _MissionDetail;
}
