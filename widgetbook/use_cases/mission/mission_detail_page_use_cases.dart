import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toonipet_client_fe/core/riverpod/app_retry.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_mission_repository.dart';
import 'package:toonipet_client_fe/features/mission/data/mission_repository_provider.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_status.dart';
import 'package:toonipet_client_fe/features/mission/presentation/detail/mission_detail_viewmodel.dart';
import 'package:toonipet_client_fe/features/mission/presentation/mission_provider.dart';
import 'package:toonipet_client_fe/features/mission/presentation/detail/mission_detail_page.dart';
import 'package:widgetbook/widgetbook.dart';

final missionDetailPageComponent = WidgetbookComponent(
  name: 'MissionDetailPage',
  useCases: [WidgetbookUseCase(name: 'Playground', builder: _playground)],
);

enum _DetailState { available, inProgress, completed, loading, error }

/// 상태 knob으로 미션 상태·로딩·에러를 보고, 손잡이를 끌거나 눌러 시트 펼침을 확인한다.
/// 미션 시작하기를 누르면 실제로 시작되며, 이동(사진 업로드)은 앱 라우터에서만 동작한다.
Widget _playground(BuildContext context) {
  final state = context.knobs.object.dropdown(
    label: '상태',
    options: _DetailState.values,
    labelBuilder: (value) => switch (value) {
      _DetailState.available => '수락 전 (시작 버튼)',
      _DetailState.inProgress => '대기중',
      _DetailState.completed => '완료',
      _DetailState.loading => '로딩',
      _DetailState.error => '에러',
    },
  );

  // Fake 시안 데이터에서 상태별 미션: 기본 훈련하기(수락 전), 산책하러 나가기(진행 중), 온라인 매장 구매하기(완료)
  final missionId = switch (state) {
    _DetailState.inProgress => 1,
    _DetailState.completed => 3,
    _ => 2,
  };
  final repository = FakeMissionRepository(
    shouldFail: state == _DetailState.error,
    // 로딩 상태는 응답이 오지 않도록 지연을 충분히 길게 둔다.
    delay: state == _DetailState.loading
        ? const Duration(days: 1)
        : Duration.zero,
  );
  assert(
    FakeMissionRepository.activityMissions
            .firstWhere((mission) => mission.id == 2)
            .status ==
        MissionStatus.available,
    'Fake 데이터가 바뀌면 상태별 미션 ID를 다시 맞춘다.',
  );

  return ProviderScope(
    // 상태를 바꾸면 provider를 새로 만들어 처음부터 다시 불러오게 한다.
    key: ValueKey(state),
    retry: appProviderRetry,
    // Widgetbook 루트에 ProviderScope가 이미 있어, 화면이 읽는 provider를 이 scope에서 덮어써야 상태가 바뀐다.
    overrides: [
      // 시작하기도 같은 Fake로 보내 시작 뒤 상세가 "대기중"으로 바뀌는 모습까지 보이게 한다.
      missionRepositoryProvider.overrideWithValue(repository),
      missionDetailProvider.overrideWith(
        (ref, id) => repository.fetchMissionDetail(id),
      ),
      missionDetailViewModelProvider(
        missionId,
      ).overrideWith(() => MissionDetailViewModel(missionId)),
    ],
    child: MissionDetailPage(missionId: missionId),
  );
}
