import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/widgets/mission_tab_bar.dart';
import 'package:widgetbook/widgetbook.dart';

final missionTabBarComponent = WidgetbookComponent(
  name: 'MissionTabBar',
  useCases: [WidgetbookUseCase(name: 'Playground', builder: _playground)],
);

Widget _playground(BuildContext context) => const _TabBarPreview();

/// 탭을 눌러 선택이 바뀌는 모습을 보도록 선택 상태를 여기서 든다.
class _TabBarPreview extends StatefulWidget {
  const _TabBarPreview();

  @override
  State<_TabBarPreview> createState() => _TabBarPreviewState();
}

class _TabBarPreviewState extends State<_TabBarPreview> {
  var _selected = MissionType.activity;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surfacePrimary,
      child: Padding(
        padding: const EdgeInsets.all(AppPadding.p8),
        child: Align(
          alignment: Alignment.topCenter,
          child: MissionTabBar(
            selected: _selected,
            onSelect: (type) => setState(() => _selected = type),
          ),
        ),
      ),
    );
  }
}
