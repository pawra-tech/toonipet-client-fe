import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_button_size.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_solid_button.dart';
import 'package:toonipet_client_fe/core/components/empty_state/app_empty_state.dart';
import 'package:toonipet_client_fe/core/components/header/app_header.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/components/modal/app_modal.dart';
import 'package:toonipet_client_fe/core/image/image_provider_from_url.dart';
import 'package:toonipet_client_fe/core/route/app_routes.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_layout.dart';
import 'package:toonipet_client_fe/core/theme/app_motion.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_detail.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_status.dart';
import 'package:toonipet_client_fe/features/mission/presentation/mission_detail_viewmodel.dart';
import 'package:toonipet_client_fe/features/mission/presentation/widgets/reward_badge.dart';

/// 미션 상세. 위쪽 미션 사진 위로 설명 시트가 올라와 있고, 시트 손잡이를 끌거나 눌러 펼치고 접는다
/// (Figma Motion `펼침 시트`: 시트 위 326 ↔ 100, 350ms. 사진·상태바·뒤로가기는 고정).
///
/// 바텀내비를 가리도록 Shell 바깥(최상위 Navigator)에 push한다.
class MissionDetailPage extends ConsumerWidget {
  const MissionDetailPage({super.key, required this.missionId});

  final int missionId;

  /// Figma 기준(390×844) 시트 위 끝 위치. 화면 맨 위(상태바 포함)부터 잰다.
  static const collapsedSheetTop = 326.0;
  static const expandedSheetTop = 100.0;

  static const _sheetRadius = AppRadius.r9;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(
      missionDetailViewModelProvider(missionId).select((state) => state.detail),
    );

