import 'package:flutter/painting.dart';

import 'package:toonipet_client_fe/core/theme/app_palette.dart';

/// Figma에서 쓰는 그라데이션. 색 토큰과 같이 위젯에서는 이 상수만 사용한다.
abstract final class AppGradients {
  /// 진행률 바 채움 (PetStatusCard). Figma 중지점은 0% FF8400 → 100% FD786E이고,
  /// 축이 오른쪽에서 왼쪽으로 놓여 화면에서는 왼쪽 코랄 → 오른쪽 주황으로 보인다.
  // TODO(#7): FD786E는 팔레트에 없는 색. 디자이너 확인 후 토큰으로 정리
  static const progress = LinearGradient(
    begin: Alignment.centerRight,
    end: Alignment.centerLeft,
    colors: [AppPalette.brand600, Color(0xFFFD786E)],
  );
}
