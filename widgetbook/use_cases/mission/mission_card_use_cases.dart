import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/theme/app_layout.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/features/mission/presentation/widgets/mission_card.dart';
import 'package:widgetbook/widgetbook.dart';

import 'mission_sample_image.dart';

final missionCardComponent = WidgetbookComponent(
  name: 'MissionCard',
  useCases: [
    WidgetbookUseCase(name: 'Playground', builder: _playground),
    WidgetbookUseCase(name: '상태 비교', builder: _states),
  ],
);

/// 미션 목록처럼 좌우 16 여백 안에서 가로로 꽉 채운 모습을 보여 준다.
Widget _playground(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppLayout.screenHorizontal,
    ),
    child: MissionCard(
      title: context.knobs.string(label: 'title', initialValue: '산책하러 나가기'),
      description: context.knobs.string(
        label: 'description',
        initialValue: '간단하게 산책하러 가볼까요?',
      ),
      rewardPoint: context.knobs.int.input(
        label: 'rewardPoint',
        initialValue: 160,
      ),
      status: context.knobs.object.dropdown(
        label: 'status',
        options: MissionCardStatus.values,
        labelBuilder: (status) => status.name,
      ),
      thumbnail: missionSampleImage,
      onTap: () {},
    ),
  );
}

Widget _states(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppLayout.screenHorizontal,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.s6,
      children: [
        for (final status in MissionCardStatus.values)
          MissionCard(
            title: '산책하러 나가기',
            description: '간단하게 산책하러 가볼까요?',
            rewardPoint: 160,
            status: status,
            thumbnail: missionSampleImage,
            onTap: () {},
          ),
      ],
    ),
  );
}
