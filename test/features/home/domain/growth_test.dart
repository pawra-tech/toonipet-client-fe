import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/features/home/domain/growth.dart';

Growth _growth({int currentXp = 40, int nextLevelXp = 100}) => Growth(
  level: 3,
  currentXp: currentXp,
  nextLevelXp: nextLevelXp,
  avatarImageUrl: 'https://example.com/avatar.png',
);

void main() {
  group('Growth.progress', () {
    test('currentXp / nextLevelXp로 계산한다', () {
      expect(_growth().progress, 0.4);
      expect(_growth(currentXp: 56).progress, 0.56);
    });

    test('경험치가 0이면 0, 다 차면 1이다', () {
      expect(_growth(currentXp: 0).progress, 0);
      expect(_growth(currentXp: 100).progress, 1);
    });

    test('필요 경험치를 넘거나 음수여도 0~1 범위를 벗어나지 않는다', () {
      expect(_growth(currentXp: 150).progress, 1);
      expect(_growth(currentXp: -10).progress, 0);
    });

    test('nextLevelXp가 0 이하(최고 레벨 추정)면 0으로 나누지 않고 1이다', () {
      expect(_growth(currentXp: 0, nextLevelXp: 0).progress, 1);
      expect(_growth(nextLevelXp: -1).progress, 1);
    });
  });

  test('필드가 같으면 같은 값으로 본다', () {
    expect(_growth(), _growth());
    expect(_growth(), isNot(_growth(currentXp: 41)));
  });
}
