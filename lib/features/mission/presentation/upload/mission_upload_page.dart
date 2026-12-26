import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_button_size.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_solid_button.dart';
import 'package:toonipet_client_fe/core/components/header/app_header.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/components/menu_item/app_menu_item.dart';
import 'package:toonipet_client_fe/core/components/modal/app_modal.dart';
import 'package:toonipet_client_fe/core/image/image_provider_from_url.dart';
import 'package:toonipet_client_fe/core/route/app_routes.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_layout.dart';
import 'package:toonipet_client_fe/core/theme/app_motion.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';
import 'package:toonipet_client_fe/features/mission/presentation/upload/mission_upload_viewmodel.dart';
import 'package:toonipet_client_fe/features/mission/presentation/upload/widgets/photo_source_sheet.dart';
import 'package:toonipet_client_fe/features/mission/presentation/upload/widgets/upload_box.dart';

/// 미션 인증 사진 업로드. 사진을 고르면 제출하기가 켜지고, 더보기(⋯)에서 미션을 포기할 수 있다.
class MissionUploadPage extends ConsumerStatefulWidget {
  const MissionUploadPage({super.key, required this.missionId});

  final int missionId;

  @override
  ConsumerState<MissionUploadPage> createState() => _MissionUploadPageState();
}

class _MissionUploadPageState extends ConsumerState<MissionUploadPage> {
  /// 시트·메뉴·피커·모달·제출 흐름이 끝날 때까지 다른 흐름을 시작하지 않는다.
  /// 연타하면 시트가 두 장 뜨거나, 시트가 닫히고 피커가 뜨기 전 틈에 다시 열리는 것을 막는다.
  bool _isFlowRunning = false;

  int get _missionId => widget.missionId;

  MissionUploadViewModel get _viewModel =>
      ref.read(missionUploadViewModelProvider(_missionId).notifier);

  // 시트·메뉴와 같은 이유로 가장 가까운 Navigator에 띄운다 (`showPhotoSourceSheet` 참고).
  Future<bool?> _showModal(AppModal modal) =>
      showAppModal(context, modal, useRootNavigator: false);

  /// 요청 중이거나 다른 흐름이 진행 중이면 [flow]를 무시한다.
  Future<void> _runExclusive(Future<void> Function() flow) async {
    final isBusy = ref.read(missionUploadViewModelProvider(_missionId)).isBusy;
    if (_isFlowRunning || isBusy) return;
    _isFlowRunning = true;
    try {
      await flow();
    } finally {
      _isFlowRunning = false;
    }
  }

  Future<void> _pickPhoto() => _runExclusive(() async {
    final source = await showPhotoSourceSheet(context);
    if (source == null) return;
    final isPicked = await _viewModel.pickPhoto(source);
    if (!isPicked && mounted) {
      // TODO(#29): 카메라·사진 권한 거부 시 안내(설정으로 이동 등) 디자인 없음. 공통 알림 모달로 임시 처리
      await _showModal(
        const AppModal.alert(
          title: '사진을 가져오지 못했어요',
          description: '카메라·사진 접근 권한을 확인해 주세요.',
        ),
      );
    }
  });

  Future<void> _submit() async {
    final isSubmitted = await _viewModel.submit();
    if (!mounted) return;
    if (isSubmitted) {
      // Figma: 제출하기 → 미션 제출 완료 (push-in)
      await GoRouter.maybeOf(
        context,
      )?.push<void>(AppRoutes.missionSubmitted(_missionId));
      return;
    }
    // TODO(#29): 제출 실패 안내 디자인 없음. 공통 알림 모달로 임시 처리
    await _showModal(
      const AppModal.alert(
        title: '사진을 제출하지 못했어요',
        description: '잠시 후 다시 시도해 주세요.',
      ),
    );
  }

  Future<void> _openMoreMenu() => _runExclusive(() async {
    final isGiveUpSelected = await _showMoreMenu(context);
    if (isGiveUpSelected != true || !mounted) return;
    final isConfirmed = await _showModal(
      const AppModal.confirm(
        title: '미션을 포기할까요?',
        // TODO(#29): "대기 상태"는 화면의 "대기중"(진행 중)과 반대 뜻으로 읽힘. 실제로는 수락 전으로 돌아감. 문구 디자이너 확인
        description: '포기하면 올린 사진이 사라지고\n미션은 대기 상태로 돌아가요.',
        cancelLabel: '계속하기',
        confirmLabel: '포기하기',
        confirmVariant: SolidButtonVariant.danger,
      ),
    );
    if (isConfirmed != true || !mounted) return;
    final isGivenUp = await _viewModel.giveUp();
    if (!mounted) return;
    if (isGivenUp) {
      // Figma: 포기하기 → 미션 목록 (push-out)
      GoRouter.maybeOf(context)?.go(AppRoutes.mission);
      return;
    }
    // TODO(#29): 포기 실패 안내 디자인 없음. 공통 알림 모달로 임시 처리
    await _showModal(
      const AppModal.alert(
        title: '미션을 포기하지 못했어요',
        description: '잠시 후 다시 시도해 주세요.',
      ),
    );
  });

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(missionUploadViewModelProvider(_missionId));

