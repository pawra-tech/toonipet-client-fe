import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/components/badge/app_badge.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

Color? _textColor(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

void main() {
  group('AppBadge', () {
    testWidgets('사이즈별 높이와 색을 적용한다', (tester) async {
      for (final size in AppBadgeSize.values) {
        await tester.pumpWidget(
          _wrap(
            AppBadge(label: 'LV.7', color: AppBadgeColor.success, size: size),
          ),
        );

        expect(tester.getSize(find.byType(Container)).height, size.height);
        expect(_textColor(tester, 'LV.7'), AppColors.systemSuccessText);
      }
    });
  });

  group('폭', () {
    testWidgets('뱃지는 라벨 폭 + 좌우 패딩만큼만 차지한다', (tester) async {
      for (final size in AppBadgeSize.values) {
        await tester.pumpWidget(_wrap(AppBadge(label: 'LV.7', size: size)));

        final labelWidth = tester.getSize(find.text('LV.7')).width;
        expect(
          tester.getSize(find.byType(AppBadge)).width,
          labelWidth + size.horizontalPadding * 2,
        );
      }
    });
  });
}
