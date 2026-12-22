import 'package:toonipet_client_fe/features/mission/domain/mission.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_detail.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_repository.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_status.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_submission.dart';

/// 미션 API가 정해지기 전까지 쓰는 가짜 구현. Figma 목록 시안의 미션을 돌려준다.
///
/// 명세가 회의에서 바뀔 수 있어 응답 모델(JSON) 대신 도메인 모델을 바로 돌려준다.
/// 시작한 미션의 상태는 이 인스턴스가 기억해, 앱을 다시 켜기 전까지 목록·상세에 반영된다.
// TODO(#27): API 연동 시 이 Fake와 assets/images/mission_sample.jpg(Widgetbook 샘플과 공용)를 함께 정리
class FakeMissionRepository implements MissionRepository {
  FakeMissionRepository({
    this.shouldFail = false,
    this.delay = const Duration(milliseconds: 800),
  });

  /// true면 [delay] 뒤 예외를 던진다. 에러 화면 확인용(테스트·Widgetbook)이며 앱에서는 false다.
  final bool shouldFail;

  /// 로딩 화면이 보이도록 넣는 응답 지연
  final Duration delay;

  static const _imageUrl = 'asset:///assets/images/mission_sample.jpg';

  /// 시작·포기로 바뀐 미션 상태 (미션 ID → 상태)
  final _changedStatuses = <int, MissionStatus>{};

  /// 활동 미션. 지역과 무관하다.
  static const activityMissions = <Mission>[
    Mission(
      id: 1,
      type: MissionType.activity,
      title: '산책하러 나가기',
      summary: '간단하게 산책하러 가볼까요?',
      imageUrl: _imageUrl,
      status: MissionStatus.inProgress,
      rewardXp: 160,
    ),
    Mission(
      id: 2,
      type: MissionType.activity,
      title: '기본 훈련하기',
      summary: '앉아, 기다려를 함께 연습해 보세요',
      imageUrl: _imageUrl,
      status: MissionStatus.available,
      rewardXp: 100,
    ),
    Mission(
      id: 3,
      type: MissionType.activity,
      title: '온라인 매장 구매하기',
      summary: '반려동물 용품을 구매해 보세요',
      imageUrl: _imageUrl,
      status: MissionStatus.completed,
      rewardXp: 200,
    ),
    Mission(
      id: 4,
      type: MissionType.activity,
      title: '간식 만들어주기',
      summary: '집에서 건강한 간식을 만들어 보세요',
      imageUrl: _imageUrl,
      status: MissionStatus.completed,
      rewardXp: 120,
    ),
  ];

  /// 장소 미션과 그 미션이 속한 시·군·구 코드 (`FakeRegionRepository.regions` 기준).
  /// 도메인 `Mission`에는 지역이 없어 Fake 안에서만 지역 필터용으로 짝지어 둔다.
  /// 미션과 지역의 관계는 명세·시안 어디에도 없어 필터·빈 상태 확인용으로 임의로 붙인 값이다.
  static const placeMissions = <(Mission, String)>[
    (
      Mission(
        id: 11,
        type: MissionType.place,
        title: '업장 이용하기',
        summary: '제휴 업장을 방문해 서비스를 이용해 보세요',
        imageUrl: _imageUrl,
        status: MissionStatus.inProgress,
        rewardXp: 160,
      ),
      '28185',
    ),
    (
      Mission(
        id: 12,
        type: MissionType.place,
        title: '애견카페 방문하기',
        summary: '근처 애견카페에서 즐거운 시간을 보내요',
        imageUrl: _imageUrl,
        status: MissionStatus.available,
        rewardXp: 150,
      ),
      '28185',
    ),
    (
      Mission(
        id: 13,
        type: MissionType.place,
        title: '동물병원 건강검진',
        summary: '정기 검진으로 건강을 챙겨요',
        imageUrl: _imageUrl,
        status: MissionStatus.inProgress,
        rewardXp: 200,
      ),
      '28200',
    ),
    (
      Mission(
        id: 14,
        type: MissionType.place,
        title: '펫 미용실 방문하기',
        summary: '제휴 미용실에서 미용을 받아 보세요',
        imageUrl: _imageUrl,
        status: MissionStatus.completed,
        rewardXp: 180,
      ),
      '28185',
    ),
    (
      Mission(
        id: 15,
        type: MissionType.place,
        title: '반려견 놀이터 가기',
        summary: '넓은 놀이터에서 마음껏 뛰어놀아요',
        imageUrl: _imageUrl,
        status: MissionStatus.completed,
        rewardXp: 160,
      ),
      '11440',
    ),
    (
      Mission(
        id: 16,
        type: MissionType.place,
        title: '펫 동반 식당 방문하기',
        summary: '반려동물과 함께 식사할 수 있는 곳을 찾아가 보세요',
        imageUrl: _imageUrl,
        status: MissionStatus.available,
        rewardXp: 150,
      ),
      '28185',
    ),
    (
      Mission(
        id: 17,
        type: MissionType.place,
        title: '애견 수영장 가기',
        summary: '전용 수영장에서 신나게 물놀이해요',
        imageUrl: _imageUrl,
        status: MissionStatus.inProgress,
        rewardXp: 180,
      ),
      '28237',
    ),
    (
      Mission(
        id: 18,
        type: MissionType.place,
        title: '펫 사진 스튜디오 촬영하기',
        summary: '전문 스튜디오에서 기념 사진을 남겨 보세요',
        imageUrl: _imageUrl,
        status: MissionStatus.available,
        rewardXp: 200,
      ),
      '11680',
    ),
  ];

