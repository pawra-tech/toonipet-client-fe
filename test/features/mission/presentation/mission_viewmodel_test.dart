import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/riverpod/app_retry.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_mission_repository.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_region_repository.dart';
import 'package:toonipet_client_fe/features/mission/data/mission_repository_provider.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_repository.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_status.dart';
import 'package:toonipet_client_fe/features/mission/domain/region.dart';
import 'package:toonipet_client_fe/features/mission/presentation/mission_viewmodel.dart';

/// 호출을 기록하고, [failFirst]면 첫 호출만 실패하는 미션 레포지토리
class _RecordingMissionRepository implements MissionRepository {
  _RecordingMissionRepository({this.failFirst = false});

  final bool failFirst;
  final calls =
      <({MissionType type, MissionStatus? status, String? regionCode})>[];

  @override
  Future<List<Mission>> fetchMissions({
    required MissionType type,
    MissionStatus? status,
    String? regionCode,
  }) async {
    calls.add((type: type, status: status, regionCode: regionCode));
    if (failFirst && calls.length == 1) throw Exception('first call fails');
    return const FakeMissionRepository(delay: Duration.zero).fetchMissions(
      type: type,
      status: status,
      regionCode: regionCode,
    );
  }
}

const _incheon = Region(
  code: '28',
  name: '인천',
  districts: [Region(code: '28185', name: '연수구')],
);
const _yeonsu = Region(code: '28185', name: '연수구');

ProviderContainer _container({
  MissionRepository? missions,
  bool regionsFail = false,
}) {
  final container = ProviderContainer(
    retry: appProviderRetry,
    overrides: [
      missionRepositoryProvider.overrideWithValue(
        missions ?? const FakeMissionRepository(delay: Duration.zero),
      ),
      regionRepositoryProvider.overrideWithValue(
        FakeRegionRepository(shouldFail: regionsFail, delay: Duration.zero),
      ),
    ],
  );
  addTearDown(container.dispose);
  // Notifier가 데이터 provider를 계속 구독하도록 리스너를 붙인다.
  container.listen(missionViewModelProvider, (_, _) {});
  return container;
}

