import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/riverpod/app_retry.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_mission_repository.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_region_repository.dart';
import 'package:toonipet_client_fe/features/mission/data/mission_repository_provider.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_detail.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_status.dart';
import 'package:toonipet_client_fe/features/mission/presentation/detail/mission_detail_viewmodel.dart';
import 'package:toonipet_client_fe/features/mission/presentation/mission_provider.dart';

/// 시작·상세 요청을 세고, [failStart]면 시작이 실패하며, [failFirstDetail]이면 첫 상세 조회만,
/// [failDetailAfterFirst]면 두 번째 상세 조회부터 실패한다. [startDelay]만큼 시작 응답을 늦춘다.
class _CountingMissionRepository extends FakeMissionRepository {
  _CountingMissionRepository({
    this.failStart = false,
    this.failFirstDetail = false,
    this.failDetailAfterFirst = false,
    this.startDelay = Duration.zero,
  }) : super(delay: Duration.zero);

  final bool failStart;
  final bool failFirstDetail;
  final bool failDetailAfterFirst;
  final Duration startDelay;
  int startCalls = 0;
  int detailCalls = 0;

  @override
  Future<MissionDetail> fetchMissionDetail(int missionId) {
    detailCalls++;
    if (failFirstDetail && detailCalls == 1) {
      return Future.error(Exception('first detail fails'));
    }
    if (failDetailAfterFirst && detailCalls > 1) {
      return Future.error(Exception('refetch fails'));
    }
    return super.fetchMissionDetail(missionId);
  }

  @override
  Future<void> startMission(int missionId) async {
    startCalls++;
    await Future<void>.delayed(startDelay);
    if (failStart) throw Exception('start fails');
    return super.startMission(missionId);
  }
}

ProviderContainer _container(
  _CountingMissionRepository repository,
  int missionId,
) {
  final container = ProviderContainer(
    retry: appProviderRetry,
    overrides: [
      missionRepositoryProvider.overrideWithValue(repository),
      regionRepositoryProvider.overrideWithValue(
        const FakeRegionRepository(delay: Duration.zero),
      ),
    ],
  );
  addTearDown(container.dispose);
  // autoDispose 뷰모델·목록이 테스트 중에 버려지지 않도록 화면처럼 구독해 둔다.
  container
    ..listen(missionDetailViewModelProvider(missionId), (_, _) {})
    ..listen(missionsProvider(_listQuery), (_, _) {});
  return container;
}

