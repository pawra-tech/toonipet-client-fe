import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/components/menu_item/app_menu_item.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:widgetbook/widgetbook.dart';

final menuItemComponent = WidgetbookComponent(
  name: 'AppMenuItem',
  useCases: [
    WidgetbookUseCase(name: 'Playground', builder: _playground),
  ],
);

/// 미션 상세 더보기 메뉴의 폭(165)에 맞춰 보여 준다.
Widget _playground(BuildContext context) {
  return ColoredBox(
    color: AppColors.surfacePrimary,
    child: SizedBox(
      width: 165,
      child: AppMenuItem(
        label: context.knobs.string(label: 'label', initialValue: '미션 포기하기'),
        onTap: () {},
        variant: context.knobs.object.dropdown(
          label: 'variant',
          options: AppMenuItemVariant.values,
          initialOption: AppMenuItemVariant.danger,
          labelBuilder: (value) => value.name,
        ),
      ),
    ),
  );
}
