import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toonipet_client_fe/core/components/chip/app_chip.dart';
import 'package:toonipet_client_fe/core/components/empty_state/app_empty_state.dart';
import 'package:toonipet_client_fe/core/components/header/app_header.dart';
import 'package:toonipet_client_fe/core/image/image_provider_from_url.dart';
import 'package:toonipet_client_fe/core/route/app_routes.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_layout.dart';
import 'package:toonipet_client_fe/core/theme/app_motion.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_status.dart';
import 'package:toonipet_client_fe/features/mission/presentation/mission_provider.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/mission_viewmodel.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/region_select_panel_route.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/widgets/mission_card.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/widgets/mission_tab_bar.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/widgets/region_select_button.dart';

/// 미션 탭 목록 화면. Scaffold와 바텀내비는 Shell(`AppShellScaffold`)이 붙인다.
///
/// 헤더·탭은 흰 배경으로 고정하고, 상태 칩 아래 목록만 스크롤한다.
class MissionPage extends ConsumerStatefulWidget {
  const MissionPage({super.key});

  @override
  ConsumerState<MissionPage> createState() => _MissionPageState();
}

class _MissionPageState extends ConsumerState<MissionPage> {
  /// 지역 패널이 떠 있는 동안 헤더의 지역 버튼을 열림 모양으로 보여 준다.
  bool _isRegionPanelOpen = false;

  /// 헤더 지역 버튼과 장소 미션 빈 상태의 "다른 지역 보기"가 함께 쓴다.
  /// 적용한 지역은 패널이 닫히기 시작할 때 바로 반영하고, 열림 표시는 닫힘 애니메이션이 끝난 뒤 푼다.
  Future<void> _openRegionPanel() async {
    if (_isRegionPanelOpen) return;
    setState(() => _isRegionPanelOpen = true);
    await showRegionSelectPanel(
      context,
      onApply: (region) {
        if (mounted) {
          ref.read(missionViewModelProvider.notifier).selectRegion(region);
        }
      },
    );
    if (mounted) setState(() => _isRegionPanelOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surfaceSubtle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 탭 화면에는 Scaffold가 없어(Shell이 하나만 둠) appBar 자리 대신 맨 위에 헤더를 놓는다.
          // 헤더(AppBar)가 상태바 여백을 직접 채우므로 SafeArea로 감싸지 않는다.
          _Header(
            isRegionPanelOpen: _isRegionPanelOpen,
            onRegionTap: _openRegionPanel,
          ),
          const ColoredBox(color: AppColors.surfacePrimary, child: _Tabs()),
          const SizedBox(height: AppLayout.groupGap),
          const _StatusChips(),
          Expanded(child: _MissionList(onOpenRegionPanel: _openRegionPanel)),
        ],
      ),
    );
  }
}

/// "미션" 제목과 지역 선택 버튼
class _Header extends ConsumerWidget {
  const _Header({required this.isRegionPanelOpen, required this.onRegionTap});

  final bool isRegionPanelOpen;
  final VoidCallback onRegionTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final region = ref.watch(
      missionViewModelProvider.select((state) => state.filter.region),
    );

    // TODO(#27): 시안 제목은 20pt로 공통 헤더(18)와 다름. 디자이너 실수로 보고 공통 헤더를 따름, 확인 필요
    return AppHeader(
      title: '미션',
      actions: [
        AppHeaderAction.custom(
          child: RegionSelectButton(
            // TODO(#27): 지역을 고르기 전 문구와 처음 기본 지역은 전체 회의 후 결정
            label: region?.label ?? '지역 선택',
            isOpen: isRegionPanelOpen,
            onTap: onRegionTap,
          ),
        ),
      ],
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

class _MissionList extends ConsumerStatefulWidget {
  const _MissionList({required this.onOpenRegionPanel});

  final VoidCallback onOpenRegionPanel;

  @override
  ConsumerState<_MissionList> createState() => _MissionListState();
}

class _MissionListState extends ConsumerState<_MissionList> {
  // 전환 키는 화면(조회 조건·상태)이 바뀔 때마다 새 번호를 쓴다. 조건 자체를 키로 쓰면 칩을 A→B→A로
  // 빠르게 바꿀 때 사라지는 중인 A와 새 A의 키가 같아 겹친 두 목록이 키 중복 오류를 낸다.
  (MissionQuery, _ListKind)? _shown;
  int _transition = 0;

  @override
  Widget build(BuildContext context) {
    final missions = ref.watch(
      missionViewModelProvider.select((state) => state.missions),
    );
    final query = ref.watch(
      missionViewModelProvider.select((state) => state.filter.query),
    );
    final (kind, content) = _content(context, missions);
    if (_shown != (query, kind)) {
      _shown = (query, kind);
      _transition++;
    }

    // Figma Motion `콘텐츠 전환`: 탭·칩으로 목록만 바뀔 때 120ms Dissolve(크로스페이드, 위치 이동 없음).
    // 조회 조건이나 로딩·데이터·에러 상태가 바뀔 때만 전환하고, 같은 조건의 새로고침은 그대로 둔다.
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.contentSwitch,
      switchInCurve: AppMotion.curve,
      switchOutCurve: AppMotion.curve,
      // 기본값(가운데 정렬)이면 짧은 목록이 화면 가운데로 몰리므로 영역을 가득 채운 채 겹친다.
      // 사라지는 이전 목록은 터치·스크린 리더에서 빼 새 목록만 반응하게 한다.
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.expand,
        children: [
          for (final child in previous) _inert(child, isInert: true),
          if (current != null) _inert(current, isInert: false),
        ],
      ),
      child: KeyedSubtree(key: ValueKey(_transition), child: content),
    );
  }