/// 데이터 provider들의 비동기 응답이 반영될 때까지 기다린다.
/// 조건을 바꾸면 뷰모델 재빌드 → 새 조건 조회 → Fake 응답 순으로 이벤트 루프를 몇 번 거쳐야 값이 들어온다.
Future<void> _settle() async {
  for (var i = 0; i < 3; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

List<int>? _missionIds(ProviderContainer container) => container
    .read(missionViewModelProvider)
    .missions
    .value
    ?.map((mission) => mission.id)
    .toList();

void main() {
  test('처음에는 활동 탭 · 전체 · 지역 미선택이고 목록은 로딩이다', () {
    final state = _container().read(missionViewModelProvider);

    expect(state.filter, const MissionFilter());
    expect(state.filter.tab, MissionType.activity);
    expect(state.missions, isA<AsyncLoading<List<Mission>>>());
  });

  test('활동 미션 전체와 지역 목록을 불러온다', () async {
    final container = _container();
    await _settle();

    expect(_missionIds(container), [1, 2, 3, 4]);
    expect(
      container.read(missionViewModelProvider).regions.value,
      FakeRegionRepository.regions,
    );
  });

  test('탭과 상태 칩을 바꾸면 그 조건으로 다시 조회한다', () async {
    final container = _container();
    final viewModel = container.read(missionViewModelProvider.notifier);

    viewModel.selectTab(MissionType.place);
    await _settle();
    expect(_missionIds(container), [11, 12, 13, 14, 15, 16, 17, 18]);

    viewModel.selectStatus(MissionStatus.completed);
    await _settle();
    expect(_missionIds(container), [14, 15]);

    viewModel.selectStatus(null);
    await _settle();
    expect(_missionIds(container), [11, 12, 13, 14, 15, 16, 17, 18]);
  });

  test('장소 탭에서는 고른 지역으로 거른다 (시·군·구 / 시·도 전체)', () async {
    final container = _container();
    final viewModel = container.read(missionViewModelProvider.notifier)
      ..selectTab(MissionType.place)
      ..selectRegion(
        const RegionSelection(province: _incheon, district: _yeonsu),
      );
    await _settle();
    expect(_missionIds(container), [11, 12, 14, 16]);

    viewModel.selectRegion(const RegionSelection(province: _incheon));
    await _settle();
    expect(_missionIds(container), [11, 12, 13, 14, 16, 17]);
  });

  test('활동 탭에서는 지역을 바꿔도 조회 조건에 넣지 않아 다시 부르지 않는다', () async {
    final repository = _RecordingMissionRepository();
    final container = _container(missions: repository);
    await _settle();

    container
        .read(missionViewModelProvider.notifier)
        .selectRegion(const RegionSelection(province: _incheon));
    await _settle();

    expect(repository.calls, [
      (type: MissionType.activity, status: null, regionCode: null),
    ]);
    expect(
      container.read(missionViewModelProvider).filter.region?.code,
      '28',
    );
  });

  test('한 번 본 조건으로 돌아오면 캐시를 써서 다시 부르지 않는다', () async {
    final repository = _RecordingMissionRepository();
    final container = _container(missions: repository);
    final viewModel = container.read(missionViewModelProvider.notifier);
    await _settle();

    viewModel.selectTab(MissionType.place);
    await _settle();
    viewModel.selectTab(MissionType.activity);
    await _settle();

    expect(repository.calls, hasLength(2));
    expect(_missionIds(container), [1, 2, 3, 4]);
  });

  test('조회가 실패하면 에러이고, 다시 시도하면 로딩을 거쳐 데이터가 된다', () async {
    final repository = _RecordingMissionRepository(failFirst: true);
    final container = _container(missions: repository);
    await _settle();
    expect(
      container.read(missionViewModelProvider).missions,
      isA<AsyncError<List<Mission>>>(),
    );

    container.read(missionViewModelProvider.notifier).retry();
    expect(
      container.read(missionViewModelProvider).missions.isLoading,
      isTrue,
    );

    await _settle();
    expect(repository.calls, hasLength(2));
    expect(_missionIds(container), [1, 2, 3, 4]);
  });

  test('다시 시도는 실패한 조회만 다시 부른다', () async {
    final repository = _RecordingMissionRepository();
    final container = _container(missions: repository, regionsFail: true);
    await _settle();
    expect(
      container.read(missionViewModelProvider).regions,
      isA<AsyncError<List<Region>>>(),
    );

    container.read(missionViewModelProvider.notifier).retry();
    await _settle();

    // 성공한 미션 목록은 다시 부르지 않는다. 지역은 계속 실패하는 Fake라 에러로 남는다.
    expect(repository.calls, hasLength(1));
    expect(_missionIds(container), [1, 2, 3, 4]);
  });

  test('새로고침하면 지금 조건을 다시 받고 다른 조건의 캐시도 버린다', () async {
    final repository = _RecordingMissionRepository();
    final container = _container(missions: repository);
    final viewModel = container.read(missionViewModelProvider.notifier);
    await _settle();
    viewModel.selectTab(MissionType.place);
    await _settle();
    expect(repository.calls, hasLength(2));

    await viewModel.refresh();
    expect(repository.calls, hasLength(3));
    expect(repository.calls.last.type, MissionType.place);

    // 활동 탭 캐시도 버렸으므로 돌아가면 새로 받는다.
    viewModel.selectTab(MissionType.activity);
    await _settle();
    expect(repository.calls, hasLength(4));
  });

  test('새로고침이 실패해도 예외를 밖으로 던지지 않고, 이전 목록을 가진 에러 상태가 된다', () async {
    final container = _container();
    await _settle();
    container.updateOverrides([
      missionRepositoryProvider.overrideWithValue(
        const FakeMissionRepository(shouldFail: true, delay: Duration.zero),
      ),
      regionRepositoryProvider.overrideWithValue(
        const FakeRegionRepository(delay: Duration.zero),
      ),
    ]);

    await container.read(missionViewModelProvider.notifier).refresh();

    expect(
      container.read(missionViewModelProvider).missions,
      isA<AsyncError<List<Mission>>>(),
    );
    // 화면은 이 이전 목록을 그대로 그린다 (mission_page의 값 우선 분기).
    expect(_missionIds(container), [1, 2, 3, 4]);
  });

  group('emptyReason', () {
    MissionEmptyReason reasonOf(MissionType tab, MissionStatus? status) =>
        MissionUiState(
          filter: MissionFilter(tab: tab, status: status),
          missions: const AsyncData([]),
          regions: const AsyncData([]),
        ).emptyReason;

    test('전체 칩이면 탭에 따라 장소·활동 안내', () {
      expect(
        reasonOf(MissionType.place, null),
        MissionEmptyReason.noPlaceMission,
      );
      expect(
        reasonOf(MissionType.activity, null),
        MissionEmptyReason.noActivityMission,
      );
    });

    test('상태 칩이면 탭과 상관없이 상태 안내', () {
      for (final tab in MissionType.values) {
        expect(
          reasonOf(tab, MissionStatus.inProgress),
          MissionEmptyReason.noInProgressMission,
        );
        expect(
          reasonOf(tab, MissionStatus.completed),
          MissionEmptyReason.noCompletedMission,
        );
      }
    });
  });

  group('MissionFilter.query', () {
    const region = RegionSelection(province: _incheon, district: _yeonsu);

    test('장소 탭은 고른 지역 코드로 조회한다', () {
      expect(
        const MissionFilter(
          tab: MissionType.place,
          status: MissionStatus.completed,
          region: region,
        ).query,
        (
          type: MissionType.place,
          status: MissionStatus.completed,
          regionCode: '28185',
        ),
      );
    });

    test('활동 탭은 지역이 있어도 지역 없이 조회해 지역을 바꿔도 조건이 같다', () {
      const withRegion = MissionFilter(region: region);
      const withoutRegion = MissionFilter();

      expect(withRegion.query.regionCode, isNull);
      expect(withRegion.query, withoutRegion.query);
    });
  });

  group('RegionSelection', () {
    test('시·군·구를 고르면 그 코드와 "시·도 시·군·구" 문구', () {
      const selection = RegionSelection(province: _incheon, district: _yeonsu);

      expect(selection.code, '28185');
      expect(selection.label, '인천 연수구');
    });

    test('시·도 전체면 시·도 코드와 "시·도 전체" 문구', () {
      const selection = RegionSelection(province: _incheon);

      expect(selection.code, '28');
      expect(selection.label, '인천 전체');
    });
  });
}
