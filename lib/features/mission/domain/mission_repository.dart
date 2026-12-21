import 'package:toonipet_client_fe/features/mission/domain/mission.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_detail.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_status.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_submission.dart';

/// 미션 조회·진행 (`/api/v1/missions`).
abstract interface class MissionRepository {
  /// [type] 탭의 미션 목록을 가져온다. [status]가 null이면 전체, [regionCode]는 장소 미션에만 적용한다.
  /// 목록이 없으면 빈 리스트, 네트워크·인증 오류는 예외로 던진다.
  // TODO(#27): 명세 요청 파라미터는 status뿐. type·지역 쿼리 파라미터 추가와 지역 코드 형식 백엔드 확인 필요
  Future<List<Mission>> fetchMissions({
    required MissionType type,
    MissionStatus? status,
    String? regionCode,
  });

  /// 미션 상세(설명·미션 내용·달성 조건 포함)를 가져온다. 없는 미션이면 예외를 던진다.
  // TODO(#28): 미션 상세 API 명세 확인 필요(전체 회의)
  Future<MissionDetail> fetchMissionDetail(int missionId);

  /// 미션을 수락(시작)해 상태를 진행 중(`IN_PROGRESS`)으로 바꾼다. 수락 전 미션이 아니면 예외를 던진다.
  // TODO(#28): 미션 수락 API 명세 확인 필요(전체 회의)
  Future<void> startMission(int missionId);

  /// 진행 중 미션에 인증 사진([photoPath], 기기 안 파일 경로)을 제출한다. 제출 뒤에는 검토가 끝날 때까지
  /// 진행 중(화면에서 "대기중")으로 남는다. 진행 중 미션이 아니면 예외를 던진다.
  // TODO(#29): 업로드 방식(multipart / presigned URL)·이미지 용량·형식 제한이 전체 회의 안건. 정해지면 시그니처를 맞춘다
  Future<MissionSubmission> submitMission(int missionId, String photoPath);

  /// 진행 중 미션을 포기해 수락 전(`AVAILABLE`)으로 되돌린다. 진행 중 미션이 아니면 예외를 던진다.
  // TODO(#29): 미션 포기 API 유무 확인 필요(전체 회의)
  Future<void> giveUpMission(int missionId);
}
