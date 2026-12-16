import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';
import 'package:widgetbook/widgetbook.dart';

final iconComponent = WidgetbookComponent(
  name: 'AppIcon',
  useCases: [
    WidgetbookUseCase(name: 'Playground', builder: _playground),
    WidgetbookUseCase(name: '전체 목록', builder: _gallery),
  ],
);

Widget _playground(BuildContext context) {
  final icon = context.knobs.object.dropdown(
    label: 'icon',
    options: AppIcons.values,
    labelBuilder: (value) => value.name,
  );
  final isFilled = context.knobs.boolean(
    label: 'isFilled',
    initialValue: false,
  );

  return AppIcon(
    icon,
    size: context.knobs.object.dropdown(
      label: 'size',
      options: AppIconSize.values,
      labelBuilder: (value) => '${value.name} (${value.pixels})',
    ),
    // Fill 스타일이 없는 아이콘은 Line으로 보여 준다.
    isFilled: isFilled && icon.hasFill,
    color: context.knobs.object.dropdown(
      label: 'color',
      options: const [
        AppColors.iconPrimary,
        AppColors.iconTertiary,
        AppColors.iconBrand,
        AppColors.iconRed,
      ],
      labelBuilder: (value) => switch (value) {
        AppColors.iconTertiary => 'iconTertiary',
        AppColors.iconBrand => 'iconBrand',
        AppColors.iconRed => 'iconRed',
        _ => 'iconPrimary',
      },
    ),
  );
}

Widget _gallery(BuildContext context) {
  final size = context.knobs.object.dropdown(
    label: 'size',
    options: AppIconSize.values,
    labelBuilder: (value) => '${value.name} (${value.pixels})',
  );

  return SingleChildScrollView(
    padding: const EdgeInsets.all(AppPadding.p8),
    child: Wrap(
      spacing: AppSpacing.s8,
      runSpacing: AppSpacing.s8,
      children: [
        for (final icon in AppIcons.values)
          SizedBox(
            width: 96,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppIcon(icon, size: size),
                    if (icon.hasFill) ...[
                      const SizedBox(width: AppSpacing.s4),
                      AppIcon(icon, size: size, isFilled: true),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.s2),
                Text(icon.name, style: AppTypography.caption1Regular),
              ],
            ),
          ),
      ],
    ),
  );
}
