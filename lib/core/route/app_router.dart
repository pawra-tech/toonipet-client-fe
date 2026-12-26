import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/components/bottom_nav/app_bottom_nav.dart';
import 'package:toonipet_client_fe/core/route/app_page_transitions.dart';
import 'package:toonipet_client_fe/core/route/app_routes.dart';
import 'package:toonipet_client_fe/core/route/app_shell.dart';
import 'package:toonipet_client_fe/core/route/placeholder_page.dart';
import 'package:toonipet_client_fe/features/home/presentation/page/home_page.dart';
import 'package:toonipet_client_fe/features/mission/presentation/detail/mission_detail_page.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/mission_page.dart';
import 'package:toonipet_client_fe/features/mission/presentation/submitted/mission_submitted_page.dart';
import 'package:toonipet_client_fe/features/mission/presentation/upload/mission_upload_page.dart';

export 'package:toonipet_client_fe/core/route/app_routes.dart';

/// 바텀내비 탭 목록. 순서는 아래 [appRouterProvider]의 브랜치 순서와 같아야 하며,
/// 0번(홈)은 Android 뒤로가기가 도착하는 탭이다.
const List<AppBottomNavDestination> navDestinations = [
  (icon: AppIcons.home, label: '홈'),
  (icon: AppIcons.flag, label: '미션'),
  (icon: AppIcons.basket, label: '상점'),
  (icon: AppIcons.user, label: '마이'),
];

/// 앱 라우터. 앱이 살아 있는 동안 하나만 만들어 쓰도록 provider로 둔다
/// (`build`에서 새로 만들면 화면이 다시 그려질 때마다 이동 기록이 초기화된다).
///
/// 로그인 여부에 따른 redirect를 붙일 때는 이 provider 본문에서 인증 상태를 `ref.watch`하지 않는다.
/// watch하면 인증 상태가 바뀔 때마다 GoRouter가 새로 만들어져 이동 기록이 초기화된다.
/// 대신 인증 상태 변화를 `refreshListenable`로 알리고, `redirect` 안에서 `ref.read`로 현재 값을 읽는다.
final appRouterProvider = Provider<GoRouter>((ref) {
  // 탭마다 별도 Navigator를 두어, 탭을 바꿨다 돌아와도 이전 화면·스크롤이 유지된다.
  final branches = [
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (context, state) => const HomePage(),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.mission,
          builder: (context, state) => const MissionPage(),
        ),
      ],
    ),
    // TODO(#20): 상점·마이 화면 구현 전까지 자리표시 화면으로 연결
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
  ];
  // 탭을 추가·삭제할 때 바텀내비 목록과 개수가 어긋나면 탭 전환 중 범위 오류가 나므로 바로 알린다.
  assert(
    branches.length == navDestinations.length,
    '브랜치 수(${branches.length})와 바텀내비 탭 수(${navDestinations.length})가 다릅니다.',
  );

  final router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(
          navigationShell: navigationShell,
          destinations: navDestinations,
        ),
        branches: branches,
      ),
      // Shell 바깥(최상위 Navigator)에 두어 바텀내비를 가린 채 탭 화면 위로 push한다.
      GoRoute(
        path: '${AppRoutes.mission}/:id',
        // 숫자가 아닌 ID(잘못된 딥링크 등)로 들어오면 오류 대신 미션 목록으로 보낸다.
        redirect: (context, state) =>
            _missionIdOf(state) == null ? AppRoutes.mission : null,
        pageBuilder: (context, state) => pushTransitionPage(
          key: state.pageKey,
          child: MissionDetailPage(missionId: _missionIdOf(state)!),
        ),
        routes: [
          GoRoute(
            path: 'upload',
            pageBuilder: (context, state) => pushTransitionPage(
              key: state.pageKey,
              child: MissionUploadPage(missionId: _missionIdOf(state)!),
            ),
            routes: [
              GoRoute(
                path: 'done',
                pageBuilder: (context, state) => pushTransitionPage(
                  key: state.pageKey,
                  child: const MissionSubmittedPage(),
                ),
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

int? _missionIdOf(GoRouterState state) =>
    int.tryParse(state.pathParameters['id'] ?? '');
