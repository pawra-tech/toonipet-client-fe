import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/components/badge/app_badge.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:toonipet_client_fe/features/mission/presentation/widgets/reward_badge.dart';

Widget _wrap(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(body: Center(child: child)),
);

Color? _background(WidgetTester tester) =>
    ((tester
                .widget<Container>(
                  find.descendant(
                    of: find.byType(RewardBadge),
                    matching: find.byType(Container),
                  ),
                )
                .decoration)!
            as BoxDecoration)
        .color;

void main() {
  testWidgets('받을 보상은 주황 뱃지에 "+N"', (tester) async {
    await tester.pumpWidget(_wrap(const RewardBadge(point: 160)));

    expect(find.text('+160'), findsOneWidget);
    expect(_background(tester), AppBadgeColor.brand.background);
    expect(
      tester.widget<AppIcon>(find.byType(AppIcon)).icon,
      AppIcons.bone,
    );
  });

  testWidgets('받은 보상은 회색 뱃지에 "+N 획득"', (tester) async {
    await tester.pumpWidget(
      _wrap(const RewardBadge(point: 160, isEarned: true)),
    );

    expect(find.text('+160 획득'), findsOneWidget);
    expect(_background(tester), AppBadgeColor.gray.background);
  });

  testWidgets('높이는 공통 뱃지 S와 같다', (tester) async {
    await tester.pumpWidget(_wrap(const RewardBadge(point: 160)));

    expect(
      tester.getSize(find.byType(RewardBadge)).height,
      AppBadgeSize.s.height,
    );
  });
}