    final photoPath = state.photoPath;
    return Scaffold(
      backgroundColor: AppColors.surfacePrimary,
      appBar: AppHeader(
        title: '',
        onBack: () => Navigator.of(context).maybePop(),
        actions: [
          AppHeaderAction.icon(
            icon: AppIcons.dots,
            onTap: _openMoreMenu,
            semanticLabel: '더보기',
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: AppLayout.screenPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      '사진을 업로드해주세요',
                      style: AppTypography.title1Bold.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  Text(
                    '반려동물과 함께한 순간을 공유해주세요.',
                    style: AppTypography.body3Regular.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: AppLayout.sectionGap),
                  UploadBox(
                    image: photoPath == null ? null : _photoImage(photoPath),
                    onAdd: _pickPhoto,
                    onRemove: _viewModel.removePhoto,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: AppLayout.bottomCtaPaddingOf(
              MediaQuery.paddingOf(context).bottom,
            ),
            // TODO(#29): Figma 버튼 높이 55, 공통 버튼 L은 52. 디자이너 확인
            child: AppSolidButton(
              label: '제출하기',
              variant: SolidButtonVariant.brand,
              size: AppButtonSize.l,
              isExpanded: true,
              // 제출 완료 화면으로 넘어가는 동안에도 흐름을 잡아 두어 전환 중 다시 제출하지 않게 한다.
              onPressed: state.canSubmit ? () => _runExclusive(_submit) : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// 기기 파일 경로는 `FileImage`로, Widgetbook(웹) 미리보기용 `asset:` 주소는 `AssetImage`로 읽는다.
ImageProvider _photoImage(String path) => path.startsWith('asset:')
    ? imageProviderFromUrl(path)
    : FileImage(File(path));

/// 더보기(⋯) 메뉴를 헤더 오른쪽 아래에 띄운다 (Figma Motion `메뉴`: 8px 내려오며 페이드 200ms, 딤 10%).
/// "미션 포기하기"를 누르면 true, 바깥을 누르거나 뒤로가면 null이다.
Future<bool?> _showMoreMenu(BuildContext context) {
  // 사진 선택 시트와 같은 이유로 가장 가까운 Navigator에 띄운다 (`showPhotoSourceSheet` 참고).
  return Navigator.of(context).push(
    _MoreMenuRoute(isMotionDisabled: MediaQuery.disableAnimationsOf(context)),
  );
}

class _MoreMenuRoute extends PopupRoute<bool> {
  _MoreMenuRoute({required this.isMotionDisabled});

  /// 동작 줄이기 설정. 열고 닫는 시간까지 0으로 해 딤도 바로 나타나고 사라진다.
  final bool isMotionDisabled;

  // Figma 실측: 메뉴 폭 160, 헤더 아래에서 8 겹쳐 뜬다.
  // TODO(#29): 공통 메뉴 컴포넌트가 생기면 옮긴다
  static const _menuWidth = 160.0;
  static const _slide = AppSpacing.s4;

  // Figma Motion `메뉴`: 그림자 6% · blur 8. 위보다 아래로 더 퍼지는 PNG 실측에 맞춰 아래로 2 내린다.
  static const _shadowBlur = 8.0;
  static const _shadowOffset = Offset(0, AppSpacing.s1);

  @override
  Color? get barrierColor => AppColors.overlayHover;

  @override
  bool get barrierDismissible => true;

  @override
  String? get barrierLabel => '메뉴 닫기';

  @override
  Duration get transitionDuration =>
      isMotionDisabled ? Duration.zero : AppMotion.menu;

  // 닫을 때도 빠르게 시작해 천천히 끝나도록(ease-out) 역방향 곡선을 뒤집어 둔다 (지역 패널과 같은 방식).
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

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    // 열린 채로 화면 회전 등으로 상단 안전 영역이 바뀌어도 헤더 아래에 붙도록 그릴 때마다 계산한다.
    final menuTop = MediaQuery.paddingOf(context).top + AppHeader.height;
    // 스크린 리더가 메뉴를 새 화면으로 읽고 아래 업로드 화면으로 초점이 새지 않게 한다.
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: '더보기 메뉴',
      child: Stack(
        children: [
          Positioned(
            top: menuTop - AppSpacing.s4,
            right: AppLayout.screenHorizontal,
            width: _menuWidth,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.r6),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.shadowMenu,
                    blurRadius: _shadowBlur,
                    offset: _shadowOffset,
                  ),
                ],
              ),
              // 항목의 누름 배경이 메뉴 모서리 밖으로 나가지 않도록 같은 모서리로 잘라 낸다.
              child: Material(
                color: AppColors.surfacePrimary,
                borderRadius: BorderRadius.circular(AppRadius.r6),
                clipBehavior: Clip.antiAlias,
                child: AppMenuItem(
                  label: '미션 포기하기',
                  variant: AppMenuItemVariant.danger,
                  // 닫히는 중(이미 pop된 뒤)에 들어온 탭이 아래 화면까지 닫지 않도록 맨 위일 때만 닫는다.
                  onTap: () {
                    if (isCurrent) navigator?.pop(true);
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // 동작 줄이기 설정이면 움직임 없이 바로 보이고 사라진다.
    if (isMotionDisabled) return child;
    final curved = _curved;
    return FadeTransition(
      opacity: curved,
      child: AnimatedBuilder(
        animation: curved,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, -_slide * (1 - curved.value)),
          child: child,
        ),
        child: child,
      ),
    );
  }
}
