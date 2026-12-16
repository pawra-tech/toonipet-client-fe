import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/components/bottom_nav/app_bottom_nav.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_layout.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:widgetbook/widgetbook.dart';

final bottomNavComponent = WidgetbookComponent(
  name: 'AppBottomNav',
  useCases: [
    WidgetbookUseCase(name: 'Playground', builder: _playground),
  ],
);

const _destinations = <AppBottomNavDestination>[
  (icon: AppIcons.home, label: '홈'),
  (icon: AppIcons.flag, label: '미션'),
  (icon: AppIcons.basket, label: '상점'),
  (icon: AppIcons.user, label: '마이'),
  (icon: AppIcons.heart, label: '찜'),
];

/// 탭을 눌러 인디케이터가 스프링으로 미끄러지는 모습과, 바 뒤로 콘텐츠가 지나가는 모습을 확인한다.
Widget _playground(BuildContext context) {
  final count = context.knobs.int.slider(
    label: '탭 개수',
    initialValue: 4,
    min: 2,
    max: _destinations.length,
  );
  return _NavPreview(destinations: _destinations.take(count).toList());
}

class _NavPreview extends StatefulWidget {
  const _NavPreview({required this.destinations});

  final List<AppBottomNavDestination> destinations;

  @override
  State<_NavPreview> createState() => _NavPreviewState();
}

class _NavPreviewState extends State<_NavPreview> {
  var _index = 0;

  @override
  Widget build(BuildContext context) {
    // 탭 개수 knob을 줄였을 때 선택 번호가 범위를 벗어나지 않게 한다.
    final index = _index.clamp(0, widget.destinations.length - 1);

    return Scaffold(
      backgroundColor: AppColors.surfaceSubtle,
      extendBody: true,
      body: ListView.separated(
        padding: AppLayout.screenPadding,
        itemCount: 12,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s6),
        itemBuilder: (_, _) => Container(
          height: 72,
          decoration: BoxDecoration(
            color: AppColors.surfaceTertiary,
            borderRadius: BorderRadius.circular(AppRadius.r6),
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        destinations: widget.destinations,
        currentIndex: index,
        onTap: (value) => setState(() => _index = value),
      ),
    );
  }
}
