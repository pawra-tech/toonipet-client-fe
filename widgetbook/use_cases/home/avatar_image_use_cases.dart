import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/features/home/presentation/widgets/avatar_image.dart';
import 'package:widgetbook/widgetbook.dart';

final avatarImageComponent = WidgetbookComponent(
  name: 'AvatarImage',
  useCases: [
    WidgetbookUseCase(name: 'Playground', builder: _playground),
  ],
);

Widget _playground(BuildContext context) {
  return SizedBox.square(
    dimension: context.knobs.double.slider(
      label: 'size',
      initialValue: 240,
      min: 80,
      max: 360,
    ),
    child: AvatarImage(
      url: context.knobs.string(
        label: 'url',
        initialValue: 'asset:///assets/images/home_avatar_sample.png',
      ),
    ),
  );
}
