import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/riverpod/app_retry.dart';
import 'package:toonipet_client_fe/features/home/data/fake_growth_repository.dart';
import 'package:toonipet_client_fe/features/home/data/fake_pet_profile_repository.dart';
import 'package:toonipet_client_fe/features/home/data/fake_point_repository.dart';
import 'package:toonipet_client_fe/features/home/data/home_repository_provider.dart';
import 'package:toonipet_client_fe/features/home/domain/growth.dart';
import 'package:toonipet_client_fe/features/home/domain/growth_repository.dart';
import 'package:toonipet_client_fe/features/home/domain/pet_profile_repository.dart';
import 'package:toonipet_client_fe/features/home/presentation/home_viewmodel.dart';

/// 첫 호출만 실패하는 성장 레포지토리. 다시 시도를 검증한다.
class _FlakyGrowthRepository implements GrowthRepository {
  int calls = 0;

  @override
  Future<Growth> fetchGrowth() async {
    calls++;
    if (calls == 1) throw Exception('first call fails');
    return const FakeGrowthRepository(delay: Duration.zero).fetchGrowth();
  }
}

/// 호출 횟수를 세는 성장 레포지토리 (항상 성공)
class _CountingGrowthRepository implements GrowthRepository {
  int calls = 0;

  @override
  Future<Growth> fetchGrowth() {
    calls++;
    return const FakeGrowthRepository(delay: Duration.zero).fetchGrowth();
  }
}

/// 첫 호출만 실패하고 호출 횟수를 세는 이름 레포지토리
class _FlakyPetProfileRepository implements PetProfileRepository {
  int calls = 0;

  @override
  Future<String> fetchPetName() async {
    calls++;
    if (calls == 1) throw Exception('first call fails');
    return '냥냥이';
  }
}

ProviderContainer _container({
  GrowthRepository? growth,
  PetProfileRepository? petProfile,
  bool nameFails = false,
  bool pointFails = false,
}) {
  final container = ProviderContainer(
    retry: appProviderRetry,
    overrides: [
      growthRepositoryProvider.overrideWithValue(
        growth ?? const FakeGrowthRepository(delay: Duration.zero),
      ),
      petProfileRepositoryProvider.overrideWithValue(
        petProfile ??
            FakePetProfileRepository(
              shouldFail: nameFails,
              delay: Duration.zero,
            ),
      ),
      pointRepositoryProvider.overrideWithValue(
        FakePointRepository(shouldFail: pointFails, delay: Duration.zero),
      ),
    ],
  );
  addTearDown(container.dispose);
  // Notifier가 데이터 provider를 계속 구독하도록 리스너를 붙인다.
  container.listen(homeViewModelProvider, (_, _) {});
  return container;
}

/// 데이터 provider들의 비동기 응답이 반영될 때까지 기다린다.
Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  test('처음에는 상태 카드와 포인트 모두 로딩이다', () {
    final state = _container().read(homeViewModelProvider);

    expect(state.status, isA<AsyncLoading<HomeStatus>>());
    expect(state.point, isA<AsyncLoading<int>>());
  });

  test('성장과 이름을 합쳐 상태 카드 값을 만든다', () async {
    final container = _container();
    await _settle();

    final state = container.read(homeViewModelProvider);
    expect(
      state.status.value,
      const HomeStatus(
        name: '냥냥이',
        level: 7,
        progress: 0.56,
        avatarImageUrl: 'asset:///assets/images/home_avatar_sample.png',
      ),
    );
    expect(state.point.value, 300);
  });

  test('이름 조회가 실패하면 상태 카드는 에러, 포인트는 정상이다', () async {
    final container = _container(nameFails: true);
    await _settle();

    final state = container.read(homeViewModelProvider);
    expect(state.status, isA<AsyncError<HomeStatus>>());
    expect(state.point.value, 300);
  });

  test('포인트만 실패하면 상태 카드는 정상이다', () async {
    final container = _container(pointFails: true);
    await _settle();

    final state = container.read(homeViewModelProvider);
    expect(state.status.value?.name, '냥냥이');
    expect(state.point, isA<AsyncError<int>>());
  });

  test('다시 시도하면 로딩을 거쳐 데이터가 된다 (이전 에러를 보여 주지 않는다)', () async {
    final growth = _FlakyGrowthRepository();
    final container = _container(growth: growth);
    await _settle();
    expect(
      container.read(homeViewModelProvider).status,
      isA<AsyncError<HomeStatus>>(),
    );

    container.read(homeViewModelProvider.notifier).retry();
    expect(
      container.read(homeViewModelProvider).status,
      isA<AsyncLoading<HomeStatus>>(),
    );

    await _settle();
    expect(growth.calls, 2);
    expect(container.read(homeViewModelProvider).status.value?.level, 7);
  });

  test('앱 재시도 정책에서는 자동 재시도 없이 바로 에러가 된다', () async {
    final growth = _FlakyGrowthRepository();
    final container = _container(growth: growth);
    await _settle();
    // 기본 정책이었다면 200ms 뒤 자동 재시도로 두 번째 호출(성공)이 일어난다.
    await Future<void>.delayed(const Duration(milliseconds: 300));

    expect(growth.calls, 1);
    expect(
      container.read(homeViewModelProvider).status,
      isA<AsyncError<HomeStatus>>(),
    );
  });

  test('다시 시도는 실패한 조회만 다시 부른다', () async {
    final growth = _CountingGrowthRepository();
    final petProfile = _FlakyPetProfileRepository();
    final container = _container(growth: growth, petProfile: petProfile);
    await _settle();
    expect(growth.calls, 1);
    expect(petProfile.calls, 1);

    container.read(homeViewModelProvider.notifier).retry();
    await _settle();

    // 실패한 이름 조회는 다시 부르고, 성공한 성장 조회는 다시 부르지 않는다.
    expect(petProfile.calls, 2);
    expect(growth.calls, 1);
    expect(container.read(homeViewModelProvider).status.value?.name, '냥냥이');
  });

  test('다시 불러오는 중에 다시 시도를 또 눌러도 요청을 한 번만 보낸다', () async {
    final petProfile = _FlakyPetProfileRepository();
    final container = _container(petProfile: petProfile);
    await _settle();
    expect(petProfile.calls, 1);

    final viewModel = container.read(homeViewModelProvider.notifier);
    viewModel.retry();
    // 응답 전(재로딩 중)에 한 번 더 누른다. 이 상태도 이전 에러를 가져 hasError가 true다.
    viewModel.retry();
    await _settle();

    expect(petProfile.calls, 2);
    expect(container.read(homeViewModelProvider).status.value?.name, '냥냥이');
  });
}
