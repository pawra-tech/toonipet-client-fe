import 'package:flutter/material.dart';

import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_motion.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_button_content.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_button_size.dart';

class AppTextButton extends StatelessWidget {
  const AppTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = TextButtonVariant.primary,
    this.size = AppButtonSize.l,
    this.leadingIcon,
    this.trailingIcon,
    this.isExpanded = false,
  });

  final String label;
  final VoidCallback? onPressed; // null이면 비활성
  final TextButtonVariant variant;
  final AppButtonSize size;
  final AppIcons? leadingIcon;
  final AppIcons? trailingIcon;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null;

    final button = TextButton(
      onPressed: onPressed,
      style: _buildStyle(),
      child: AppButtonContent(
        label: label,
        size: size,
        leadingIcon: leadingIcon,
        trailingIcon: trailingIcon,
      ),
    );

    return AnimatedOpacity(
      // TODO(#6): Figma에는 투명도 50%로 되어있으나, 디자인 토큰에 정의되어 있지않음 디자이너에게 문의 후 수정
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
    AppButtonSize.l => AppTypography.body1Medium,
    AppButtonSize.m || AppButtonSize.s => AppTypography.body1Regular,
  };

  double get _horizontalPadding => switch (size) {
    AppButtonSize.l => AppPadding.p6,
    AppButtonSize.m => AppPadding.p4,
    AppButtonSize.s => AppPadding.p2,
  };

  ButtonStyle _buildStyle() => ButtonStyle(
    // null이면 테마 버튼 배경으로 폴백될 수 있어 투명을 명시한다.
    backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled)
          ? TextButtonVariant.disabledForeground
          : variant.foreground,
    ),
    overlayColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.pressed)
          ? TextButtonVariant.pressedOverlay
          // null이면 Flutter 기본 hover·focus 틴트로 폴백되므로 투명을 명시한다.
          : Colors.transparent,
    ),
    side: const WidgetStatePropertyAll(BorderSide.none),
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

enum TextButtonVariant {
  primary(foreground: AppColors.textSecondary),
  danger(foreground: AppColors.textRed),

  // TODO(#6): Text Button 보드에는 없고 Modal(Alert) 확인 버튼에서만 쓰인다. 디자이너 확인 후 보드에 반영 요청
  brand(foreground: AppColors.textBrand);

  const TextButtonVariant({required this.foreground});

  final Color foreground;

  /// 눌림 상태는 배경 없이 검정 10%를 덮는다
  static const pressedOverlay = AppColors.overlayHover;

  /// 비활성 글자·아이콘 색. 모든 variant가 같고, 버튼 전체 60% 투명도와 함께 적용된다.
  static const disabledForeground = AppColors.textDisabled;
}
