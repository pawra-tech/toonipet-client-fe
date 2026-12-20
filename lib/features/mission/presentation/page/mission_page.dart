import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toonipet_client_fe/core/components/chip/app_chip.dart';
import 'package:toonipet_client_fe/core/components/empty_state/app_empty_state.dart';
import 'package:toonipet_client_fe/core/components/header/app_header.dart';
import 'package:toonipet_client_fe/core/image/image_provider_from_url.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_layout.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_status.dart';
import 'package:toonipet_client_fe/features/mission/presentation/mission_viewmodel.dart';
import 'package:toonipet_client_fe/features/mission/presentation/widgets/mission_card.dart';
import 'package:toonipet_client_fe/features/mission/presentation/widgets/mission_tab_bar.dart';
import 'package:toonipet_client_fe/features/mission/presentation/widgets/region_select_button.dart';

/// 미션 탭 목록 화면. Scaffold와 바텀내비는 Shell(`AppShellScaffold`)이 붙인다.
///
/// 헤더·탭은 흰 배경으로 고정하고, 상태 칩 아래 목록만 스크롤한다.
class MissionPage extends StatelessWidget {
  const MissionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.surfaceSubtle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: AppColors.surfacePrimary,
            child: SafeArea(
              bottom: false,
              child: Column(children: [_Header(), _Tabs()]),
            ),
          ),
          SizedBox(height: AppLayout.groupGap),
          _StatusChips(),
          Expanded(child: _MissionList()),
        ],
      ),
    );
  }
}

/// "미션" 제목과 지역 선택 버튼. 공통 `AppHeader`의 액션은 아이콘·텍스트만 받아 같은 치수로 직접 그린다.
class _Header extends ConsumerWidget {
  const _Header();

  // 제목은 높이가 고정된 헤더 안에 있어 큰 글씨 설정에서도 잘리지 않게 배율 상한을 둔다 (AppHeader와 같음).
  static const _maxTitleTextScale = 1.3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final region = ref.watch(
      missionViewModelProvider.select((state) => state.filter.region),
    );

    return SizedBox(
      height: AppHeader.height,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppLayout.screenHorizontal,
        ),
        child: Row(
          children: [
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: _maxTitleTextScale,
              child: Semantics(
                header: true,
                child: Text(
                  '미션',
                  // Figma 실측 20pt. 하위 화면 AppHeader 제목(heading2, 18)보다 큰 탭 화면 제목이다.
                  style: AppTypography.heading1Bold.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s4),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: _maxTitleTextScale,
                  child: RegionSelectButton(
                    // TODO(#27): 지역을 고르기 전 문구와 처음 기본 지역은 전체 회의 후 결정
                    label: region?.label ?? '지역 선택',
                    // TODO(#27): 지역 선택 시트 연결
                    onTap: () {},
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tabs extends ConsumerWidget {
  const _Tabs();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(
      missionViewModelProvider.select((state) => state.filter.tab),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppLayout.screenHorizontal,
      ),
      child: MissionTabBar(
        selected: tab,
        onSelect: ref.read(missionViewModelProvider.notifier).selectTab,
      ),
    );
  }
}

/// 전체 · 대기중 · 완료 칩. 칩은 명세의 조회 상태(전체 / IN_PROGRESS / COMPLETED)와 1:1이다.
class _StatusChips extends ConsumerWidget {
  const _StatusChips();

  static const _options = <(MissionStatus?, String)>[
    (null, '전체'),
    (MissionStatus.inProgress, '대기중'),
    (MissionStatus.completed, '완료'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(
      missionViewModelProvider.select((state) => state.filter.status),
    );
    final viewModel = ref.read(missionViewModelProvider.notifier);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppLayout.screenHorizontal,
      ),
      child: Wrap(
        spacing: AppSpacing.s4,
        runSpacing: AppSpacing.s4,
        children: [
          for (final (status, label) in _options)
            AppChip(
              label: label,
              size: AppChipSize.m,
              isSelected: status == selected,
              onTap: () => viewModel.selectStatus(status),
            ),
        ],
      ),
    );
  }
}

class _MissionList extends ConsumerWidget {
  const _MissionList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final missions = ref.watch(
      missionViewModelProvider.select((state) => state.missions),
    );
    final viewModel = ref.read(missionViewModelProvider.notifier);

    // 새로고침 중이거나 새로고침이 실패해도 이전 목록이 있으면 그대로 보여 준다.
    if (missions case AsyncValue(value: final missions?)) {
      return RefreshIndicator(
        color: AppColors.iconBrand,
        onRefresh: viewModel.refresh,
        child: missions.isEmpty
            ? const _EmptyList()
            : _MissionCards(missions: missions),
      );
    }
    // 다시 시도 중에는 이전 에러를 함께 가진 로딩이 오므로, 로딩을 에러보다 먼저 본다.
    if (missions.isLoading) {
      // TODO(#27): 미션 목록 로딩 화면 디자인 없음. 그 전까지 기본 인디케이터로 임시 처리
      return const Center(
        child: CircularProgressIndicator(color: AppColors.iconBrand),
      );
    }
    // TODO(#27): 미션 목록 에러 화면 디자인 없음. 공통 빈 상태 컴포넌트로 임시 처리
    return Align(
      alignment: Alignment.topCenter,
      child: AppEmptyState(
        title: '미션을 불러오지 못했어요',
        description: '잠시 후 다시 시도해 주세요.',
        actionLabel: '다시 시도',
        onAction: viewModel.retry,
      ),
    );
  }
}

class _MissionCards extends ConsumerWidget {
  const _MissionCards({required this.missions});

