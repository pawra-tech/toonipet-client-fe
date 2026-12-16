import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';

import 'package:toonipet_client_fe/core/theme/app_motion.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_button_content.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_button_size.dart';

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
    AppButtonSize.l => AppTypography.heading2Medium,
    AppButtonSize.m => AppTypography.body1Medium,
    AppButtonSize.s => AppTypography.body1Regular,
  };

  double get _horizontalPadding => switch (size) {
    AppButtonSize.l || AppButtonSize.m => AppPadding.p6,
    AppButtonSize.s => AppPadding.p4,
  };

  ButtonStyle _buildStyle() => ButtonStyle(
    // FilledButton은 hover 시 elevation 1로 그림자가 생긴다. Figma 버튼은 그림자가 없다.
    elevation: const WidgetStatePropertyAll(0),
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled)
          ? SolidButtonVariant.disabledBackground
          : variant.background,
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled)
          ? SolidButtonVariant.disabledForeground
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
  ),
  secondary(
    background: AppColors.surfacePrimary,
    foreground: AppColors.textSecondary,
    // Figma에는 surfaceTertiary로 되어있지만, borderTertiary와 같은 색이므로 후자로
    border: AppColors.borderTertiary,
  );

  const SolidButtonVariant({
    required this.background,
    required this.foreground,
    this.border,
  });

  final Color background;
  final Color foreground;
  final Color? border;

  // 아래 상태 색은 Figma 실측상 모든 variant가 같다. variant별로 달라지면 필드로 옮긴다.
  /// 눌림 상태는 배경색을 바꾸지 않고 [background] 위에 덮는다 (Figma: 검정 10%).
  static const pressedOverlay = AppColors.overlayHover;

  static const disabledForeground = AppColors.textDisabled;

  /// 비활성 상태에서는 버튼 전체에 AppOpacity.muted(60%)를 함께 적용한다.
  static const disabledBackground = AppColors.surfaceDisabled;
}
