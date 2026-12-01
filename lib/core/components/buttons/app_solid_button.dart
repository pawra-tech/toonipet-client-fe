import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';

import '../../theme/app_motion.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../app_icon.dart';
import 'app_button_content.dart';
import 'app_button_size.dart';

class AppSolidButton extends StatelessWidget {
  const AppSolidButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = SolidButtonVariant.primary,
    this.size = AppButtonSize.l,
    this.leadingIcon,
    this.trailingIcon,
    this.isExpanded = false,
  });

  final String label;
  final VoidCallback? onPressed; // null이면 비활성
  final SolidButtonVariant variant;
  final AppButtonSize size;
  final AppIcons? leadingIcon;
  final AppIcons? trailingIcon;
  final bool isExpanded; // 하단 CTA처럼 가로 꽉 채우기

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null;

    final button = FilledButton(
      onPressed: onPressed,
      style: _buildStyle(),
      child: AppButtonContent(
        label: label,
        size: size,
        leadingIcon: leadingIcon,
        trailingIcon: trailingIcon,
      ),
    );

    // 버튼 전체(배경+글자)를 함께 흐리게 하는 Figma 방식
    return AnimatedOpacity(
      opacity: isEnabled ? 1 : AppOpacity.muted,
      duration: AppMotion.buttonState,
      curve: AppMotion.curve,
      child: !isExpanded
          ? button
          : SizedBox(
              width: double.infinity,
              child: button,
            ),
    );
  }

  TextStyle get _textStyle => switch (size) {
    AppButtonSize.l => AppTypography.heading2Bold,
    AppButtonSize.m => AppTypography.body1Medium,
    AppButtonSize.s => AppTypography.body1Regular,
  };

  double get _horizontalPadding => switch (size) {
    AppButtonSize.l || AppButtonSize.m => AppPadding.p6,
    AppButtonSize.s => AppPadding.p4,
  };

  ButtonStyle _buildStyle() => ButtonStyle(
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled)
          ? SolidButtonVariant.disabledBackground
          : variant.background,
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled)
          ? variant.disabledForeground
          : variant.foreground,
    ),
    overlayColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.pressed)
          ? SolidButtonVariant.pressedOverlay
          // null이면 Flutter 기본 hover·focus 틴트로 폴백되므로 투명을 명시한다.
          : Colors.transparent,
    ),
    // null이면 테마 버튼 테두리로 폴백될 수 있어 테두리 없음을 명시한다.
    side: WidgetStatePropertyAll(
      variant.border == null
          ? BorderSide.none
          : BorderSide(color: variant.border!, width: AppBorderWidth.base),
    ),
    minimumSize: WidgetStatePropertyAll(Size(0, size.height)),
    maximumSize: WidgetStatePropertyAll(Size(double.infinity, size.height)),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(size.radius)),
    ),
    padding: WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: _horizontalPadding),
    ),
    textStyle: WidgetStatePropertyAll(_textStyle),
    splashFactory: NoSplash.splashFactory,
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  );
}

enum SolidButtonVariant {
  primary(
    background: AppColors.surfaceInversed,
    foreground: AppColors.textInversed,
  ),
  danger(
    background: AppColors.surfaceDanger,
    foreground: AppColors.textInversed,
  ),
  brand(
    background: AppColors.surfaceBrand,
    foreground: AppColors.textInversed,
    disabledForeground: AppColors.textTertiary,
  ),
  secondary(
    background: AppColors.surfacePrimary,
    foreground: AppColors.textSecondary,
    border: AppColors.borderTertiary,
  );

  const SolidButtonVariant({
    required this.background,
    required this.foreground,
    this.disabledForeground = AppColors.textSecondary,
    this.border,
  });

  final Color background;
  final Color foreground;

  /// 비활성 글자·아이콘 색. Brand만 다르다.
  final Color disabledForeground;
  final Color? border;

  // 아래 상태 색은 Figma 실측상 모든 variant가 같다. variant별로 달라지면 필드로 옮긴다.
  /// 눌림 상태는 배경색을 바꾸지 않고 [background] 위에 덮는다 (Figma: 검정 10%).
  static const pressedOverlay = AppColors.overlayHover;

  /// 비활성 상태에서는 버튼 전체에 AppOpacity.muted(60%)를 함께 적용한다.
  static const disabledBackground = AppColors.surfaceDisabled;
}
