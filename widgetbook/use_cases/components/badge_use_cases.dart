import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/components/badge/app_badge.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:widgetbook/widgetbook.dart';

final badgeComponent = WidgetbookComponent(
  name: 'AppBadge',
  useCases: [
    WidgetbookUseCase(name: 'Playground', builder: _playground),
    WidgetbookUseCase(name: '전체 색상', builder: _gallery),
  ],
);

AppBadgeSize _sizeKnob(BuildContext context) => context.knobs.object.dropdown(
  label: 'size',
  options: AppBadgeSize.values,
  labelBuilder: (value) => '${value.name} (${value.height.toInt()})',
);

/// 앞 아이콘 on/off. 켜면 미션 보상 뱃지처럼 뼈다귀(Fill)를 붙인다.
AppIcons? _leadingIconKnob(BuildContext context) =>
    context.knobs.boolean(label: 'leadingIcon (bone)', initialValue: false)
    ? AppIcons.bone
    : null;

Widget _playground(BuildContext context) {
  return AppBadge(
    label: context.knobs.string(label: 'label', initialValue: 'LV.7'),
    color: context.knobs.object.dropdown(
      label: 'color',
      options: AppBadgeColor.values,
      labelBuilder: (value) => value.name,
    ),
    size: _sizeKnob(context),
    leadingIcon: _leadingIconKnob(context),
  );
}

Widget _gallery(BuildContext context) {
  final size = _sizeKnob(context);
  final leadingIcon = _leadingIconKnob(context);

  return Wrap(
    spacing: AppSpacing.s4,
    runSpacing: AppSpacing.s4,
    children: [
      for (final color in AppBadgeColor.values)
        AppBadge(
          label: color.name,
          color: color,
          size: size,
          leadingIcon: leadingIcon,
        ),
    ],
  );
}
