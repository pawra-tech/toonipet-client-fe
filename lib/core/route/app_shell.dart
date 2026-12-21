import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:toonipet_client_fe/core/components/bottom_nav/app_bottom_nav.dart';

/// 바텀내비가 있는 최상위 화면 틀. 탭 화면은 [navigationShell]이 탭별 Navigator로 그린다.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.navigationShell,
    required this.destinations,
  });

  final StatefulNavigationShell navigationShell;

  /// 탭 목록. 순서는 [navigationShell]의 브랜치 순서와 같아야 한다.
  final List<AppBottomNavDestination> destinations;

  static const _homeIndex = 0;

  @override
  Widget build(BuildContext context) {
    // Android 뒤로가기: 홈이 아닌 탭이면 앱을 끄지 않고 홈 탭으로 보낸다. 홈 탭에서만 종료된다.
    // 탭 안에 쌓인 상세 화면이 있으면 그 탭 Navigator가 먼저 한 단계씩 되돌린다.
    // (탭 방문 기록을 거꾸로 되짚지 않는다: 종료까지 누르는 횟수가 예측되지 않기 때문)
    return PopScope(
      canPop: navigationShell.currentIndex == _homeIndex,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) navigationShell.goBranch(_homeIndex);
      },
      child: AppShellScaffold(
        destinations: destinations,
        currentIndex: navigationShell.currentIndex,
        // TODO(#20): 탭 재선택 시 동작(맨 위로 스크롤 등) 디자이너 확인. 그 전까지는 해당 탭의 첫 화면으로 돌아간다
        onTap: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        body: navigationShell,
      ),
    );
  }
}

/// [AppShell]의 화면 구성. 라우터 없이도 그릴 수 있도록 분리해 Widgetbook에서도 같은 Shell로 미리본다.
class AppShellScaffold extends StatelessWidget {
  const AppShellScaffold({
    super.key,
    required this.destinations,
    required this.currentIndex,
    required this.onTap,
    required this.body,
  });

  final List<AppBottomNavDestination> destinations;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final Widget body;

  /// 탭 화면에서 바텀내비까지 덮는 패널·딤을 띄울 Navigator (Shell을 감싸는 Navigator).
  ///
  /// 탭 화면의 `Navigator.of`는 탭(브랜치) 안의 Navigator라 바텀내비를 덮지 못하고,
  /// 최상위 Navigator는 Widgetbook처럼 Shell이 더 큰 앱 안에 있을 때 그 앱 전체를 덮는다.
  /// Shell 밖(단독 위젯 테스트 등)에서는 최상위 Navigator를 쓴다.
  static NavigatorState overlayNavigatorOf(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_ShellOverlayNavigatorScope>();
    return scope?.navigator ?? Navigator.of(context, rootNavigator: true);
  }

  @override
  Widget build(BuildContext context) {
    return _ShellOverlayNavigatorScope(
      navigator: Navigator.of(context),
      child: Scaffold(
        // 플로팅 바텀내비 뒤로 탭 화면 배경이 이어지도록 body를 바 아래까지 늘린다.
        // 이때 탭 화면의 MediaQuery 하단 padding에 바텀내비 높이가 더해진다.
        extendBody: true,
        body: body,
        bottomNavigationBar: AppBottomNav(
          destinations: destinations,
          currentIndex: currentIndex,
          onTap: onTap,
        ),
      ),
    );
  }
}

class _ShellOverlayNavigatorScope extends InheritedWidget {
  const _ShellOverlayNavigatorScope({
    required this.navigator,
    required super.child,
  });

  final NavigatorState navigator;

  @override
  bool updateShouldNotify(_ShellOverlayNavigatorScope oldWidget) =>
      navigator != oldWidget.navigator;
}
