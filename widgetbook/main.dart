// 공통 컴포넌트 UI 카탈로그. 개발용이라 앱 빌드에는 포함되지 않는다.
// 실행: flutter run -t widgetbook/main.dart -d chrome
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:widgetbook/widgetbook.dart';

import 'use_cases/badge_use_cases.dart';
import 'use_cases/bottom_nav_use_cases.dart';
import 'use_cases/button_use_cases.dart';
import 'use_cases/chip_use_cases.dart';
import 'use_cases/empty_state_use_cases.dart';
import 'use_cases/header_use_cases.dart';
import 'use_cases/home/point_chip_use_cases.dart';
import 'use_cases/home/quick_menu_button_use_cases.dart';
import 'use_cases/icon_use_cases.dart';
import 'use_cases/menu_item_use_cases.dart';
import 'use_cases/modal_use_cases.dart';
import 'viewports.dart';

void main() {
  runApp(const ProviderScope(child: ToonipetWidgetbook()));
}

class ToonipetWidgetbook extends StatelessWidget {
  const ToonipetWidgetbook({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook.material(
      directories: [
        WidgetbookCategory(
          name: '공통 컴포넌트',
          children: [
            iconComponent,
            solidButtonComponent,
            textButtonComponent,
            chipComponent,
            badgeComponent,
            headerComponent,
            bottomNavComponent,
            modalComponent,
            menuItemComponent,
            emptyStateComponent,
          ],
        ),
        WidgetbookCategory(
          name: '홈',
          children: [quickMenuButtonComponent, pointChipComponent],
        ),
      ],
      // 애드온 순서가 적용 순서다: 기기 크기 → 테마 → 글자 배율 → 정렬
      addons: [
        ViewportAddon([
          Viewports.none,
          IosViewports.iPhoneSE, // 가장 작은 화면
          IosViewports.iPhone13, // Figma 기준 (390×844)
          ToonipetViewports.iPhone17,
          ToonipetViewports.iPhoneDuoFolded,
          ToonipetViewports.iPhoneDuoUnfolded,
          ToonipetViewports.galaxyS26,
          ToonipetViewports.galaxyZFold8Folded,
          ToonipetViewports.galaxyZFold8Unfolded,
        ]),
        MaterialThemeAddon(
          themes: [WidgetbookTheme(name: 'Light', data: AppTheme.light)],
        ),
        TextScaleAddon(min: 1.0, max: 2.0),
        AlignmentAddon(initialAlignment: Alignment.center),
      ],
    );
  }
}
