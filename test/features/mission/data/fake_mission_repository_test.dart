import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_mission_repository.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_status.dart';

void main() {
  final repository = FakeMissionRepository(delay: Duration.zero);

  Future<List<int>> fetchIds({
    required MissionType type,
    MissionStatus? status,
    String? regionCode,
  }) async => [
    for (final mission in await repository.fetchMissions(
      type: type,
      status: status,
      regionCode: regionCode,
    ))
      mission.id,
  ];

  test('종류별로 해당 탭의 미션만 돌려준다', () async {
    final activity = await repository.fetchMissions(type: MissionType.activity);
    final place = await repository.fetchMissions(type: MissionType.place);

    expect(activity, isNotEmpty);
    expect(activity.every((m) => m.type == MissionType.activity), isTrue);
    expect(place, isNotEmpty);
    expect(place.every((m) => m.type == MissionType.place), isTrue);
  });

  test('상태를 넘기면 그 상태만, 없으면 전체를 돌려준다', () async {
    expect(
      await fetchIds(type: MissionType.activity),
      [1, 2, 3, 4],
    );
    expect(
      await fetchIds(
        type: MissionType.activity,
        status: MissionStatus.inProgress,
      ),
      [1],
    );
    expect(
      await fetchIds(
        type: MissionType.activity,
        status: MissionStatus.completed,
      ),
      [3, 4],
    );
  });

  test('장소 미션은 시·군·구 코드면 그 구만, 시·도 코드면 시·도 전체를 거른다', () async {
    expect(
      await fetchIds(type: MissionType.place, regionCode: '28185'),
      [11, 12, 14, 16],
    );
    expect(
      await fetchIds(type: MissionType.place, regionCode: '28'),
      [11, 12, 13, 14, 16, 17],
    );
    expect(
      await fetchIds(type: MissionType.place),
      [11, 12, 13, 14, 15, 16, 17, 18],
    );
  });

  test('지역과 상태를 함께 거른다', () async {
    expect(
      await fetchIds(
        type: MissionType.place,
        status: MissionStatus.completed,
        regionCode: '28',
      ),
      [14],
    );
  });

  test('미션이 없는 지역이면 빈 목록을 돌려준다', () async {
    expect(
      await fetchIds(type: MissionType.place, regionCode: '26'),
      isEmpty,
    );
  });

  test('활동 미션에는 지역 코드를 적용하지 않는다', () async {
    expect(
      await fetchIds(type: MissionType.activity, regionCode: '26'),
      [1, 2, 3, 4],
    );
  });

  test('shouldFail이면 예외를 던진다', () async {
    final failing = FakeMissionRepository(
      shouldFail: true,
      delay: Duration.zero,
    );

    await expectLater(
      failing.fetchMissions(type: MissionType.activity),
      throwsException,
    );
  });

  group('상세·시작', () {
    test('상세는 목록의 제목·이미지·상태·보상과 상세 문구를 함께 돌려준다', () async {
      final repository = FakeMissionRepository(delay: Duration.zero);

      final detail = await repository.fetchMissionDetail(12);

      expect(detail.id, 12);
      expect(detail.title, '애견카페 방문하기');
      expect(detail.status, MissionStatus.available);
      expect(detail.rewardXp, 150);
      expect(detail.content, isNotEmpty);
      expect(detail.completionCondition, isNotEmpty);
    });

    test('모든 미션에 상세 문구가 있다', () {
      final ids = [
        for (final mission in FakeMissionRepository.activityMissions)
          mission.id,
        for (final (mission, _) in FakeMissionRepository.placeMissions)
          mission.id,
      ];
      expect(FakeMissionRepository.details.keys, containsAll(ids));
    });

    test('시작하면 목록·상세 모두 진행 중이 된다', () async {
      final repository = FakeMissionRepository(delay: Duration.zero);

      await repository.startMission(2);

      expect(
        (await repository.fetchMissionDetail(2)).status,
        MissionStatus.inProgress,
      );
      final inProgress = await repository.fetchMissions(
        type: MissionType.activity,
        status: MissionStatus.inProgress,
      );
      expect(inProgress.map((m) => m.id), containsAll([1, 2]));
    });

    test('수락 전이 아닌 미션은 시작할 수 없다', () async {
      final repository = FakeMissionRepository(delay: Duration.zero);

      await expectLater(repository.startMission(1), throwsStateError);
      await expectLater(repository.startMission(3), throwsStateError);
    });

    test('없는 미션은 상세·시작 모두 예외를 던진다', () async {
      final repository = FakeMissionRepository(delay: Duration.zero);

      await expectLater(repository.fetchMissionDetail(999), throwsStateError);
      await expectLater(repository.startMission(999), throwsStateError);
    });

    test('shouldFail이면 상세·시작 모두 예외를 던진다', () async {
      final repository = FakeMissionRepository(
        shouldFail: true,
        delay: Duration.zero,
      );

      await expectLater(repository.fetchMissionDetail(12), throwsException);
      await expectLater(repository.startMission(12), throwsException);
    });
  });
}
