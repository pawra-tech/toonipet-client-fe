import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/widgets/region_select_button.dart';
import 'package:widgetbook/widgetbook.dart';

final regionSelectButtonComponent = WidgetbookComponent(
  name: 'RegionSelectButton',
  useCases: [
    WidgetbookUseCase(name: 'Playground', builder: _playground),
  ],
);

/// 닫힘 배경(surfaceSecondary)이 Widgetbook 배경과 같아, 실제 헤더처럼 흰 배경 위에 둔다.
Widget _playground(BuildContext context) {
  return ColoredBox(
    color: AppColors.surfacePrimary,
    child: Padding(
      padding: const EdgeInsets.all(AppPadding.p8),
      child: RegionSelectButton(
        label: context.knobs.string(
          label: 'label',
          initialValue: '인천광역시 연수구',
        ),
        isOpen: context.knobs.boolean(label: 'isOpen'),
        onTap: () {},
      ),
    ),
  );
}
