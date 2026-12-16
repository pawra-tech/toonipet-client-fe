import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toonipet_client_fe/core/riverpod/app_retry.dart';
import 'package:toonipet_client_fe/core/route/app_router.dart';
import 'package:toonipet_client_fe/core/route/app_shell.dart';
import 'package:toonipet_client_fe/core/route/placeholder_page.dart';
import 'package:toonipet_client_fe/features/home/data/fake_growth_repository.dart';
import 'package:toonipet_client_fe/features/home/data/fake_pet_profile_repository.dart';
import 'package:toonipet_client_fe/features/home/data/fake_point_repository.dart';
import 'package:toonipet_client_fe/features/home/presentation/home_provider.dart';
import 'package:toonipet_client_fe/features/home/presentation/home_viewmodel.dart';
import 'package:toonipet_client_fe/features/home/presentation/page/home_page.dart';
import 'package:widgetbook/widgetbook.dart';

final homePageComponent = WidgetbookComponent(
  name: 'HomePage',
  useCases: [
    WidgetbookUseCase(name: 'Playground', builder: _playground),
  ],
);

enum _HomeState { data, loading, error, pointError }

/// 뷰포트 애드온으로 기기를 바꿔 가며 아바타·카드 비율을 확인하고, 상태 knob으로 로딩·에러 화면을 본다.
Widget _playground(BuildContext context) {
  final state = context.knobs.object.dropdown(
    label: '상태',
    options: _HomeState.values,
    labelBuilder: (value) => switch (value) {
      _HomeState.data => '데이터',
      _HomeState.loading => '로딩',
      _HomeState.error => '에러 (이름 조회 실패)',
      _HomeState.pointError => '포인트만 실패',
    },
  );

  // 로딩 상태는 응답이 오지 않도록 지연을 충분히 길게 둔다.
  final delay = state == _HomeState.loading
      ? const Duration(days: 1)
      : Duration.zero;

  final petProfile = FakePetProfileRepository(
    shouldFail: state == _HomeState.error,
    delay: delay,
  );
  final point = FakePointRepository(
    shouldFail: state == _HomeState.pointError,
    delay: delay,
  );

  return ProviderScope(
    // 상태를 바꾸면 provider를 새로 만들어 처음부터 다시 불러오게 한다.
    key: ValueKey(state),
    // 앱과 같은 재시도 정책(자동 재시도 끔)
    retry: appProviderRetry,
    // Widgetbook 루트에 ProviderScope가 이미 있어, 레포지토리만 덮어쓰면 화면 provider는 루트에서
    // 기본 Fake로 만들어진다. 화면이 읽는 provider(데이터·뷰모델)를 이 scope에서 덮어써야 상태가 바뀐다.
    overrides: [
      growthProvider.overrideWith(
        (ref) => FakeGrowthRepository(delay: delay).fetchGrowth(),
      ),
      petNameProvider.overrideWith((ref) => petProfile.fetchPetName()),
      pointProvider.overrideWith((ref) => point.fetchPoint()),
      // 뷰모델도 이 scope에서 새로 만들어야 위의 덮어쓴 provider를 읽는다.
      homeViewModelProvider.overrideWith(HomeViewModel.new),
    ],
    child: const _ShellPreview(),
  );
}

/// 앱과 같은 Shell([AppShellScaffold])로 홈을 감싼다. 라우터 대신 탭 상태를 여기서 들고,
/// 앱처럼 탭을 오가도 홈 상태가 유지되도록 IndexedStack으로 그린다.
class _ShellPreview extends StatefulWidget {
  const _ShellPreview();

  @override
  State<_ShellPreview> createState() => _ShellPreviewState();
}

class _ShellPreviewState extends State<_ShellPreview> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return AppShellScaffold(
      destinations: navDestinations,
      currentIndex: _currentIndex,
      onTap: (index) => setState(() => _currentIndex = index),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const HomePage(),
          for (final destination in navDestinations.skip(1))
            PlaceholderPage(title: destination.label),
        ],
      ),
    );
  }
}
