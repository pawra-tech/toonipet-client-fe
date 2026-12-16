import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/theme/app_layout.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/features/home/presentation/widgets/pet_status_card.dart';
import 'package:widgetbook/widgetbook.dart';

final petStatusCardComponent = WidgetbookComponent(
  name: 'PetStatusCard',
  useCases: [
    WidgetbookUseCase(name: 'Playground', builder: _playground),
    WidgetbookUseCase(name: '진행률 비교', builder: _progressComparison),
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

/// 낮은 진행률(채움 폭이 바 높이 26보다 좁은 약 8% 미만)에서 채움이 트랙 밖으로 나가지 않는지 나란히 비교한다.
Widget _progressComparison(BuildContext context) {
  const values = [0.0, 0.01, 0.03, 0.06, 0.1, 0.56, 1.0];

  return SingleChildScrollView(
    padding: const EdgeInsets.symmetric(
      horizontal: AppLayout.screenHorizontal,
    ),
    child: Column(
      spacing: AppSpacing.s4,
      children: [
        for (final value in values)
          PetStatusCard(name: '냥냥이', level: 7, progress: value),
      ],
    ),
  );
}
