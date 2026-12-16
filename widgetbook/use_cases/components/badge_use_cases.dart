import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/components/badge/app_badge.dart';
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

Widget _playground(BuildContext context) {
  return AppBadge(
    label: context.knobs.string(label: 'label', initialValue: 'LV.7'),
    color: context.knobs.object.dropdown(
      label: 'color',
      options: AppBadgeColor.values,
      labelBuilder: (value) => value.name,
    ),
    size: _sizeKnob(context),
  );
}

Widget _gallery(BuildContext context) {
  final size = _sizeKnob(context);

  return Wrap(
    spacing: AppSpacing.s4,
    runSpacing: AppSpacing.s4,
    children: [
      for (final color in AppBadgeColor.values)
        AppBadge(label: color.name, color: color, size: size),
    ],
  );
}
