import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toonipet_client_fe/core/riverpod/app_retry.dart';
import 'package:toonipet_client_fe/core/route/app_router.dart';
import 'package:toonipet_client_fe/core/route/app_shell.dart';
import 'package:toonipet_client_fe/core/route/placeholder_page.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_mission_repository.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_region_repository.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_repository.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_status.dart';
import 'package:toonipet_client_fe/features/mission/presentation/mission_provider.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/mission_viewmodel.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/mission_page.dart';
import 'package:widgetbook/widgetbook.dart';

final missionPageComponent = WidgetbookComponent(
  name: 'MissionPage',
  useCases: [WidgetbookUseCase(name: 'Playground', builder: _playground)],
);

enum _MissionPageState { data, empty, loading, error }

/// 상태 knob으로 데이터·빈 목록·로딩·에러를 보고, 화면 안에서 탭·칩을 눌러 조건별 목록과 빈 상태 4종을 확인한다.
Widget _playground(BuildContext context) {
  final state = context.knobs.object.dropdown(
    label: '상태',
    options: _MissionPageState.values,
    labelBuilder: (value) => switch (value) {
      _MissionPageState.data => '데이터',
      _MissionPageState.empty => '빈 목록 (탭·칩을 바꿔 4종 확인)',
      _MissionPageState.loading => '로딩',
      _MissionPageState.error => '에러',
    },
  );

  final MissionRepository missions = switch (state) {
    _MissionPageState.data => FakeMissionRepository(delay: Duration.zero),
    _MissionPageState.empty => _EmptyMissionRepository(),
    // 로딩 상태는 응답이 오지 않도록 지연을 충분히 길게 둔다.
    _MissionPageState.loading => FakeMissionRepository(
      delay: const Duration(days: 1),
    ),
    _MissionPageState.error => FakeMissionRepository(
      shouldFail: true,
      delay: Duration.zero,
    ),
  };
  const regions = FakeRegionRepository(delay: Duration.zero);

  return ProviderScope(
    // 상태를 바꾸면 provider를 새로 만들어 처음부터 다시 불러오게 한다.
    key: ValueKey(state),
    // 앱과 같은 재시도 정책(자동 재시도 끔)
    retry: appProviderRetry,
    // Widgetbook 루트에 ProviderScope가 이미 있어, 레포지토리만 덮어쓰면 화면 provider는 루트에서
    // 기본 Fake로 만들어진다. 화면이 읽는 provider(데이터·뷰모델)를 이 scope에서 덮어써야 상태가 바뀐다.
    overrides: [
      missionsProvider.overrideWith(
        (ref, query) => missions.fetchMissions(
          type: query.type,
          status: query.status,
          regionCode: query.regionCode,
        ),
      ),
      regionsProvider.overrideWith((ref) => regions.fetchRegions()),
      missionViewModelProvider.overrideWith(MissionViewModel.new),
    ],
    // 앱에서는 Shell을 라우터의 Navigator가 감싼다. Widgetbook에서도 Navigator로 감싸야 지역 패널·딤이
    // Widgetbook 화면 전체가 아니라 기기 프레임 안에만 뜬다.
    child: Navigator(
      onGenerateRoute: (_) => PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => const _ShellPreview(),
      ),
    ),
  );
}

/// 항상 빈 목록을 돌려주는 레포지토리 (빈 상태 확인용)
class _EmptyMissionRepository extends FakeMissionRepository {
  _EmptyMissionRepository() : super(delay: Duration.zero);

  @override
  Future<List<Mission>> fetchMissions({
    required MissionType type,
    MissionStatus? status,
    String? regionCode,
  }) async => const [];
}

/// 앱과 같은 Shell([AppShellScaffold])로 미션 화면을 감싼다. 탭 상태는 여기서 들고 IndexedStack으로 그린다.
class _ShellPreview extends StatefulWidget {
  const _ShellPreview();

  @override
  State<_ShellPreview> createState() => _ShellPreviewState();
}

class _ShellPreviewState extends State<_ShellPreview> {
  static const _missionIndex = 1;

  int _currentIndex = _missionIndex;

  @override
  Widget build(BuildContext context) {
    return AppShellScaffold(
      destinations: navDestinations,
      currentIndex: _currentIndex,
      onTap: (index) => setState(() => _currentIndex = index),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          for (final (index, destination) in navDestinations.indexed)
            index == _missionIndex
                ? const MissionPage()
                : PlaceholderPage(title: destination.label),
        ],
      ),
    );
  }
}
