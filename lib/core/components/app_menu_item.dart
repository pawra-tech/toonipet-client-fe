import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';

/// 헤더 더보기(⋯) 메뉴의 항목 한 줄. 메뉴 폭만큼 가로로 채운다.
class AppMenuItem extends StatelessWidget {
  const AppMenuItem({
    super.key,
    required this.label,
    required this.onTap,
    this.variant = AppMenuItemVariant.normal,
  });

  final String label;
  final VoidCallback onTap;
  final AppMenuItemVariant variant;

  static const height = 52.0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: ConstrainedBox(
          // 큰 글씨 설정에서 줄이 늘어나도 잘리지 않도록 최소 높이만 고정한다.
          constraints: const BoxConstraints(minHeight: height),
          child: Padding(
            // 세로 여백은 한 줄일 때는 minHeight 52에 묻히고, 큰 글씨·여러 줄일 때 글자가
            // 경계와 옆 항목에 붙지 않게 한다.
            padding: const EdgeInsets.symmetric(
              horizontal: AppPadding.p8,
              vertical: AppPadding.p4,
            ),
            // heightFactor가 없으면 Align이 부모의 최대 높이까지 늘어난다.
            child: Align(
              alignment: Alignment.centerLeft,
              heightFactor: 1,
              child: Text(
                label,
                style: AppTypography.body2Medium.copyWith(
                  color: variant.foreground,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum AppMenuItemVariant {
  normal(foreground: AppColors.textPrimary),

  /// 포기·삭제처럼 되돌릴 수 없는 동작
  danger(foreground: AppColors.textRed);

  const AppMenuItemVariant({required this.foreground});

  final Color foreground;
}
