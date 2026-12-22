import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/theme/app_layout.dart';

void main() {
  group('bottomCtaPaddingOf', () {
    test('하단 안전 영역이 있으면 그만큼 띄운다 (Figma 홈 인디케이터 34)', () {
      final padding = AppLayout.bottomCtaPaddingOf(34);

      expect(padding.bottom, 34);
      expect(padding.top, AppLayout.bottomCtaPadding.top);
      expect(padding.left, AppLayout.screenHorizontal);
      expect(padding.right, AppLayout.screenHorizontal);
    });

    test('하단 안전 영역이 없거나 작으면 최소 여백 16을 남긴다', () {
      expect(AppLayout.bottomCtaPaddingOf(0).bottom, 16);
      expect(AppLayout.bottomCtaPaddingOf(10).bottom, 16);
    });
  });
}
