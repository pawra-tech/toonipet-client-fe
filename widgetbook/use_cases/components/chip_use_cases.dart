import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/components/chip/app_chip.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:widgetbook/widgetbook.dart';

final chipComponent = WidgetbookComponent(
  name: 'AppChip',
  useCases: [
    WidgetbookUseCase(name: 'Playground', builder: _playground),
    WidgetbookUseCase(name: '선택 동작', builder: _selectable),
  ],
);

AppChipType _typeKnob(BuildContext context) => context.knobs.object.dropdown(
  label: 'type',
  options: AppChipType.values,
  labelBuilder: (value) => value.name,
);

AppChipSize _sizeKnob(BuildContext context) => context.knobs.object.dropdown(
  label: 'size',
  options: AppChipSize.values,
  initialOption: AppChipSize.m,
  labelBuilder: (value) => '${value.name} (${value.height.toInt()})',
);

Widget _playground(BuildContext context) {
  final isEnabled = context.knobs.boolean(label: 'enabled', initialValue: true);

  return AppChip(
    label: context.knobs.string(label: 'label', initialValue: '전체'),
    onTap: isEnabled ? () {} : null,
    isSelected: context.knobs.boolean(label: 'isSelected', initialValue: false),
    type: _typeKnob(context),
    size: _sizeKnob(context),
  );
}

/// 미션 목록 필터처럼 하나를 골라 선택 상태가 바뀌는 모습을 확인한다.
Widget _selectable(BuildContext context) {
  return _ChipGroup(type: _typeKnob(context), size: _sizeKnob(context));
}

class _ChipGroup extends StatefulWidget {
  const _ChipGroup({required this.type, required this.size});

  final AppChipType type;
  final AppChipSize size;

  @override
  State<_ChipGroup> createState() => _ChipGroupState();
}

class _ChipGroupState extends State<_ChipGroup> {
  static const _labels = ['전체', '대기중', '완료'];
  String _selected = _labels.first;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.s4,
      children: [
        for (final label in _labels)
          AppChip(
            label: label,
            onTap: () => setState(() => _selected = label),
            isSelected: label == _selected,
            type: widget.type,
            size: widget.size,
          ),
      ],
    );
  }
}
