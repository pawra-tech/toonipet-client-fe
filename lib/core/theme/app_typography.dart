import 'package:flutter/painting.dart';

/// 색상은 포함하지 않는다. 필요하면 `.copyWith(color: AppColors.textTertiary)`로 지정한다.
/// Figma의 line height(px)는 Flutter `height`(= lineHeight / fontSize)로 변환했다.
abstract final class AppTypography {
  static const fontFamily = 'NotoSansKR';

  /// 앱 전체 글자 배율 상한. 글자 확대(접근성)는 지원하되, 시안 기반 레이아웃이
  /// 무너지지 않도록 기기 설정이 더 커도 이 배율까지만 키운다 (#31, 2026-12-19 결정).
  static const maxTextScaleFactor = 1.3;

  // Title
  static const title1Bold = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 31 / 24,
    letterSpacing: -0.25,
    leadingDistribution: _leading,
  );
  static const title2Bold = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 28 / 22,
    letterSpacing: -0.25,
    leadingDistribution: _leading,
  );

  // Heading
  static const heading1Bold = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 26 / 20,
    letterSpacing: -0.5,
    leadingDistribution: _leading,
  );
  static const heading1Medium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w500,
    height: 26 / 20,
    letterSpacing: -0.5,
    leadingDistribution: _leading,
  );
  static const heading2Bold = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 27 / 18,
    letterSpacing: -0.25,
    leadingDistribution: _leading,
  );
  static const heading2Medium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    height: 27 / 18,
    letterSpacing: -0.25,
    leadingDistribution: _leading,
  );

  // Body
  static const body1Bold = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 24 / 16,
    letterSpacing: 0,
    leadingDistribution: _leading,
  );
  static const body1Medium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 24 / 16,
    letterSpacing: 0,
    leadingDistribution: _leading,
  );
  static const body1Regular = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
    letterSpacing: 0,
    leadingDistribution: _leading,
  );
  static const body2Bold = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 22 / 15,
    letterSpacing: 0,
    leadingDistribution: _leading,
  );
  static const body2Medium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    height: 22 / 15,
    letterSpacing: 0,
    leadingDistribution: _leading,
  );
  static const body2Regular = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 22 / 15,
    letterSpacing: 0,
    leadingDistribution: _leading,
  );
  static const body3Bold = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w700,
    height: 21 / 14,
    letterSpacing: 0,
    leadingDistribution: _leading,
  );
  static const body3Regular = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 21 / 14,
    letterSpacing: 0,
    leadingDistribution: _leading,
  );
  static const body4Bold = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    height: 18 / 13,
    letterSpacing: 0,
    leadingDistribution: _leading,
  );
  static const body4Medium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 18 / 13,
    letterSpacing: 0,
    leadingDistribution: _leading,
  );
  static const body4Regular = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 18 / 13,
    letterSpacing: 0,
    leadingDistribution: _leading,
  );

  // Caption
  static const caption1Medium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
    letterSpacing: 0.25,
    leadingDistribution: _leading,
  );
  static const caption1Regular = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 16 / 12,
    letterSpacing: 0,
    leadingDistribution: _leading,
  );

  // Label
  static const labelL = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: 26 / 17,
    letterSpacing: -0.25,
    leadingDistribution: _leading,
  );
  static const labelM = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 23 / 15,
    letterSpacing: -0.25,
    leadingDistribution: _leading,
  );
  static const labelS = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    height: 20 / 13,
    letterSpacing: -0.25,
    leadingDistribution: _leading,
  );

  /// Figma: `Label/Login Button`
  static const labelLoginButton = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    height: 22 / 15,
    letterSpacing: -0.25,
    leadingDistribution: _leading,
  );

  /// Figma처럼 줄 높이의 여백을 글자 위아래에 균등 배분
  static const _leading = TextLeadingDistribution.even;
}
