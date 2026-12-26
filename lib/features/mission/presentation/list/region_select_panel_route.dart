import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toonipet_client_fe/core/components/empty_state/app_empty_state.dart';
import 'package:toonipet_client_fe/core/components/header/app_header.dart';
import 'package:toonipet_client_fe/core/route/app_shell.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_motion.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/mission_viewmodel.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/widgets/region_select_panel.dart';

/// 지역 선택 패널 route의 결과. 닫기만 하면(딤·헤더 탭, 뒤로가기, 손잡이) null이고,
/// "적용하기"를 누르면 고른 지역을 담는다.
typedef _RegionPanelResult = ({RegionSelection? region});

/// 미션 헤더 바로 아래에서 지역 선택 패널을 내린다 (Figma Motion: 상단 패널, 슬라이드 다운 + 딤).
///
/// 딤이 바텀내비까지 덮어야 해서 Shell을 감싸는 Navigator에 띄우고, 헤더는 딤 없이 그대로 보이게 둔다.
///
/// "적용하기"를 누르면 패널이 닫히기 시작할 때 [onApply]를 부른다(닫기만 하면 부르지 않는다).
/// 돌려주는 Future는 닫힘 애니메이션이 끝난 뒤 완료된다. 닫히는 동안에는 패널이 입력을 아래 화면으로
/// 흘려보내므로, 그때까지 다시 열지 않아야 패널이 겹쳐 열리지 않는다.
Future<void> showRegionSelectPanel(
  BuildContext context, {
  required ValueChanged<RegionSelection?> onApply,
}) async {
  final route = _RegionPanelRoute(
    // 그 Navigator는 화면이 쓰는 ProviderScope 바깥일 수 있어(Widgetbook·테스트), 같은 container를 넘긴다.
    container: ProviderScope.containerOf(context),
    panelTop: MediaQuery.paddingOf(context).top + AppHeader.height,
  );
  unawaited(
    AppShellScaffold.overlayNavigatorOf(context).push(route).then((result) {
      if (result != null) onApply(result.region);
    }),
  );
  await route.completed;
}

class _RegionPanelRoute extends PopupRoute<_RegionPanelResult> {
  _RegionPanelRoute({required this.container, required this.panelTop});

  final ProviderContainer container;

  /// 패널이 시작하는 높이 (상태바 + 헤더). 이 위는 딤 없이 화면이 그대로 보인다.
  final double panelTop;

  // 딤은 헤더 아래에만 직접 그린다 (기본 barrier는 화면 전체를 덮는다).
  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => false;

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration => AppMotion.topPanel;

  // 닫을 때도 빠르게 시작해 천천히 끝나도록(ease-out) 역방향 곡선을 뒤집어 둔다.
  late final CurvedAnimation _curved = CurvedAnimation(
    parent: animation!,
    curve: AppMotion.curve,
    reverseCurve: AppMotion.curve.flipped,
  );

  @override
  void dispose() {
    _curved.dispose();
    super.dispose();
  }

  // 닫히는 중(이미 pop된 뒤)에 들어온 입력이 아래 화면까지 닫지 않도록 이 패널이 맨 위일 때만 닫는다.
  void _close([_RegionPanelResult? result]) {
    if (isCurrent) navigator?.pop(result);
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final curved = _curved;
    void close() => _close();

    return UncontrolledProviderScope(
      container: container,
      child: Stack(
        children: [
          // 헤더 자리: 눌러도(지역 버튼 포함) 패널만 닫는다.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: panelTop,
            child: Semantics(
              label: '지역 선택 닫기',
              button: true,
              onTap: close,
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: close,
              ),
            ),
          ),
          Positioned(
            top: panelTop,
            left: 0,
            right: 0,
            bottom: 0,
            child: Stack(
              children: [
                Positioned.fill(
                  child: FadeTransition(
                    opacity: curved,
                    child: Semantics(
                      label: '지역 선택 닫기',
                      button: true,
                      onTap: close,
                      excludeSemantics: true,
                      child: GestureDetector(
                        onTap: close,
                        child: const ColoredBox(color: AppColors.overlayScrim),
                      ),
                    ),
                  ),
                ),
                // 패널 크기로 잘라, 헤더 아래 경계에서 패널이 나오는 것처럼 보이게 한다.
                Align(
                  alignment: Alignment.topCenter,
                  child: ClipRect(
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(0, -1),
                        end: Offset.zero,
                      ).animate(curved),
                      child: _PanelSurface(onClose: close, onApply: _close),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PanelSurface extends ConsumerWidget {
  const _PanelSurface({required this.onClose, required this.onApply});

  final VoidCallback onClose;
  final ValueChanged<_RegionPanelResult> onApply;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final regions = ref.watch(
      missionViewModelProvider.select((state) => state.regions),
    );
    final initialSelection = ref.read(missionViewModelProvider).filter.region;
    final viewModel = ref.read(missionViewModelProvider.notifier);

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: '지역 선택',
      child: Material(
        color: AppColors.surfacePrimary,
        // Figma 실측: 패널 아래 모서리 24
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.r10),
        ),
        clipBehavior: Clip.antiAlias,
        child: switch (regions) {
          AsyncValue(hasValue: true, requireValue: final regions) =>
            RegionSelectPanel(
              regions: regions,
              initialSelection: initialSelection,
              onApply: (region) => onApply((region: region)),
              // TODO(#27): "현재 위치로 설정"은 위치 권한·좌표→지역 변환 방식이 전체 회의 안건. 정해지면 onCurrentLocation 연결
              onClose: onClose,
            ),
          // TODO(#27): 지역 목록 로딩·에러 화면 디자인 없음. 목록 영역 높이에 기본 표시로 임시 처리
          _ => SizedBox(
            height: RegionSelectPanel.listHeight,
            child: regions.isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.iconBrand,
                    ),
                  )
                : Align(
                    alignment: Alignment.topCenter,
                    child: AppEmptyState(
                      title: '지역 목록을 불러오지 못했어요',
                      description: '잠시 후 다시 시도해 주세요.',
                      actionLabel: '다시 시도',
                      onAction: viewModel.retry,
                    ),
                  ),
          ),
        },
      ),
    );
  }
}
