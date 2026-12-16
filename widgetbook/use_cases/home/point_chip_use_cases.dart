import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/features/home/presentation/widgets/point_chip.dart';
import 'package:widgetbook/widgetbook.dart';

final pointChipComponent = WidgetbookComponent(
  name: 'PointChip',
  useCases: [
    WidgetbookUseCase(name: 'Playground', builder: _playground),
  ],
);

Widget _playground(BuildContext context) {
  return PointChip(
    point: context.knobs.int.input(label: 'point', initialValue: 300),
  );
}
