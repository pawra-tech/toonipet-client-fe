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
import 'package:toonipet_client_fe/core/route/app_routes.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_layout.dart';
import 'package:toonipet_client_fe/core/theme/app_motion.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';
import 'package:toonipet_client_fe/features/mission/presentation/mission_upload_viewmodel.dart';
import 'package:toonipet_client_fe/features/mission/presentation/widgets/photo_source_sheet.dart';
import 'package:toonipet_client_fe/features/mission/presentation/widgets/upload_box.dart';

/// 미션 인증 사진 업로드. 사진을 고르면 제출하기가 켜지고, 더보기(⋯)에서 미션을 포기할 수 있다.
class MissionUploadPage extends ConsumerWidget {
  const MissionUploadPage({super.key, required this.missionId});

  final int missionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = missionUploadViewModelProvider(missionId);
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);

    Future<void> pickPhoto() async {
      final source = await showPhotoSourceSheet(context);
      if (source == null) return;
      final isPicked = await viewModel.pickPhoto(source);
      if (!isPicked && context.mounted) {
        // TODO(#29): 카메라·사진 권한 거부 시 안내(설정으로 이동 등) 디자인 없음. 공통 알림 모달로 임시 처리
        await showAppModal(
          context,
          const AppModal.alert(
            title: '사진을 가져오지 못했어요',
            description: '카메라·사진 접근 권한을 확인해 주세요.',
          ),
        );
      }
    }

    Future<void> submit() async {
      final isSubmitted = await viewModel.submit();
      if (!context.mounted) return;
      if (isSubmitted) {
        // Figma: 제출하기 → 미션 제출 완료 (push-in)
        await GoRouter.maybeOf(
          context,
        )?.push<void>(AppRoutes.missionSubmitted(missionId));
        return;
      }
      // TODO(#29): 제출 실패 안내 디자인 없음. 공통 알림 모달로 임시 처리
      await showAppModal(
        context,
        const AppModal.alert(
          title: '사진을 제출하지 못했어요',
          description: '잠시 후 다시 시도해 주세요.',
        ),
      );
    }

    Future<void> openMoreMenu() async {
      final isGiveUpSelected = await _showMoreMenu(context);
      if (isGiveUpSelected != true || !context.mounted) return;
      final isConfirmed = await showAppModal(
        context,
        const AppModal.confirm(
          title: '미션을 포기할까요?',
          // TODO(#29): "대기 상태"는 화면의 "대기중"(진행 중)과 반대 뜻으로 읽힘. 실제로는 수락 전으로 돌아감. 문구 디자이너 확인
          description: '포기하면 올린 사진이 사라지고\n미션은 대기 상태로 돌아가요.',
          cancelLabel: '계속하기',
          confirmLabel: '포기하기',
          confirmVariant: SolidButtonVariant.danger,
        ),
      );
      if (isConfirmed != true || !context.mounted) return;
      final isGivenUp = await viewModel.giveUp();
      if (!context.mounted) return;
      if (isGivenUp) {
        // Figma: 포기하기 → 미션 목록 (push-out)
        GoRouter.maybeOf(context)?.go(AppRoutes.mission);
        return;
      }
      // TODO(#29): 포기 실패 안내 디자인 없음. 공통 알림 모달로 임시 처리
      await showAppModal(
        context,
        const AppModal.alert(
          title: '미션을 포기하지 못했어요',
          description: '잠시 후 다시 시도해 주세요.',
        ),
      );
    }

    final photoPath = state.photoPath;
    return Scaffold(
      backgroundColor: AppColors.surfacePrimary,
      appBar: AppHeader(
        title: '',
        onBack: () => Navigator.of(context).maybePop(),
        actions: [
          AppHeaderAction.icon(
            icon: AppIcons.dots,
            onTap: state.isBusy ? () {} : openMoreMenu,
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
                      style: AppTypography.title2Bold.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    '반려동물과 함께한 순간을 공유해주세요.',
                    style: AppTypography.body3Regular.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: AppLayout.sectionGap),
                  UploadBox(
                    image: photoPath == null
                        ? null
                        : FileImage(File(photoPath)),
                    onAdd: state.isBusy ? () {} : pickPhoto,
                    onRemove: viewModel.removePhoto,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: AppLayout.bottomCtaPadding.add(
              EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
            ),
            // TODO(#29): Figma 버튼 높이 55, 공통 버튼 L은 52. 디자이너 확인
            child: AppSolidButton(
              label: '제출하기',
              variant: SolidButtonVariant.brand,
              size: AppButtonSize.l,
              isExpanded: true,
              onPressed: state.canSubmit ? submit : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// 더보기(⋯) 메뉴를 헤더 오른쪽 아래에 띄운다 (Figma Motion `메뉴`: 8px 내려오며 페이드 200ms, 딤 10%).
/// "미션 포기하기"를 누르면 true, 바깥을 누르거나 뒤로가면 null이다.
Future<bool?> _showMoreMenu(BuildContext context) {
  final menuTop = MediaQuery.paddingOf(context).top + AppHeader.height;
  return Navigator.of(context, rootNavigator: true).push(
    _MoreMenuRoute(menuTop: menuTop),
  );
}

class _MoreMenuRoute extends PopupRoute<bool> {
  _MoreMenuRoute({required this.menuTop});

  final double menuTop;

  // TODO(#29): 메뉴 폭·위치는 PNG 실측 근사값. 공통 메뉴 컴포넌트가 생기면 옮긴다
  static const _menuWidth = 156.0;
  static const _slide = AppSpacing.s4;

  @override
  Color? get barrierColor => AppColors.overlayHover;

  @override
  bool get barrierDismissible => true;

  @override
  String? get barrierLabel => '메뉴 닫기';

  @override
  Duration get transitionDuration => AppMotion.menu;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return Stack(
      children: [
        Positioned(
          top: menuTop - AppSpacing.s4,
          right: AppLayout.screenHorizontal,
          width: _menuWidth,
          child: Material(
            color: AppColors.surfacePrimary,
            borderRadius: BorderRadius.circular(AppRadius.r4),
            clipBehavior: Clip.antiAlias,
            elevation: 2,
            shadowColor: AppColors.overlayHover,
            child: AppMenuItem(
              label: '미션 포기하기',
              variant: AppMenuItemVariant.danger,
              onTap: () => Navigator.of(context).pop(true),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = animation.drive(CurveTween(curve: AppMotion.curve));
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
