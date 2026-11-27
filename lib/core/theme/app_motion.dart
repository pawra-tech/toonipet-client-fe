import 'package:flutter/animation.dart';

/// Figma `Motion` 보드의 전환 규칙. 화면 전환·애니메이션은 이 값만 사용한다.
abstract final class AppMotion {
  /// 모든 전환의 기본 이징 (Figma: Ease out)
  static const curve = Curves.easeOut;

  /// 화면 이동 (카드 → 상세 등), Move In / Out
  static const push = Duration(milliseconds: 300);

  /// 같은 화면 안에서 탭·칩으로 목록만 교체, Dissolve
  static const contentSwitch = Duration(milliseconds: 120);

  /// 바텀시트 (사진 선택 등), 아래에서 슬라이드 + 딤 페이드
  static const bottomSheet = Duration(milliseconds: 350);

  /// 상단 패널 (지역 선택), 헤더 아래에서 슬라이드 다운
  static const topPanel = Duration(milliseconds: 350);

  /// 펼침 시트 (미션 상세)
  static const expandSheet = Duration(milliseconds: 350);

  /// 확인·선택 다이얼로그, 가운데 페이드 + 딤 [AppColors.overlayScrim]
  static const modal = Duration(milliseconds: 200);

  /// 헤더 더보기(⋯) 메뉴, 8px 내려오며 페이드 + 딤 [AppColors.overlayHover]
  static const menu = Duration(milliseconds: 200);

  /// 버튼 Disabled ↔ Enabled 상태 전환
  static const buttonState = Duration(milliseconds: 200);

  /// 하단 탭바 선택 인디케이터 (Figma: Spring · Gentle)
  static const tabIndicatorSpring = SpringDescription(
    mass: 1,
    stiffness: 100,
    damping: 15,
  );
}
