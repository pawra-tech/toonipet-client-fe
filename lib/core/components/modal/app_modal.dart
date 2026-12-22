import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_solid_button.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_text_button.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_motion.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';

/// [modal]을 화면 가운데에 띄우고, 누른 버튼을 돌려준다.
///
/// 확인 버튼은 `true`, 취소 버튼은 `false`, 시스템 뒤로가기로 닫으면 `null`이다.
/// Figma Motion 규칙에 따라 딤([AppColors.overlayScrim])과 함께 페이드되며, 딤을 탭해도 닫히지 않는다.
///
/// 기본은 바텀내비까지 덮도록 최상위 Navigator에 띄운다. 바텀내비가 없는 최상위 화면(업로드 등)은
/// [useRootNavigator]를 false로 넘겨 가장 가까운 Navigator에 띄운다. 앱에서는 같은 Navigator라 차이가 없고,
/// Widgetbook에서는 기기 프레임 안에만 뜬다.
Future<bool?> showAppModal(
  BuildContext context,
  AppModal modal, {
  bool useRootNavigator = true,
}) {
  return showGeneralDialog<bool>(
    context: context,
    useRootNavigator: useRootNavigator,
    barrierColor: AppColors.overlayScrim,
    transitionDuration: AppMotion.modal,
    pageBuilder: (context, animation, secondaryAnimation) => modal,
    transitionBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: AppMotion.curve),
          child: child,
        ),
  );
}

/// 확인·선택이 필요한 다이얼로그. [showAppModal]로 띄운다.
///
/// - [AppModal.alert]: 안내 후 확인 텍스트 버튼 하나
/// - [AppModal.confirm]: 취소(Secondary)와 확인 솔리드 버튼 두 개
class AppModal extends StatelessWidget {
  const AppModal.alert({
    super.key,
    required this.title,
    this.description,
    this.confirmLabel = '확인',
  }) : cancelLabel = null,
       confirmVariant = SolidButtonVariant.brand;

  const AppModal.confirm({
    super.key,
    required this.title,
    this.description,
    this.cancelLabel = '아니요',
    this.confirmLabel = '예',
    this.confirmVariant = SolidButtonVariant.brand,
  });

  final String title;
  final String? description;
  final String confirmLabel;

  /// null이면 Alert(버튼 하나)다.
  final String? cancelLabel;

  /// Confirm의 확인 버튼 색. 포기·삭제처럼 되돌릴 수 없는 동작은 [SolidButtonVariant.danger].
  final SolidButtonVariant confirmVariant;

  /// Figma 기준 카드 폭 (390 화면에서 좌우 36 여백).
  static const width = 318.0;

  @override
  Widget build(BuildContext context) {
    final cancelLabel = this.cancelLabel;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppPadding.p17),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: width),
          // AlertDialog를 쓰지 않아 빠지는 대화상자 정보를 직접 넣는다. 스크린리더가 열릴 때
          // 제목을 대화상자 이름으로 읽고, 포커스를 이 안에 가둔다.
          child: Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            label: title,
            child: Material(
              color: AppColors.surfacePrimary,
              borderRadius: BorderRadius.circular(AppRadius.r9),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppPadding.p10,
                      AppPadding.p10,
                      AppPadding.p10,
                      0,
                    ),
                    child: _Texts(title: title, description: description),
                  ),
                  if (cancelLabel == null)
                    _AlertAction(label: confirmLabel)
                  else
                    _ConfirmActions(
                      cancelLabel: cancelLabel,
                      confirmLabel: confirmLabel,
                      confirmVariant: confirmVariant,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Texts extends StatelessWidget {
  const _Texts({required this.title, required this.description});

  final String title;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final description = this.description;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: AppTypography.heading2Bold.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (description != null) ...[
          const SizedBox(height: AppSpacing.s4),
          Text(
            description,
            style: AppTypography.body3Regular.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ],
    );
  }
}

class _AlertAction extends StatelessWidget {
  const _AlertAction({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    // Figma Alert: 좌우 20, 설명→버튼 16, 아래 8 (텍스트 버튼 자체 높이가 있어 아래 여백이 작다)
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppPadding.p10,
        AppSpacing.s8,
        AppPadding.p10,
        AppPadding.p4,
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: AppTextButton(
          label: label,
          variant: TextButtonVariant.brand,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ),
    );
  }
}

class _ConfirmActions extends StatelessWidget {
  const _ConfirmActions({
    required this.cancelLabel,
    required this.confirmLabel,
    required this.confirmVariant,
  });

  final String cancelLabel;
  final String confirmLabel;
  final SolidButtonVariant confirmVariant;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppPadding.p10,
        AppSpacing.s12,
        AppPadding.p10,
        AppPadding.p10,
      ),
      child: Row(
        spacing: AppSpacing.s4,
        children: [
          Expanded(
            child: AppSolidButton(
              label: cancelLabel,
              variant: SolidButtonVariant.secondary,
              isExpanded: true,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ),
          Expanded(
            child: AppSolidButton(
              label: confirmLabel,
              variant: confirmVariant,
              isExpanded: true,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ),
        ],
      ),
    );
  }
}
