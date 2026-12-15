import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/riverpod/app_retry.dart';
import 'package:toonipet_client_fe/features/home/data/fake_growth_repository.dart';
import 'package:toonipet_client_fe/features/home/data/fake_pet_profile_repository.dart';
import 'package:toonipet_client_fe/features/home/data/fake_point_repository.dart';
import 'package:toonipet_client_fe/features/home/data/home_repository_provider.dart';
import 'package:toonipet_client_fe/features/home/presentation/home_provider.dart';

/// 지연 없는 Fake로 갈아 끼운 컨테이너. 재시도 정책은 앱과 같은 appProviderRetry를 쓴다.
ProviderContainer _container({
  bool growthFails = false,
  bool nameFails = false,
  bool pointFails = false,
}) {
  final container = ProviderContainer(
    retry: appProviderRetry,
    overrides: [
      growthRepositoryProvider.overrideWithValue(
        FakeGrowthRepository(shouldFail: growthFails, delay: Duration.zero),
      ),
      petProfileRepositoryProvider.overrideWithValue(
        FakePetProfileRepository(shouldFail: nameFails, delay: Duration.zero),
      ),
      pointRepositoryProvider.overrideWithValue(
        FakePointRepository(shouldFail: pointFails, delay: Duration.zero),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('기본 연결은 세 레포지토리 모두 Fake다 (API 연동 전)', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(
      container.read(growthRepositoryProvider),
      isA<FakeGrowthRepository>(),
    );
    expect(
      container.read(petProfileRepositoryProvider),
      isA<FakePetProfileRepository>(),
    );
    expect(container.read(pointRepositoryProvider), isA<FakePointRepository>());
  });

  test('처음에는 로딩 상태다', () {
    final container = _container();

    expect(container.read(growthProvider).isLoading, isTrue);
    expect(container.read(petNameProvider).isLoading, isTrue);
    expect(container.read(pointProvider).isLoading, isTrue);
  });

  test('성공하면 각 provider가 레포지토리 값을 돌려준다', () async {
    final container = _container();

    final growth = await container.read(growthProvider.future);
    expect(growth.level, 7);
    expect(growth.progress, 0.56);
    expect(await container.read(petNameProvider.future), '냥냥이');
    expect(await container.read(pointProvider.future), 300);
  });

  test('포인트만 실패해도 성장·이름은 정상으로 받는다', () async {
    final container = _container(pointFails: true);

    await expectLater(container.read(pointProvider.future), throwsException);
    expect(container.read(pointProvider).hasError, isTrue);
    expect((await container.read(growthProvider.future)).level, 7);
    expect(await container.read(petNameProvider.future), '냥냥이');
  });

  test('성장 조회가 실패하면 에러 상태가 된다', () async {
    final container = _container(growthFails: true);

    await expectLater(container.read(growthProvider.future), throwsException);
    expect(container.read(growthProvider).hasError, isTrue);
  });
}
