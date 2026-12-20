import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/components/bottom_nav/app_bottom_nav_item.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_layout.dart';
import 'package:toonipet_client_fe/core/theme/app_motion.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';

/// 바텀내비 탭 하나의 아이콘과 라벨. 아이콘은 선택 시 Fill로 바뀌므로 `hasFill`이어야 한다.
typedef AppBottomNavDestination = ({AppIcons icon, String label});

/// 선택 상태는 [currentIndex]로 바깥(Shell)에서 받고, 탭하면 [onTap]으로 알리기만 한다.
/// 바 뒤로 콘텐츠가 비쳐 보이도록 `Scaffold(extendBody: true, bottomNavigationBar: ...)`로 쓴다.
class AppBottomNav extends StatefulWidget {
  const AppBottomNav({
    super.key,
    required this.destinations,
    required this.currentIndex,
    required this.onTap,
  });

  final List<AppBottomNavDestination> destinations;
  final int currentIndex;
  final ValueChanged<int> onTap;

  static const height = 62.0;
  static const _padding = AppPadding.p2;

  /// 화면 아래 시스템 여백이 없을 때(Android 3버튼 내비 등) 바와 화면 끝 사이 최소 간격.
  /// iPhone 홈 인디케이터(34)처럼 시스템 여백이 더 크면 그 값을 쓴다.
  // TODO(#20): Figma는 iPhone 기준(홈 인디케이터 위)만 있음. 시스템 여백 없는 기기의 간격 디자이너 확인
  static const minBottomGap = AppSpacing.s6;

  /// 탭 한 칸과 선택 인디케이터의 높이 (54).
  static const itemHeight = height - _padding * 2;

  @override
  State<AppBottomNav> createState() => _AppBottomNavState();
}

class _AppBottomNavState extends State<AppBottomNav>
    with SingleTickerProviderStateMixin {
  /// 인디케이터 위치를 칸 번호 단위(0, 1, 2…)로 담는다. 스프링이 목표를 살짝 넘었다
  /// 돌아오므로 범위 제한이 없는 unbounded 컨트롤러를 쓴다.
  late final _indicator = AnimationController.unbounded(
    vsync: this,
    value: widget.currentIndex.toDouble(),
  );

  @override
  void didUpdateWidget(AppBottomNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _moveIndicator(widget.currentIndex);
    }
  }

  void _moveIndicator(int index) {
    final target = index.toDouble();
    // 시스템 '동작 줄이기'가 켜져 있으면 슬라이드 없이 바로 옮긴다.
    if (MediaQuery.disableAnimationsOf(context)) {
      _indicator.value = target;
      return;
    }
    // 이동 중에 다시 탭해도 현재 속도를 이어받아 자연스럽게 방향을 바꾼다.
    unawaited(
      _indicator.animateWith(
        SpringSimulation(
          AppMotion.tabIndicatorSpring,
          _indicator.value,
          target,
          _indicator.velocity,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _indicator.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final destinations = widget.destinations;
    assert(destinations.length >= 2, '탭은 2개 이상이어야 합니다.');
    assert(
      widget.currentIndex >= 0 && widget.currentIndex < destinations.length,
      'currentIndex ${widget.currentIndex}가 탭 범위를 벗어났습니다.',
    );

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: AppBottomNav.minBottomGap),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppLayout.screenHorizontal,
        ),
        child: Container(
          height: AppBottomNav.height,
          padding: const EdgeInsets.all(AppBottomNav._padding),
          // 스프링이 양 끝 칸을 살짝 넘어가도 바의 둥근 테두리를 따라 자른다.
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.surfacePrimary,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = constraints.maxWidth / destinations.length;

              // Stack 기본값(hardEdge)은 스프링 overshoot를 안쪽 사각 경계에서 잘라 pill 끝이
              // 평평해진다. 자르지 않고 바깥 Container의 둥근 클립에 맡긴다.
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  // 위치는 고정하고 Transform으로만 옮겨, 스프링이 도는 동안 매 프레임
                  // 레이아웃을 다시 하지 않고 그리기 단계에서만 처리한다.
                  Positioned(
                    left: 0,
                    top: 0,
                    width: itemWidth,
                    height: AppBottomNav.itemHeight,
                    child: AnimatedBuilder(
                      animation: _indicator,
                      builder: (context, child) => Transform.translate(
                        offset: Offset(_indicator.value * itemWidth, 0),
                        child: child,
                      ),
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSubtle,
                          borderRadius: BorderRadius.all(
                            Radius.circular(AppRadius.full),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (final (index, destination) in destinations.indexed)
                        Expanded(
                          child: AppBottomNavItem(
                            icon: destination.icon,
                            label: destination.label,
                            isSelected: index == widget.currentIndex,
                            onTap: () => widget.onTap(index),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
