import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:widgetbook/widgetbook.dart';

/// Widgetbook 기본 목록에 없는 최신 기기 (2026-12 기준).
/// 논리 크기 = 공개된 물리 해상도 ÷ 픽셀 비율. 픽셀 비율과 안전 영역은 제조사가
/// 공개하지 않아 추정값이므로, 실기기와 다르면 이 파일에서 고친다.
abstract final class ToonipetViewports {
  /// 1206×2622 @3x
  static const iPhone17 = ViewportData(
    name: 'iPhone 17',
    width: 402,
    height: 874,
    pixelRatio: 3,
    platform: TargetPlatform.iOS,
    safeAreas: EdgeInsets.only(top: 62, bottom: 34),
  );

  /// 접었을 때 바깥 화면 5.4" 1398×2034 @3x
  static const iPhoneDuoFolded = ViewportData(
    name: 'iPhone Duo (접힘)',
    width: 466,
    height: 678,
    pixelRatio: 3,
    platform: TargetPlatform.iOS,
    safeAreas: EdgeInsets.only(top: 59, bottom: 34),
  );

  /// 펼쳤을 때 안쪽 화면 7.6" 1878×2670 @3x
  static const iPhoneDuoUnfolded = ViewportData(
    name: 'iPhone Duo (펼침)',
    width: 626,
    height: 890,
    pixelRatio: 3,
    platform: TargetPlatform.iOS,
    safeAreas: EdgeInsets.only(top: 59, bottom: 34),
  );

  /// 1080×2340 @3x
  static const galaxyS26 = ViewportData(
    name: 'Galaxy S26',
    width: 360,
    height: 780,
    pixelRatio: 3,
    platform: TargetPlatform.android,
    safeAreas: EdgeInsets.only(top: 32, bottom: 32),
  );

  /// 접었을 때 커버 화면 5.5" 1248×1972 @3x
  static const galaxyZFold8Folded = ViewportData(
    name: 'Galaxy Z Fold8 (접힘)',
    width: 416,
    height: 657,
    pixelRatio: 3,
    platform: TargetPlatform.android,
    safeAreas: EdgeInsets.only(top: 32, bottom: 32),
  );

  /// 펼쳤을 때 메인 화면 7.6" 1848×2448 @3x
  static const galaxyZFold8Unfolded = ViewportData(
    name: 'Galaxy Z Fold8 (펼침)',
    width: 616,
    height: 816,
    pixelRatio: 3,
    platform: TargetPlatform.android,
    safeAreas: EdgeInsets.only(top: 32, bottom: 32),
  );
}
