import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/theme/app_layout.dart';
import 'package:toonipet_client_fe/features/home/presentation/widgets/pet_status_card.dart';
import 'package:widgetbook/widgetbook.dart';

final petStatusCardComponent = WidgetbookComponent(
  name: 'PetStatusCard',
  useCases: [
    WidgetbookUseCase(name: 'Playground', builder: _playground),
  ],
);

/// 홈 화면처럼 좌우 16 여백 안에서 가로로 꽉 채운 모습을 보여 준다.
Widget _playground(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppLayout.screenHorizontal,
    ),
    child: PetStatusCard(
      name: context.knobs.string(label: 'name', initialValue: '냥냥이'),
      level: context.knobs.int.input(label: 'level', initialValue: 7),
      progress: context.knobs.double.slider(
        label: 'progress',
        initialValue: 0.56,
        min: 0,
        max: 1,
      ),
    ),
  );
}