  // 같은 key로 감싸야 현재 목록이 이전 목록이 될 때 위젯이 새로 만들어지지 않는다(스크롤 위치 유지).
  static Widget _inert(Widget child, {required bool isInert}) => IgnorePointer(
    key: child.key,
    ignoring: isInert,
    child: ExcludeSemantics(excluding: isInert, child: child),
  );

  (_ListKind, Widget) _content(
    BuildContext context,
    AsyncValue<List<Mission>> missions,
  ) {
    final viewModel = ref.read(missionViewModelProvider.notifier);

    // 새로고침 중이거나 새로고침이 실패해도 이전 목록이 있으면 그대로 보여 준다.
    if (missions case AsyncValue(
      hasValue: true,
      requireValue: final missions,
    )) {
      return (
        _ListKind.data,
        RefreshIndicator(
          color: AppColors.iconBrand,
          onRefresh: viewModel.refresh,
          child: missions.isEmpty
              ? _EmptyList(onOpenRegionPanel: widget.onOpenRegionPanel)
              : _MissionCards(missions: missions),
        ),
      );
    }
    // 다시 시도 중에는 이전 에러를 함께 가진 로딩이 오므로, 로딩을 에러보다 먼저 본다.
    if (missions.isLoading) {
      // TODO(#27): 미션 목록 로딩 화면 디자인 없음. 그 전까지 기본 인디케이터로 임시 처리
      return (
        _ListKind.loading,
        const Center(
          child: CircularProgressIndicator(color: AppColors.iconBrand),
        ),
      );
    }
    // TODO(#27): 미션 목록 에러 화면 디자인 없음. 공통 빈 상태 컴포넌트로 임시 처리
    // 작은 화면·큰 글씨에서 다시 시도 버튼이 바텀내비에 가리지 않도록 스크롤 안에 두고 그 높이만큼 띄운다.
    return (
      _ListKind.error,
      ListView(
        padding: EdgeInsets.only(
          bottom: AppLayout.groupGap + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          AppEmptyState(
            title: '미션을 불러오지 못했어요',
            description: '잠시 후 다시 시도해 주세요.',
            actionLabel: '다시 시도',
            onAction: viewModel.retry,
          ),
        ],
      ),
    );
  }
}

enum _ListKind { data, loading, error }

class _MissionCards extends StatelessWidget {
  const _MissionCards({required this.missions});

  final List<Mission> missions;

  @override
  Widget build(BuildContext context) {
    // Shell이 바텀내비를 붙이면 extendBody 때문에 이 값에 바텀내비 높이까지 포함된다.
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    // 칩 아래 16 구간과 목록 영역 맨 아래 8%에서 카드가 서서히 사라지게 해, 경계가 일자로 잘려 보이지 않게 한다.
    // 위 페이드는 목록 위 패딩(16)과 같은 길이라 스크롤하지 않은 상태의 첫 카드는 흐려지지 않는다.
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: _edgeFade,
      child: ListView.separated(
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
            onTap: () => context.push(AppRoutes.missionDetail(mission.id)),
          );
        },
      ),
    );
  }

  /// 목록 영역 맨 아래에서 페이드가 시작되는 위치 (영역 높이 대비)
  static const _bottomFadeStart = 0.92;

  /// 목록 영역 [rect]에 씌울 마스크. 그라데이션의 투명도만 쓰므로(dstIn) 색은 검정·투명으로 둔다.
  static Shader _edgeFade(Rect rect) {
    final height = rect.height;
    const fade = AppLayout.groupGap;
    if (height <= 0) {
      return const LinearGradient(
        colors: [Colors.black, Colors.black],
      ).createShader(rect);
    }
    final topEnd = (fade / height).clamp(0.0, _bottomFadeStart);
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: const [
        Colors.transparent,
        Colors.black,
        Colors.black,
        Colors.transparent,
      ],
      stops: [0, topEnd, _bottomFadeStart, 1],
    ).createShader(rect);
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
  const _EmptyList({required this.onOpenRegionPanel});

  final VoidCallback onOpenRegionPanel;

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
        onAction: onOpenRegionPanel,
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
      // Shell이 바텀내비를 붙이면 이 값에 바텀내비 높이까지 포함된다. 작은 화면·큰 글씨에서 버튼이 바에 가리지 않게 띄운다.
      padding: EdgeInsets.fromLTRB(
        AppLayout.screenHorizontal,
        _topGap,
        AppLayout.screenHorizontal,
        AppLayout.groupGap + MediaQuery.paddingOf(context).bottom,
      ),
      children: [emptyState],
    );
  }
}
