import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_layout.dart';
import 'package:toonipet_client_fe/features/mission/presentation/upload/widgets/upload_box.dart';
import 'package:widgetbook/widgetbook.dart';

import 'mission_sample_image.dart';

final uploadBoxComponent = WidgetbookComponent(
  name: 'UploadBox',
  useCases: [
    WidgetbookUseCase(name: 'Playground', builder: _playground),
  ],
);

/// 빈 상태 배경(surfaceSecondary)이 Widgetbook 배경과 같아, 실제 화면처럼 흰 배경 위에 둔다.
Widget _playground(BuildContext context) {
  final hasImage = context.knobs.boolean(label: '사진 선택됨');
  return ColoredBox(
    color: AppColors.surfacePrimary,
    child: Padding(
      padding: const EdgeInsets.all(AppLayout.screenHorizontal),
      child: UploadBox(
        image: hasImage ? missionSampleImage : null,
        onAdd: () {},
        onRemove: () {},
      ),
    ),
  );
}
