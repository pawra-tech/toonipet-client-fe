import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_status.dart';

part 'mission.freezed.dart';

/// 미션 목록 카드 한 장의 요약 정보 (미션 목록 조회 `GET /api/v1/missions`).
@freezed
abstract class Mission with _$Mission {
  const Mission._();

  const factory Mission({
    required int id,
    required MissionType type,
    required String title,

    /// 미션 내용을 한 줄로 줄인 문구 (카드 설명 줄)
    required String summary,

    /// 썸네일. 상세의 대표 이미지와 같은 URL이다.
    required String imageUrl,
    required MissionStatus status,
    // TODO(#27): 화면시안에는 미션 보상으론 뼈다귀 포인트인데 API 명세에는 rewardXp로 되어있음 확인 필요
    required int rewardXp,
  }) = _Mission;
}

/// 미션 종류. 목록의 활동·장소 탭을 나누며, 지역 필터는 장소 미션에만 적용한다.
enum MissionType { activity, place }
