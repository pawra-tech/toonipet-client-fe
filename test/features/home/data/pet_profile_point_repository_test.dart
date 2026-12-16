import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/features/home/data/fake_pet_profile_repository.dart';
import 'package:toonipet_client_fe/features/home/data/fake_point_repository.dart';

void main() {
  group('FakePetProfileRepository', () {
    test('지연 뒤 시안의 이름을 돌려준다', () async {
      expect(
        await const FakePetProfileRepository(
          delay: Duration.zero,
        ).fetchPetName(),
        '냥냥이',
      );
    });

    test('shouldFail이면 예외를 던진다', () {
      expect(
        const FakePetProfileRepository(
          shouldFail: true,
          delay: Duration.zero,
        ).fetchPetName(),
        throwsException,
      );
    });
  });

  group('FakePointRepository', () {
    test('지연 뒤 시안의 포인트를 돌려준다', () async {
      expect(
        await const FakePointRepository(delay: Duration.zero).fetchPoint(),
        300,
      );
    });

    test('shouldFail이면 예외를 던진다', () {
      expect(
        const FakePointRepository(
          shouldFail: true,
          delay: Duration.zero,
        ).fetchPoint(),
        throwsException,
      );
    });

    test('기본 지연은 0.8초다', () {
      expect(
        const FakePointRepository().delay,
        const Duration(milliseconds: 800),
      );
      expect(
        const FakePetProfileRepository().delay,
        const Duration(milliseconds: 800),
      );
    });
  });
}