Future<void> _settle() async {
  for (var i = 0; i < 3; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

/// 목록 화면 첫 진입(활동 탭·전체)이 조회하는 조건. 화면 폴더끼리 import하지 않도록 목록 뷰모델 대신 공용 provider를 본다.
const MissionQuery _listQuery = (
  type: MissionType.activity,
  status: null,
  regionCode: null,
);

void main() {
  test('상세를 불러오고, 수락 전 미션이면 시작할 수 있다', () async {
    final container = _container(_CountingMissionRepository(), 2);
    expect(
      container.read(missionDetailViewModelProvider(2)).detail,
      isA<AsyncLoading<MissionDetail>>(),
    );
    await _settle();

    final state = container.read(missionDetailViewModelProvider(2));
    expect(state.detail.value?.title, '기본 훈련하기');
    expect(state.canStart, isTrue);
    expect(state.isStarting, isFalse);
  });

  test('진행 중·완료 미션은 시작할 수 없다', () async {
    final container = _container(_CountingMissionRepository(), 1);
    await _settle();

    expect(container.read(missionDetailViewModelProvider(1)).canStart, isFalse);
  });

  test('시작하면 상세와 목록이 대기중(진행 중)으로 바뀐다', () async {
    final repository = _CountingMissionRepository();
    final container = _container(repository, 2);
    await _settle();

    final isStarted = await container
        .read(missionDetailViewModelProvider(2).notifier)
        .start();
    await _settle();

    expect(isStarted, isTrue);
    final state = container.read(missionDetailViewModelProvider(2));
    expect(state.detail.value?.status, MissionStatus.inProgress);
    expect(state.canStart, isFalse);
    expect(state.isStarting, isFalse);
    final missions = container.read(missionsProvider(_listQuery)).value;
    expect(
      missions?.firstWhere((Mission m) => m.id == 2).status,
      MissionStatus.inProgress,
    );
  });

  test('시작 중에는 시작 중 표시가 켜지고, 다시 눌러도 요청을 한 번만 보낸다', () async {
    final repository = _CountingMissionRepository();
    final container = _container(repository, 2);
    await _settle();
    final viewModel = container.read(
      missionDetailViewModelProvider(2).notifier,
    );

    final first = viewModel.start();
    expect(
      container.read(missionDetailViewModelProvider(2)).isStarting,
      isTrue,
    );
    final second = await viewModel.start();
    await first;

    expect(second, isFalse);
    expect(repository.startCalls, 1);
  });

  test('시작이 실패하면 false를 돌려주고 다시 누를 수 있게 된다', () async {
    final repository = _CountingMissionRepository(failStart: true);
    final container = _container(repository, 2);
    await _settle();

    final isStarted = await container
        .read(missionDetailViewModelProvider(2).notifier)
        .start();

    expect(isStarted, isFalse);
    final state = container.read(missionDetailViewModelProvider(2));
    expect(state.isStarting, isFalse);
    expect(state.canStart, isTrue);
  });

  test('상세 조회가 실패하면 다시 시도로 다시 받는다', () async {
    final repository = _CountingMissionRepository(failFirstDetail: true);
    final container = _container(repository, 2);
    await _settle();
    expect(
      container.read(missionDetailViewModelProvider(2)).detail.hasError,
      isTrue,
    );

    container.read(missionDetailViewModelProvider(2).notifier).retry();
    await _settle();

    expect(repository.detailCalls, 2);
    expect(
      container.read(missionDetailViewModelProvider(2)).detail.value?.id,
      2,
    );
  });

  // 회귀: autoDispose 뷰모델이 응답 전에 버려지면 목록 갱신을 건너뛰어 "수락 전"으로 남았다.
  test('시작 응답 전에 상세를 떠나도 끝나면 목록이 대기중으로 바뀐다', () async {
    final repository = _CountingMissionRepository(
      startDelay: const Duration(milliseconds: 50),
    );
    final container = ProviderContainer(
      retry: appProviderRetry,
      overrides: [
        missionRepositoryProvider.overrideWithValue(repository),
        regionRepositoryProvider.overrideWithValue(
          const FakeRegionRepository(delay: Duration.zero),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(missionsProvider(_listQuery), (_, _) {});
    final detail = container.listen(
      missionDetailViewModelProvider(2),
      (_, _) {},
    );
    await _settle();

    final started = container
        .read(missionDetailViewModelProvider(2).notifier)
        .start();
    // 상세 화면을 떠난다 (구독 해제 → autoDispose 대상)
    detail.close();
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(await started, isTrue);
    await _settle();
    final missions = container.read(missionsProvider(_listQuery)).value;
    expect(
      missions?.firstWhere((Mission m) => m.id == 2).status,
      MissionStatus.inProgress,
    );
  });

  test('시작 뒤 상세를 다시 받다 실패하면 이전 값이 남아도 다시 시작할 수 없다', () async {
    final container = _container(
      _CountingMissionRepository(failDetailAfterFirst: true),
      2,
    );
    await _settle();
    final viewModel = container.read(
      missionDetailViewModelProvider(2).notifier,
    );

    await viewModel.start();
    expect(container.read(missionDetailViewModelProvider(2)).canStart, isFalse);
    await _settle();

    final state = container.read(missionDetailViewModelProvider(2));
    expect(state.detail.hasError, isTrue);
    expect(state.detail.value?.status, MissionStatus.available);
    expect(state.canStart, isFalse);
  });

  // 회귀: 응답을 기다리는 중에 컨테이너가 버려지면(앱 종료 등) finally에서 상태를 바꾸다 예외가 났다.
  test('시작 응답 전에 컨테이너가 버려져도 예외 없이 false로 끝난다', () async {
    final response = Completer<void>();
    final repository = _BlockingStartRepository(response.future);
    final container = ProviderContainer(
      retry: appProviderRetry,
      overrides: [
        missionRepositoryProvider.overrideWithValue(repository),
        regionRepositoryProvider.overrideWithValue(
          const FakeRegionRepository(delay: Duration.zero),
        ),
      ],
    );
    container.listen(missionDetailViewModelProvider(2), (_, _) {});
    await _settle();

    final started = container
        .read(missionDetailViewModelProvider(2).notifier)
        .start();
    container.dispose();
    response.complete();

    expect(await started, isFalse);
  });
}

/// 시작 응답을 [response]가 끝날 때까지 붙잡아 두는 레포지토리
class _BlockingStartRepository extends FakeMissionRepository {
  _BlockingStartRepository(this.response) : super(delay: Duration.zero);

  final Future<void> response;

  @override
  Future<void> startMission(int missionId) => response;
}
