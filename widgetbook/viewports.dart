import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:widgetbook/widgetbook.dart';

/// Widgetbook 기본 목록에 없는 최신 기기 (2026-12 기준).
/// 논리 크기 = 공개된 물리 해상도 ÷ 픽셀 비율. 픽셀 비율과 안전 영역은 제조사가
/// 공개하지 않아 추정값이므로, 실기기와 다르면 이 파일에서 고친다.
abstract final class ToonipetViewports {
  /// 6.3" 1206×2622 @3x (460 ppi)
  static const iPhone17 = ViewportData(
    name: 'iPhone 17',
    width: 402,
    height: 874,
    pixelRatio: 3,
    platform: TargetPlatform.iOS,
    safeAreas: EdgeInsets.only(top: 62, bottom: 34),
  );

  /// 접힘(외부) 5.4" 1398×2034 @3x (우측 비대칭 Safe Area)
  static const iPhoneDuoFolded = ViewportData(
    name: 'iPhone Duo (접힘)',
    width: 466,
    height: 678,
    pixelRatio: 3,
    platform: TargetPlatform.iOS,
    safeAreas: EdgeInsets.only(bottom: 34, right: 84),
  );

  /// 펼침(내부) 7.6" 2670×1878 @3x 다운스케일 (기본 가로, 세로 회전 시 669×951)
  static const iPhoneDuoUnfolded = ViewportData(
    name: 'iPhone Duo (펼침)',
    width: 951,
    height: 669,
    pixelRatio: 3,
    platform: TargetPlatform.iOS,
    safeAreas: EdgeInsets.only(bottom: 34, right: 84),
  );

  /// 6.3" 1080×2340 @3x (bottom: 제스처 15 / 3버튼 48)
  static const galaxyS26 = ViewportData(
    name: 'Galaxy S26',
    width: 360,
    height: 780,
    pixelRatio: 3,
    platform: TargetPlatform.android,
    safeAreas: EdgeInsets.only(top: 36, bottom: 48),
  );

  /// 접힘(커버) 5.5" 1248×1972 @2.625x (420 dpi)
  static const galaxyZFold8Folded = ViewportData(
    name: 'Galaxy Z Fold8 (접힘)',
    width: 475,
    height: 751,
    pixelRatio: 2.625,
    platform: TargetPlatform.android,
    safeAreas: EdgeInsets.only(top: 42, bottom: 48),
  );

  /// 펼침(메인) 7.6" 2448×1848 @2.625x (420 dpi, 기본 4:3 가로 / 세로 시 704×933)
  static const galaxyZFold8Unfolded = ViewportData(
    name: 'Galaxy Z Fold8 (펼침)',
    width: 933,
    height: 704,
    pixelRatio: 2.625,
    platform: TargetPlatform.android,
    safeAreas: EdgeInsets.only(top: 38, bottom: 48),
  );
}
