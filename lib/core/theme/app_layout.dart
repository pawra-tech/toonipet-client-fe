import 'package:flutter/painting.dart';

import 'package:toonipet_client_fe/core/theme/app_spacing.dart';

/// Figma `Foundations › Layout Rules`의 화면 단위 여백 규칙.
///
/// 화면마다 직접 골라 적용한다. 홈 배경·꾸미기 상단 영역·가로 스크롤 목록처럼
/// 좌우 끝까지 닿아야 하는 화면이 있어 모든 화면에 자동으로 강제하지 않는다.
abstract final class AppLayout {
  /// 화면 좌우 여백 (p8, 16)
  static const screenHorizontal = AppPadding.p8;

  /// 헤더 아래 첫 콘텐츠까지 (p8, 16)
  static const contentTop = AppPadding.p8;

  /// 섹션과 섹션 사이 (s12, 24)
  static const sectionGap = AppSpacing.s12;

  /// 관련 요소 묶음 사이, 예: 필터 → 리스트 (s8, 16)
  static const groupGap = AppSpacing.s8;

  /// 일반 화면 본문 여백: 좌우 16, 위 16. 아래는 스크롤 끝 처리가 화면마다 달라 0.
  static const screenPadding = EdgeInsets.fromLTRB(
    screenHorizontal,
    contentTop,
    screenHorizontal,
    0,
  );

  /// 하단 CTA 영역 여백: 위 12, 좌우 16 (p6 / p8). 하단 안전 영역은 별도로 더한다.
  static const bottomCtaPadding = EdgeInsets.fromLTRB(
    screenHorizontal,
    AppPadding.p6,
    screenHorizontal,
    0,
  );
}
