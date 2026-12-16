import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toonipet_client_fe/core/components/app_icon.dart';
import 'package:toonipet_client_fe/core/route/app_shell.dart';
import 'package:toonipet_client_fe/core/route/placeholder_page.dart';
import 'package:toonipet_client_fe/features/home/presentation/page/home_page.dart';

/// 앱 라우트 경로. 화면 이동은 문자열을 직접 쓰지 않고 이 상수로 한다.
abstract final class AppRoutes {
  static const home = '/home';
  static const mission = '/mission';
  static const shop = '/shop';
  static const my = '/my';
}

const navDestinations = [
  (icon: AppIcons.home, label: '홈'),
  (icon: AppIcons.flag, label: '미션'),
  (icon: AppIcons.basket, label: '상점'),
  (icon: AppIcons.user, label: '마이'),
];

/// 앱 라우터. 앱이 살아 있는 동안 하나만 만들어 쓰도록 provider로 둔다
/// (`build`에서 새로 만들면 화면이 다시 그려질 때마다 이동 기록이 초기화된다).
/// 이후 로그인 여부에 따른 redirect도 여기서 `ref`로 인증 상태를 읽어 처리한다.
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      // 탭마다 별도 Navigator를 두어, 탭을 바꿨다 돌아와도 이전 화면·스크롤이 유지된다.
      // 브랜치 순서는 바텀내비 탭 순서(navDestinations)와 같아야 한다.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          // TODO(#20): 미션·상점·마이 화면 구현 전까지 자리표시 화면으로 연결
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.mission,
                builder: (context, state) => const PlaceholderPage(title: '미션'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.shop,
                builder: (context, state) => const PlaceholderPage(title: '상점'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.my,
                builder: (context, state) => const PlaceholderPage(title: '마이'),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
