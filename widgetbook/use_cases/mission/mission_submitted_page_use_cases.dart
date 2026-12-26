import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toonipet_client_fe/core/riverpod/app_retry.dart';
import 'package:toonipet_client_fe/features/home/data/fake_growth_repository.dart';
import 'package:toonipet_client_fe/features/home/data/fake_point_repository.dart';
import 'package:toonipet_client_fe/features/home/presentation/home_provider.dart';
import 'package:toonipet_client_fe/features/mission/presentation/submitted/mission_submitted_page.dart';
import 'package:widgetbook/widgetbook.dart';

final missionSubmittedPageComponent = WidgetbookComponent(
  name: 'MissionSubmittedPage',
  useCases: [WidgetbookUseCase(name: 'Playground', builder: _playground)],
);

enum _SubmittedState { data, loading }

/// 상태 knob으로 아바타·보유 뼈다귀 표시 상태와 로딩 중 자리 비움 상태를 확인한다.
Widget _playground(BuildContext context) {
  final state = context.knobs.object.dropdown(
    label: '상태',
    options: _SubmittedState.values,
    labelBuilder: (value) => switch (value) {
      _SubmittedState.data => '데이터 (아바타 · 뼈다귀 표시)',
      _SubmittedState.loading => '로딩 (아바타 · 숫자 비움)',
    },
  );

  // 로딩 상태는 응답이 오지 않도록 지연을 충분히 길게 둔다.
  final delay = state == _SubmittedState.loading
      ? const Duration(days: 1)
      : Duration.zero;

  return ProviderScope(
    // 상태를 바꾸면 provider를 새로 만들어 처음부터 다시 불러오게 한다.
    key: ValueKey(state),
    retry: appProviderRetry,
    // Widgetbook 루트에 ProviderScope가 이미 있어, 화면이 직접 읽는 provider를 이 scope에서 덮어쓴다.
    overrides: [
      growthProvider.overrideWith(
        (ref) => FakeGrowthRepository(delay: delay).fetchGrowth(),
      ),
      pointProvider.overrideWith(
        (ref) => FakePointRepository(delay: delay).fetchPoint(),
      ),
    ],
    child: const MissionSubmittedPage(),
  );
}
