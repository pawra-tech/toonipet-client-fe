import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_region_repository.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/mission_viewmodel.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/widgets/region_select_panel.dart';
import 'package:widgetbook/widgetbook.dart';

final regionSelectPanelComponent = WidgetbookComponent(
  name: 'RegionSelectPanel',
  useCases: [WidgetbookUseCase(name: 'Playground', builder: _playground)],
);

/// 패널 내용만 미리본다. 헤더 아래에서 내려오는 동작과 딤은 MissionPage에서 지역 버튼을 눌러 확인한다.
Widget _playground(BuildContext context) {
  final hasInitial = context.knobs.boolean(
    label: '적용된 지역 있음 (인천 연수구)',
    initialValue: true,
  );
  // 앱에서는 위치 방식이 정해지기 전까지 동작 없이(누를 수 없게) 둔다.
  final hasCurrentLocation = context.knobs.boolean(
    label: '현재 위치로 설정 동작 연결',
  );
  final incheon = FakeRegionRepository.regions[1];

  return ColoredBox(
    color: AppColors.overlayScrim,
    child: Align(
      alignment: Alignment.topCenter,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.r10),
        ),
        child: ColoredBox(
          color: AppColors.surfacePrimary,
          child: RegionSelectPanel(
            // knob을 바꾸면 처음 선택부터 다시 그린다.
            key: ValueKey(hasInitial),
            regions: FakeRegionRepository.regions,
            initialSelection: hasInitial
                ? RegionSelection(
                    province: incheon,
                    district: incheon.districts.first,
                  )
                : null,
            onApply: (_) {},
            onCurrentLocation: hasCurrentLocation ? () {} : null,
            onClose: () {},
          ),
        ),
      ),
    ),
  );
}
