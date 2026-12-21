import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_region_repository.dart';

void main() {
  test('시·도 목록을 하위 시·군·구와 함께 돌려준다', () async {
    const repository = FakeRegionRepository(delay: Duration.zero);

    final regions = await repository.fetchRegions();

    expect(regions.map((r) => r.name), contains('인천'));
    final incheon = regions.firstWhere((r) => r.name == '인천');
    expect(incheon.districts.map((d) => d.name), contains('연수구'));
    // 시·군·구 코드는 시·도 코드로 시작해야 시·도 전체 필터가 동작한다.
    for (final region in regions) {
      expect(region.districts, isNotEmpty, reason: region.name);
      for (final district in region.districts) {
        expect(district.code, startsWith(region.code), reason: district.name);
        expect(district.districts, isEmpty, reason: district.name);
      }
    }
  });

  test('shouldFail이면 예외를 던진다', () async {
    const repository = FakeRegionRepository(
      shouldFail: true,
      delay: Duration.zero,
    );

    await expectLater(repository.fetchRegions(), throwsException);
  });
}