  final List<Mission> missions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Shell이 바텀내비를 붙이면 extendBody 때문에 이 값에 바텀내비 높이까지 포함된다.
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return ListView.separated(
      // 목록이 짧아도 당겨서 새로고침이 되도록 항상 스크롤할 수 있게 한다.
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        AppLayout.screenHorizontal,
        AppLayout.groupGap,
        AppLayout.screenHorizontal,
        AppLayout.groupGap + bottomInset,
      ),
      itemCount: missions.length,
      separatorBuilder: (context, index) =>
          const SizedBox(height: AppSpacing.s6),
      itemBuilder: (context, index) {
        final mission = missions[index];
        return MissionCard(
          title: mission.title,
          summary: mission.summary,
          rewardPoint: mission.rewardXp,
          thumbnail: imageProviderFromUrl(mission.imageUrl),
          status: cardStatusOf(mission.status),
          // TODO(#28): 미션 상세 바텀시트 연결
          onTap: () {},
        );
      },
    );
  }
}

/// 도메인 상태 → 카드 표시. 명세의 IN_PROGRESS(수락 후 진행·검토 중)를 화면에서는 "대기중"으로 부른다.
MissionCardStatus cardStatusOf(MissionStatus status) => switch (status) {
  MissionStatus.available => MissionCardStatus.available,
  MissionStatus.inProgress => MissionCardStatus.waiting,
  MissionStatus.completed => MissionCardStatus.completed,
};

/// 빈 목록 안내 4종. 당겨서 새로고침이 되도록 스크롤 안에 둔다.
class _EmptyList extends ConsumerWidget {
  const _EmptyList();

  /// Figma 실측: 상태 칩 아래 60 뒤에 빈 상태 컴포넌트(자체 위 패딩 52)가 온다.
  static const _topGap = AppSpacing.s21;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reason = ref.watch(
      missionViewModelProvider.select((state) => state.emptyReason),
    );
    final viewModel = ref.read(missionViewModelProvider.notifier);

    final emptyState = switch (reason) {
      MissionEmptyReason.noPlaceMission => AppEmptyState(
        title: '이 지역에는 아직 장소 미션이 없어요',
        description: '해당 지역에 제휴 업장이 생기면\n장소 미션을 알려드릴게요.',
        actionLabel: '다른 지역 보기',
        // TODO(#27): 지역 선택 시트 연결
        onAction: () {},
      ),
      MissionEmptyReason.noActivityMission => const AppEmptyState(
        title: '아직 활동 미션이 없어요',
        description: '새로운 활동 미션이 생기면 알려드릴게요.',
      ),
      MissionEmptyReason.noInProgressMission => AppEmptyState(
        title: '대기중인 미션이 없어요',
        description: '전체 탭에서 새 미션을 찾아볼까요?',
        actionLabel: '전체 미션 보기',
        onAction: () => viewModel.selectStatus(null),
      ),
      MissionEmptyReason.noCompletedMission => AppEmptyState(
        title: '아직 완료한 미션이 없어요',
        description: '미션을 완료하면 뼈다귀와 경험치를 받을 수 있어요.',
        actionLabel: '미션 하러 가기',
        onAction: () => viewModel.selectStatus(null),
      ),
    };

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppLayout.screenHorizontal,
        _topGap,
        AppLayout.screenHorizontal,
        0,
      ),
      children: [emptyState],
    );
  }
}
