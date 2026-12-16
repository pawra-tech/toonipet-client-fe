import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/features/home/data/fake_growth_repository.dart';
import 'package:toonipet_client_fe/features/home/data/growth_response.dart';
import 'package:toonipet_client_fe/features/home/domain/growth.dart';

void main() {
  group('GrowthResponse', () {
    test('API-006 명세 응답 예시를 파싱해 도메인 모델로 바꾼다', () {
      final response = GrowthResponse.fromJson({
        'level': 3,
        'currentXp': 40,
        'nextLevelXp': 100,
        'avatarImageUrl': 'https://.../avatar.png',
      });

      expect(
        response.toDomain(),
        const Growth(
          level: 3,
          currentXp: 40,
          nextLevelXp: 100,
          avatarImageUrl: 'https://.../avatar.png',
        ),
      );
    });

    test('필수 필드가 빠지면 예외를 던진다', () {
      expect(
        () => GrowthResponse.fromJson({'level': 3}),
        throwsA(isA<TypeError>()),
      );
    });
  });

  group('FakeGrowthRepository', () {
    test('지연 뒤 시안 값과 샘플 아바타 주소를 돌려준다', () async {
      const repository = FakeGrowthRepository(delay: Duration.zero);

      final growth = await repository.fetchGrowth();

      expect(growth.level, 7);
      expect(growth.progress, 0.56);
      expect(
        growth.avatarImageUrl,
        'asset:///assets/images/home_avatar_sample.png',
      );
    });

    test('기본 지연은 0.8초다', () {
      expect(
        const FakeGrowthRepository().delay,
        const Duration(milliseconds: 800),
      );
    });

    test('shouldFail이면 예외를 던진다', () {
      const repository = FakeGrowthRepository(
        shouldFail: true,
        delay: Duration.zero,
      );

      expect(repository.fetchGrowth(), throwsException);
    });
  });
}