    return Scaffold(
      backgroundColor: AppColors.surfacePrimary,
      body: Stack(
        children: [
          if (detail case AsyncValue(
            hasValue: true,
            requireValue: final detail,
          ))
            _DetailContent(detail: detail, missionId: missionId)
          // 다시 시도 중에는 이전 에러를 함께 가진 로딩이 오므로, 로딩을 에러보다 먼저 본다.
          else if (detail.isLoading)
            // TODO(#28): 미션 상세 로딩 화면 디자인 없음. 그 전까지 기본 인디케이터로 임시 처리
            const Center(
              child: CircularProgressIndicator(color: AppColors.iconBrand),
            )
          else
            // TODO(#28): 미션 상세 에러 화면 디자인 없음. 공통 빈 상태 컴포넌트로 임시 처리
            Center(
              child: AppEmptyState(
                title: '미션을 불러오지 못했어요',
                description: '잠시 후 다시 시도해 주세요.',
                actionLabel: '다시 시도',
                onAction: ref
                    .read(missionDetailViewModelProvider(missionId).notifier)
                    .retry,
              ),
            ),
          // 사진 위(데이터)든 흰 화면(로딩·에러)이든 같은 자리에서 돌아갈 수 있게 맨 위에 둔다.
          _BackButton(isOnPhoto: detail.hasValue),
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.isOnPhoto});

  /// 사진 위에서는 흰 아이콘, 흰 화면(로딩·에러)에서는 기본 아이콘
  final bool isOnPhoto;

  // 누르는 영역은 헤더 높이(48) 정사각형. 아이콘(24)은 그 가운데라 왼쪽으로 넓힌 만큼만 당긴다.
  static const _hitSize = AppHeader.height;
  static final _hitInset = (_hitSize - AppIconSize.l.pixels) / 2;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      // Figma: 사진 업로드 화면(AppHeader)의 뒤로가기와 같은 자리(상태바 아래 헤더 48 가운데, 왼쪽 16)에 둬서
      // 화면을 오갈 때 아이콘이 튀지 않고, 누르는 영역이 상태바를 침범하지 않는다.
      top: MediaQuery.paddingOf(context).top,
      left: AppLayout.screenHorizontal - _hitInset,
      child: Semantics(
        button: true,
        label: '뒤로가기',
        child: GestureDetector(
          onTap: () => Navigator.of(context).maybePop(),
          behavior: HitTestBehavior.opaque,
          child: SizedBox.square(
            dimension: _hitSize,
            child: Center(
              child: AppIcon(
                AppIcons.chevronLeft,
                color: isOnPhoto ? AppColors.iconInversed : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 사진 + 펼침 시트. 시트 위치(접힘 0 ↔ 펼침 1)를 이 위젯이 들고 있다.
class _DetailContent extends ConsumerStatefulWidget {
  const _DetailContent({required this.detail, required this.missionId});

  final MissionDetail detail;
  final int missionId;

  @override
  ConsumerState<_DetailContent> createState() => _DetailContentState();
}

class _DetailContentState extends ConsumerState<_DetailContent>
    with SingleTickerProviderStateMixin {
  /// 시트 위치. 0 = 접힘(위 326), 1 = 펼침(위 100)
  late final _sheet = AnimationController(vsync: this);

  static const _travel =
      MissionDetailPage.collapsedSheetTop - MissionDetailPage.expandedSheetTop;

  // 이 속도(px/s)보다 빠르게 쓸어 올리거나 내리면 놓은 위치와 상관없이 그 방향으로 펼치고 접는다.
  static const _flingVelocity = 300.0;

  bool get _isExpanded => _sheet.value >= 0.5;

  @override
  void dispose() {
    _sheet.dispose();
    super.dispose();
  }

  void _animateTo({required bool isExpanded}) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.expandSheet;
    // 지금 위치(끌다 놓은 자리 포함)에서 목표까지 펼칠 때·접을 때 모두 ease-out으로 움직인다.
    unawaited(
      _sheet.animateTo(
        isExpanded ? 1 : 0,
        duration: duration,
        curve: AppMotion.curve,
      ),
    );
  }

  void _onDragUpdate(DragUpdateDetails details) {
    // 끄는 동안에는 곡선 없이 손가락을 그대로 따라간다.
    _sheet.value -= details.delta.dy / _travel;
  }

  void _onDragEnd(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond.dy;
    final isExpanded = velocity.abs() > _flingVelocity
        ? velocity < 0
        : _isExpanded;
    _animateTo(isExpanded: isExpanded);
  }

  Future<void> _start() async {
    final viewModel = ref.read(
      missionDetailViewModelProvider(widget.missionId).notifier,
    );
    final isStarted = await viewModel.start();
    if (!mounted) return;
    if (isStarted) {
      // Figma: 미션 시작하기 → 사진 업로드 (push-in). 라우터 없이 띄운 곳(Widgetbook)에서는 상세에 머문다.
      await GoRouter.maybeOf(
        context,
      )?.push<void>(AppRoutes.missionUpload(widget.missionId));
      return;
    }
    // TODO(#28): 미션 시작 실패 안내 디자인 없음. 공통 알림 모달로 임시 처리
    await showAppModal(
      context,
      const AppModal.alert(
        title: '미션을 시작하지 못했어요',
        description: '잠시 후 다시 시도해 주세요.',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(missionDetailViewModelProvider(widget.missionId));

    return Stack(
      children: [
        // 사진은 시트 둥근 모서리 뒤까지 깔고, 시트를 펼쳐도 움직이지 않는다.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height:
              MissionDetailPage.collapsedSheetTop +
              MissionDetailPage._sheetRadius,
          child: ExcludeSemantics(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image(
                  image: imageProviderFromUrl(widget.detail.imageUrl),
                  fit: BoxFit.cover,
                  // TODO(#28): 이미지 로드 실패 시 대체 화면 디자이너 확인. 그 전까지는 빈 회색 칸(위에 딤도 그대로 덮임)
                  errorBuilder: (context, error, stackTrace) =>
                      const ColoredBox(color: AppColors.surfaceTertiary),
                ),
                // Figma: 사진 위 딤은 접힘 overlay-dim-subtle → 펼침 overlay-scrim-heavy.
                // 끄는 동안에는 시트 위치만큼 두 값 사이를 오간다.
                AnimatedBuilder(
                  animation: _sheet,
                  builder: (context, _) => ColoredBox(
                    color: Color.lerp(
                      AppColors.overlayDimSubtle,
                      AppColors.overlayScrimHeavy,
                      _sheet.value,
                    )!,
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedBuilder(
          animation: _sheet,
          builder: (context, child) {
            return Positioned(
              top: MissionDetailPage.collapsedSheetTop - _travel * _sheet.value,
              left: 0,
              right: 0,
              bottom: 0,
              child: child!,
            );
          },
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.surfacePrimary,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(MissionDetailPage._sheetRadius),
              ),
            ),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 본문 스크롤 영역은 손잡이가 보이는 띠(20) 아래에서 시작해, 스크롤해도 글자가 손잡이에 겹치지 않는다.
                    const SizedBox(height: _SheetHandle.visibleAreaHeight),
                    Expanded(
                      child: _SheetBody(
                        detail: widget.detail,
                        // 아래 버튼이 없으면 본문이 홈 인디케이터·화면 끝에 붙지 않게 안전 영역을 띄운다.
                        hasBottomButton: state.canStart || state.isStarting,
                      ),
                    ),
                    // TODO(#28): 대기중·완료 미션의 상세 하단 버튼(사진 올리기·완료 표시 등) 디자인 없음. 그 전까지 버튼 없이 둔다
                    if (state.canStart || state.isStarting)
                      _StartButton(
                        onPressed: state.isStarting ? null : _start,
                      ),
                  ],
                ),
                // 손잡이는 본문 위에 겹쳐 두어, 보이는 크기(시트 위 20 영역)보다 넓게(높이 48) 누르고 끌 수 있게 한다.
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: AnimatedBuilder(
                    animation: _sheet,
                    builder: (context, _) => _SheetHandle(
                      isExpanded: _isExpanded,
                      onTap: () => _animateTo(isExpanded: !_isExpanded),
                      onDragUpdate: _onDragUpdate,
                      onDragEnd: _onDragEnd,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// 시트 맨 위 손잡이. 위로 끌거나 눌러 펼치고, 아래로 끌거나 눌러 접는다.
class _SheetHandle extends StatelessWidget {
  const _SheetHandle({
    required this.isExpanded,
    required this.onTap,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  final bool isExpanded;
  final VoidCallback onTap;
  final GestureDragUpdateCallback onDragUpdate;
  final GestureDragEndCallback onDragEnd;

  /// Figma 실측: 손잡이(48×6)는 시트 위 20 높이 영역 가운데에 보인다.
  static const visibleAreaHeight = AppSpacing.s10;
  static const _width = 48.0;
  static const _height = 6.0;

  // 누르고 끄는 영역은 최소 터치 크기(48)로 넓힌다. 보이는 손잡이 위치는 그대로다.
  static const _hitHeight = 48.0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: isExpanded ? '미션 설명 접기' : '미션 설명 펼치기',
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onVerticalDragUpdate: onDragUpdate,
        onVerticalDragEnd: onDragEnd,
        child: SizedBox(
          height: _hitHeight,
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(
                top: (visibleAreaHeight - _height) / 2,
              ),
              child: Container(
                width: _width,
                height: _height,
                decoration: BoxDecoration(
                  color: AppColors.borderTertiary,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 보상 · 제목 · 설명 · 미션 내용 · 달성 조건. 시트 높이보다 길면 시트 안에서 스크롤한다.
class _SheetBody extends StatelessWidget {
  const _SheetBody({required this.detail, required this.hasBottomButton});

  final MissionDetail detail;

  /// 아래 "미션 시작하기" 버튼이 있으면 버튼이 안전 영역을 띄우므로 본문은 띄우지 않는다.
  final bool hasBottomButton;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      // 위: 손잡이가 보이는 띠(20) 아래로 16
      padding: EdgeInsets.fromLTRB(
        AppLayout.screenHorizontal,
        AppPadding.p8,
        AppLayout.screenHorizontal,
        AppPadding.p8 +
            (hasBottomButton ? 0 : MediaQuery.paddingOf(context).bottom),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            // TODO(#28): 보상 이름(rewardXp vs 뼈다귀 포인트) 확정 후 문구 확인
            // 완료한 미션은 목록 카드와 같이 받은 보상(회색 "+N 획득")으로 보여 준다.
            child: RewardBadge(
              point: detail.rewardXp,
              isEarned: detail.status == MissionStatus.completed,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          Semantics(
            header: true,
            child: Text(
              detail.title,
              style: AppTypography.title2Bold.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            detail.description,
            style: AppTypography.body2Regular.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: AppSpacing.s10),
          _InfoBox(label: '미션 내용', text: detail.content),
          const SizedBox(height: AppSpacing.s6),
          _InfoBox(label: '달성 조건', text: detail.completionCondition),
        ],
      ),
    );
  }
}

/// 회색 박스 안의 작은 제목 + 본문 (미션 내용 / 달성 조건)
class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.label, required this.text});

  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppPadding.p8),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppRadius.r6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.caption1Regular.copyWith(
              color: AppColors.textQuaternary,
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            text,
            style: AppTypography.body3Regular.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StartButton extends StatelessWidget {
  const _StartButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppLayout.bottomCtaPadding.add(
        EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      ),
      // TODO(#28): Figma 버튼 높이 55, 공통 버튼 L은 52. 디자이너 확인
      child: AppSolidButton(
        label: '미션 시작하기',
        variant: SolidButtonVariant.brand,
        size: AppButtonSize.l,
        isExpanded: true,
        onPressed: onPressed,
      ),
    );
  }
}
