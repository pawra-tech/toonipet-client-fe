import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:toonipet_client_fe/features/home/presentation/widgets/quick_menu_button.dart';
import 'package:widgetbook/widgetbook.dart';

final quickMenuButtonComponent = WidgetbookComponent(
  name: 'QuickMenuButton',
  useCases: [
    WidgetbookUseCase(name: 'Playground', builder: _playground),
  ],
);

Widget _playground(BuildContext context) {
  return QuickMenuButton(
    label: context.knobs.string(label: 'label', initialValue: '꾸미기'),
    image: SvgPicture.asset('assets/images/home_shirt.svg'),
    hasNewBadge: context.knobs.boolean(
      label: 'hasNewBadge',
      initialValue: true,
    ),
    onTap: () {},
  );
}
