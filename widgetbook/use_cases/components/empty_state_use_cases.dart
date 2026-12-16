import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/components/empty_state/app_empty_state.dart';
import 'package:widgetbook/widgetbook.dart';

final emptyStateComponent = WidgetbookComponent(
  name: 'AppEmptyState',
  useCases: [
    WidgetbookUseCase(name: 'Playground', builder: _playground),
  ],
);

Widget _playground(BuildContext context) {
  final hasDescription = context.knobs.boolean(
    label: 'description 표시',
    initialValue: true,
  );
  final hasAction = context.knobs.boolean(label: '버튼 표시', initialValue: true);
  final description = context.knobs.string(
    label: 'description',
    initialValue: '해당 지역에 제휴 업장이 생기면\n장소 미션을 알려드릴게요.',
  );
  final actionLabel = context.knobs.string(
    label: 'actionLabel',
    initialValue: '다른 지역 보기',
  );

  return AppEmptyState(
    title: context.knobs.string(
      label: 'title',
      initialValue: '이 지역에는 아직 장소 미션이 없어요',
    ),
    description: hasDescription ? description : null,
    actionLabel: hasAction ? actionLabel : null,
    onAction: hasAction ? () {} : null,
  );
}