  /// 상세 화면 문구 (미션 ID → 설명·미션 내용·달성 조건). Figma 상세 시안 문구를 바탕으로 만든 샘플이다.
  static const details = <int, (String, String, String)>{
    1: (
      '우리에게 평범한 산책길도 반려동물에게는 하루 중 가장 설레는 순간일지 몰라요.',
      '반려동물과 함께 20분 이상 산책해 보세요.',
      '산책하는 모습을 찍은 사진을 제출하면 완료돼요.',
    ),
    2: (
      '짧은 훈련도 매일 반복하면 반려동물과 더 잘 통하게 돼요.',
      '앉아, 기다려를 각각 5번씩 연습해 보세요.',
      '훈련하는 모습을 찍은 사진을 제출하면 완료돼요.',
    ),
    3: (
      '필요한 용품을 미리 챙겨 두면 반려 생활이 한결 편해져요.',
      '제휴 온라인 매장에서 반려동물 용품을 구매해 보세요.',
      '주문 내역 화면을 캡처해 제출하면 완료돼요.',
    ),
    4: (
      '직접 만든 간식은 반려동물에게 특별한 선물이 돼요.',
      '반려동물이 먹을 수 있는 재료로 간식을 만들어 보세요.',
      '만든 간식 사진을 제출하면 완료돼요.',
    ),
    11: (
      '동네 제휴 업장에서 반려동물과 새로운 경험을 해 보세요.',
      '등록된 제휴 업장을 방문해 서비스를 이용해 보세요.',
      '방문 인증 사진을 제출하고, 업장에서 확인하면 완료돼요.',
    ),
    12: (
      '다른 친구들을 만나는 시간은 반려동물에게 좋은 자극이 돼요.',
      '근처 제휴 애견카페를 방문해 보세요.',
      '방문 인증 사진을 제출하고, 업장에서 확인하면 완료돼요.',
    ),
    13: (
      '정기 검진은 아프기 전에 건강을 지키는 가장 좋은 방법이에요.',
      '제휴 동물병원에서 건강검진을 받아 보세요.',
      '진료 영수증이나 방문 사진을 제출하고, 병원에서 확인하면 완료돼요.',
    ),
    14: (
      '깔끔한 미용은 반려동물의 피부 건강에도 도움이 돼요.',
      '제휴 미용실에서 미용을 받아 보세요.',
      '방문 인증 사진을 제출하고, 업장에서 확인하면 완료돼요.',
    ),
    15: (
      '넓은 곳에서 마음껏 뛰는 시간은 반려동물의 스트레스를 풀어 줘요.',
      '반려견 놀이터에서 30분 이상 놀아 보세요.',
      '놀이터에서 찍은 사진을 제출하면 완료돼요.',
    ),
    16: (
      '반려동물과 함께하는 식사는 특별한 추억이 돼요.',
      '반려동물 동반이 가능한 제휴 식당을 방문해 보세요.',
      '방문 인증 사진을 제출하고, 업장에서 확인하면 완료돼요.',
    ),
    17: (
      '물놀이는 관절에 부담이 적은 좋은 운동이에요.',
      '제휴 애견 수영장을 이용해 보세요.',
      '방문 인증 사진을 제출하고, 업장에서 확인하면 완료돼요.',
    ),
    18: (
      '오늘의 모습을 사진으로 남겨 두면 오래 기억할 수 있어요.',
      '제휴 사진 스튜디오에서 기념 사진을 찍어 보세요.',
      '촬영 사진을 제출하고, 스튜디오에서 확인하면 완료돼요.',
    ),
  };

