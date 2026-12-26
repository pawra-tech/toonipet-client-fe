import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_button_size.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_solid_button.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/media/photo_picker.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_layout.dart';
import 'package:toonipet_client_fe/core/theme/app_motion.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';

/// 인증 사진을 어디서 가져올지 고르는 바텀시트를 띄운다 (Figma Motion `바텀시트`: 아래에서 350ms, 딤 40%).
/// 고른 곳을 돌려주고, 취소·딤·손잡이·아래로 끌기로 닫으면 null이다.
Future<PhotoSource?> showPhotoSourceSheet(BuildContext context) {
  return showModalBottomSheet<PhotoSource>(
    context: context,
    // 업로드 화면은 바텀내비가 없는 최상위 화면이라 가장 가까운 Navigator에 띄운다.
    // 최상위 Navigator를 지정하면 Widgetbook에서는 기기 프레임 밖 캔버스 전체를 덮는다.
    // 큰 글씨에서 내용이 기본 높이(화면의 9/16)를 넘으면 시트 안에서 스크롤한다.
    isScrollControlled: true,
    backgroundColor: AppColors.surfacePrimary,
    barrierColor: AppColors.overlayScrim,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(PhotoSourceSheet.radius),
      ),
    ),
    clipBehavior: Clip.antiAlias,
    sheetAnimationStyle: AnimationStyle(
      duration: AppMotion.bottomSheet,
      reverseDuration: AppMotion.bottomSheet,
      curve: AppMotion.curve,
      reverseCurve: AppMotion.curve.flipped,
    ),
    builder: (context) => PhotoSourceSheet(
      onSelect: (source) => Navigator.of(context).pop(source),
      onClose: () => Navigator.of(context).pop(),
    ),
  );
}

/// 사진 선택 바텀시트 내용 (손잡이 · 제목 · 카메라 / 앨범 · 취소)
class PhotoSourceSheet extends StatelessWidget {
  const PhotoSourceSheet({
    super.key,
    required this.onSelect,
    required this.onClose,
  });

  final ValueChanged<PhotoSource> onSelect;

  /// 취소·손잡이 탭
  final VoidCallback onClose;

  /// Figma 실측: 시트 위 모서리
  static const radius = AppRadius.r8;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppLayout.screenHorizontal,
            0,
            AppLayout.screenHorizontal,
            AppPadding.p8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Handle(onTap: onClose),
              Semantics(
                header: true,
                child: Text(
                  '인증 사진 올리기',
                  style: AppTypography.heading2Bold.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s2),
              Text(
                '미션을 한 모습이 잘 보이는 사진을 골라주세요.',
                style: AppTypography.body3Regular.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
              const SizedBox(height: AppSpacing.s8),
              _SourceOption(
                icon: AppIcons.camera,
                title: '카메라로 촬영하기',
                description: '지금 바로 사진을 찍어요',
                onTap: () => onSelect(PhotoSource.camera),
              ),
              const SizedBox(height: AppSpacing.s4),
              _SourceOption(
                icon: AppIcons.photo,
                title: '앨범에서 선택하기',
                description: '갤러리에 있는 사진을 골라요',
                onTap: () => onSelect(PhotoSource.gallery),
              ),
              const SizedBox(height: AppSpacing.s8),
              AppSolidButton(
                label: '취소',
                variant: SolidButtonVariant.secondary,
                size: AppButtonSize.l,
                isExpanded: true,
                onPressed: onClose,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Handle extends StatelessWidget {
  const _Handle({required this.onTap});

  final VoidCallback onTap;

  // Figma 실측: 시트 위 12에 40×4, 아래로 18 뒤 제목. 이 위아래 여백까지 누르는 영역으로 쓴다.
  static const _width = 40.0;
  static const _height = 4.0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '사진 선택 닫기',
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.only(
            top: AppPadding.p6,
            bottom: AppPadding.p9,
          ),
          child: Center(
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
    );
  }
}

class _SourceOption extends StatelessWidget {
  const _SourceOption({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final AppIcons icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  static const _iconCircleSize = 44.0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$title, $description',
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          // Figma 실측: 항목 높이 68 = 위아래 12 + 원 44
          padding: const EdgeInsets.symmetric(
            vertical: AppPadding.p6,
            horizontal: AppPadding.p8,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceSubtle,
            borderRadius: BorderRadius.circular(AppRadius.r6),
          ),
          child: Row(
            children: [
              Container(
                width: _iconCircleSize,
                height: _iconCircleSize,
                decoration: const BoxDecoration(
                  color: AppColors.surfacePrimary,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: AppIcon(
                  icon,
                  size: AppIconSize.l,
                  color: AppColors.iconSecondary,
                ),
              ),
              const SizedBox(width: AppSpacing.s6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.body1Bold.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      description,
                      style: AppTypography.body4Regular.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              const AppIcon(
                AppIcons.chevronRight,
                size: AppIconSize.m,
                color: AppColors.iconQuaternary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
