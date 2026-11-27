/// Figma `Spacing` 토큰. 요소와 요소 사이 간격(gap)에 사용한다.
abstract final class AppSpacing {
  static const s1 = 2.0;
  static const s2 = 4.0;
  static const s3 = 6.0;
  static const s4 = 8.0;
  static const s5 = 10.0;
  static const s6 = 12.0;
  static const s7 = 14.0;
  static const s8 = 16.0;
  static const s9 = 18.0;
  static const s10 = 20.0;
  static const s11 = 22.0;
  static const s12 = 24.0;
  static const s13 = 28.0;
  static const s14 = 32.0;
  static const s15 = 36.0;
  static const s16 = 40.0;
  static const s17 = 44.0;
  static const s18 = 48.0;
  static const s19 = 52.0;
  static const s20 = 56.0;
  static const s21 = 60.0;
  static const s22 = 64.0;
  static const s23 = 72.0;
  static const s24 = 80.0;
  static const s25 = 96.0;
}

/// Figma `Padding` 토큰. 컨테이너 안쪽 여백에 사용한다.
abstract final class AppPadding {
  static const p1 = 2.0;
  static const p2 = 4.0;
  static const p3 = 6.0;
  static const p4 = 8.0;
  static const p5 = 10.0;
  static const p6 = 12.0;
  static const p7 = 14.0;
  static const p8 = 16.0;
  static const p9 = 18.0;
  static const p10 = 20.0;
  static const p11 = 22.0;
  static const p12 = 24.0;
  static const p13 = 26.0;
  static const p14 = 28.0;
  static const p15 = 30.0;
  static const p16 = 32.0;
  static const p17 = 36.0;
  static const p18 = 40.0;
  static const p19 = 44.0;

  /// Figma: `padding-p19 3` (이름 중복 — 디자이너 확인 필요)
  static const p20 = 48.0;

  /// Figma: `padding-p19 2` (이름 중복 — 디자이너 확인 필요)
  static const p21 = 52.0;
}

/// Figma `Radius` 토큰.
abstract final class AppRadius {
  static const r1 = 2.0;
  static const r2 = 4.0;
  static const r3 = 6.0;
  static const r4 = 8.0;
  static const r5 = 10.0;
  static const r6 = 12.0;
  static const r7 = 14.0;
  static const r8 = 16.0;
  static const r9 = 20.0;
  static const r10 = 24.0;
  static const full = 999.0;
}

/// Figma `Border Width` 토큰.
abstract final class AppBorderWidth {
  /// Figma: `border-width-default` (`default`는 Dart 예약어)
  static const base = 1.0;
  static const strong = 2.0;
  static const focus = 3.0;
  static const heavy = 4.0;
}