  /// 시작·포기로 바뀐 상태를 반영한 미션
  Mission _current(Mission mission) {
    final changed = _changedStatuses[mission.id];
    return changed == null ? mission : mission.copyWith(status: changed);
  }

  Mission _find(int missionId) {
    final all = [
      ...activityMissions,
      for (final (mission, _) in placeMissions) mission,
    ];
    for (final mission in all) {
      if (mission.id == missionId) return _current(mission);
    }
    throw StateError('FakeMissionRepository: 미션 $missionId 없음');
  }

  Future<void> _respond() async {
    await Future<void>.delayed(delay);
    if (shouldFail) {
      throw Exception('FakeMissionRepository: shouldFail');
    }
  }

  @override
  Future<MissionDetail> fetchMissionDetail(int missionId) async {
    await _respond();
    final mission = _find(missionId);
    final (description, content, completionCondition) =
        details[missionId] ?? ('', '', '');
    return MissionDetail(
      id: mission.id,
      title: mission.title,
      description: description,
      imageUrl: mission.imageUrl,
      content: content,
      completionCondition: completionCondition,
      status: mission.status,
      rewardXp: mission.rewardXp,
    );
  }

  @override
  Future<void> startMission(int missionId) async {
    await _respond();
    final mission = _find(missionId);
    if (mission.status != MissionStatus.available) {
      throw StateError('FakeMissionRepository: 수락 전 미션만 시작할 수 있음');
    }
    _changedStatuses[missionId] = MissionStatus.inProgress;
  }

  @override
  Future<MissionSubmission> submitMission(
    int missionId,
    String photoPath,
  ) async {
    await _respond();
    final mission = _find(missionId);
    if (mission.status != MissionStatus.inProgress) {
      throw StateError('FakeMissionRepository: 진행 중 미션만 제출할 수 있음');
    }
    // 실제 서버에서는 제출 뒤 검토가 끝나야 완료·보상이 정해지므로 진행 중 그대로, 보상 0을 돌려준다.
    return const MissionSubmission(
      status: MissionStatus.inProgress,
      earnedXp: 0,
    );
  }

  @override
  Future<void> giveUpMission(int missionId) async {
    await _respond();
    final mission = _find(missionId);
    if (mission.status != MissionStatus.inProgress) {
      throw StateError('FakeMissionRepository: 진행 중 미션만 포기할 수 있음');
    }
    _changedStatuses[missionId] = MissionStatus.available;
  }

  @override
  Future<List<Mission>> fetchMissions({
    required MissionType type,
    MissionStatus? status,
    String? regionCode,
  }) async {
    await _respond();
    final missions = switch (type) {
      MissionType.activity => activityMissions,
      // 시·군·구 코드가 시·도 코드로 시작하므로 시·도를 넘기면 그 시·도 전체가 걸린다.
      MissionType.place => [
        for (final (mission, districtCode) in placeMissions)
          if (regionCode == null || districtCode.startsWith(regionCode))
            mission,
      ],
    };
    return [
      for (final mission in missions.map(_current))
        if (status == null || mission.status == status) mission,
    ];
  }
}
