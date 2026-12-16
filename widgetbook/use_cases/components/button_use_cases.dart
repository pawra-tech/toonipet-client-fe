import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_button_size.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_solid_button.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_text_button.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:widgetbook/widgetbook.dart';

final solidButtonComponent = WidgetbookComponent(
  name: 'AppSolidButton',
  useCases: [
    WidgetbookUseCase(name: 'Playground', builder: _solidPlayground),
    WidgetbookUseCase(name: '전체 조합', builder: _solidMatrix),
  ],
);

final textButtonComponent = WidgetbookComponent(
  name: 'AppTextButton',
  useCases: [
    WidgetbookUseCase(name: 'Playground', builder: _textPlayground),
  ],
);

AppButtonSize _sizeKnob(BuildContext context) => context.knobs.object.dropdown(
  label: 'size',
  options: AppButtonSize.values,
  labelBuilder: (value) => '${value.name} (${value.height.toInt()})',
);

AppIcons? _iconKnob(BuildContext context, String label, AppIcons initial) {
  final isVisible = context.knobs.boolean(
    label: '$label 표시',
    initialValue: true,
  );
  final icon = context.knobs.object.dropdown(
    label: label,
    options: AppIcons.values,
    initialOption: initial,
    labelBuilder: (value) => value.name,
  );
  return isVisible ? icon : null;
}

// 버튼 눌림 동작은 카탈로그에서 확인만 하므로 빈 콜백을 쓴다.
VoidCallback? _onPressed(BuildContext context) =>
    context.knobs.boolean(label: 'enabled', initialValue: true) ? () {} : null;

Widget _solidPlayground(BuildContext context) {
  return AppSolidButton(
    label: context.knobs.string(label: 'label', initialValue: '버튼'),
    onPressed: _onPressed(context),
    variant: context.knobs.object.dropdown(
      label: 'variant',
      options: SolidButtonVariant.values,
      labelBuilder: (value) => value.name,
    ),
    size: _sizeKnob(context),
    leadingIcon: _iconKnob(context, 'leadingIcon', AppIcons.add),
    trailingIcon: _iconKnob(context, 'trailingIcon', AppIcons.chevronRight),
    isExpanded: context.knobs.boolean(label: 'isExpanded', initialValue: false),
  );
}

/// Figma `SolidButton` 프레임처럼 variant × 상태를 한 화면에 모아 비교한다.
Widget _solidMatrix(BuildContext context) {
  final size = _sizeKnob(context);

  return SingleChildScrollView(
    padding: const EdgeInsets.all(AppPadding.p8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final variant in SolidButtonVariant.values) ...[
          Wrap(
            spacing: AppSpacing.s6,
            children: [
              for (final isEnabled in [true, false])
                AppSolidButton(
                  label: variant.name,
                  onPressed: isEnabled ? () {} : null,
                  variant: variant,
                  size: size,
                  leadingIcon: AppIcons.add,
                  trailingIcon: AppIcons.chevronRight,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s6),
        ],
      ],
    ),
  );
}

Widget _textPlayground(BuildContext context) {
  return AppTextButton(
    label: context.knobs.string(label: 'label', initialValue: '버튼'),
    onPressed: _onPressed(context),
    variant: context.knobs.object.dropdown(
      label: 'variant',
      options: TextButtonVariant.values,
      labelBuilder: (value) => value.name,
    ),
    size: _sizeKnob(context),
    leadingIcon: _iconKnob(context, 'leadingIcon', AppIcons.add),
    trailingIcon: _iconKnob(context, 'trailingIcon', AppIcons.chevronRight),
  );
}
