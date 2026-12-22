// 공통 컴포넌트 UI 카탈로그. 개발용이라 앱 빌드에는 포함되지 않는다.
// 실행: flutter run -t widgetbook/main.dart -d chrome
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toonipet_client_fe/core/riverpod/app_retry.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';
import 'package:widgetbook/widgetbook.dart';

import 'use_cases/components/badge_use_cases.dart';
import 'use_cases/components/bottom_nav_use_cases.dart';
import 'use_cases/components/button_use_cases.dart';
import 'use_cases/components/chip_use_cases.dart';
import 'use_cases/components/empty_state_use_cases.dart';
import 'use_cases/components/header_use_cases.dart';
import 'use_cases/components/icon_use_cases.dart';
import 'use_cases/components/menu_item_use_cases.dart';
import 'use_cases/components/modal_use_cases.dart';
import 'use_cases/home/avatar_image_use_cases.dart';
import 'use_cases/home/home_page_use_cases.dart';
import 'use_cases/home/pet_status_card_use_cases.dart';
import 'use_cases/home/point_chip_use_cases.dart';
import 'use_cases/home/quick_menu_button_use_cases.dart';
import 'use_cases/mission/mission_card_use_cases.dart';
import 'use_cases/mission/mission_detail_page_use_cases.dart';
import 'use_cases/mission/mission_page_use_cases.dart';
import 'use_cases/mission/mission_submitted_page_use_cases.dart';
import 'use_cases/mission/mission_tab_bar_use_cases.dart';
import 'use_cases/mission/mission_upload_page_use_cases.dart';
import 'use_cases/mission/region_select_button_use_cases.dart';
import 'use_cases/mission/region_select_panel_use_cases.dart';
import 'use_cases/mission/upload_box_use_cases.dart';
import 'viewports.dart';

void main() {
  runApp(
    const ProviderScope(retry: appProviderRetry, child: ToonipetWidgetbook()),
  );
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
          children: [
            quickMenuButtonComponent,
            pointChipComponent,
            petStatusCardComponent,
            avatarImageComponent,
            homePageComponent,
          ],
        ),
        WidgetbookCategory(
          name: '미션',
          children: [
            missionCardComponent,
            uploadBoxComponent,
            regionSelectButtonComponent,
            missionTabBarComponent,
            regionSelectPanelComponent,
            missionPageComponent,
            missionDetailPageComponent,
            missionUploadPageComponent,
            missionSubmittedPageComponent,
          ],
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
          themes: [
            WidgetbookTheme(
              name: 'Light',
              // 흰 컴포넌트(카드·칩·헤더 등)가 캔버스에 묻히지 않도록 미리보기 바탕만 회색으로 둔다.
              // 앱 테마(AppTheme.light) 자체는 바꾸지 않는다.
              data: AppTheme.light.copyWith(
                scaffoldBackgroundColor: AppColors.surfaceSecondary,
              ),
            ),
          ],
        ),
        // 앱은 글자 배율을 상한까지만 키우므로 미리보기도 같은 범위로 둔다.
        TextScaleAddon(min: 1.0, max: AppTypography.maxTextScaleFactor),
        AlignmentAddon(initialAlignment: Alignment.center),
      ],
    );
  }
}
