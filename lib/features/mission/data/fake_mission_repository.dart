import 'package:toonipet_client_fe/features/mission/domain/mission.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_repository.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_status.dart';

/// 미션 API가 정해지기 전까지 쓰는 가짜 구현. Figma 목록 시안의 미션을 돌려준다.
///
/// 명세가 회의에서 바뀔 수 있어 응답 모델(JSON) 대신 도메인 모델을 바로 돌려준다.
// TODO(#27): API 연동 시 이 Fake와 assets/images/mission_sample.jpg(Widgetbook 샘플과 공용)를 함께 정리
class FakeMissionRepository implements MissionRepository {
  const FakeMissionRepository({
    this.shouldFail = false,
    this.delay = const Duration(milliseconds: 800),
  });

  /// true면 [delay] 뒤 예외를 던진다. 에러 화면 확인용(테스트·Widgetbook)이며 앱에서는 false다.
  final bool shouldFail;

  /// 로딩 화면이 보이도록 넣는 응답 지연
  final Duration delay;

  static const _imageUrl = 'asset:///assets/images/mission_sample.jpg';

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

  @override
  Future<List<Mission>> fetchMissions({
    required MissionType type,
    MissionStatus? status,
    String? regionCode,
  }) async {
    await Future<void>.delayed(delay);
    if (shouldFail) {
      throw Exception('FakeMissionRepository: shouldFail');
    }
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
      for (final mission in missions)
        if (status == null || mission.status == status) mission,
    ];
  }
}
