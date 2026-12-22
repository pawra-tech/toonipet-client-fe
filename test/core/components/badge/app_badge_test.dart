import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/components/badge/app_badge.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';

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

    testWidgets('글자 2배면 라벨이 잘리지 않도록 높이가 늘어난다', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      for (final size in AppBadgeSize.values) {
        await tester.pumpWidget(
          _wrap(
            AppBadge(label: '+160', size: size, leadingIcon: AppIcons.bone),
          ),
        );

        final badge = tester.getRect(find.byType(AppBadge));
        final label = tester.getRect(find.text('+160'));
        expect(badge.height, greaterThan(size.height));
        expect(badge.top, lessThanOrEqualTo(label.top));
        expect(badge.bottom, greaterThanOrEqualTo(label.bottom));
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

  group('앞 아이콘', () {
    testWidgets('지정하지 않으면 아이콘 없이 라벨만 보여 준다', (tester) async {
      await tester.pumpWidget(_wrap(const AppBadge(label: '+160')));

      expect(find.byType(AppIcon), findsNothing);
    });

    testWidgets('켜면 라벨 앞에 라벨과 같은 색으로 그리고, Fill이 있는 아이콘은 Fill로 그린다', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const AppBadge(
            label: '+160',
            color: AppBadgeColor.brand,
            leadingIcon: AppIcons.bone,
          ),
        ),
      );

      final icon = tester.widget<AppIcon>(find.byType(AppIcon));
      expect(icon.icon, AppIcons.bone);
      expect(icon.isFilled, isTrue);
      expect(icon.color, AppBadgeColor.brand.foreground);
      expect(
        tester.getTopLeft(find.byType(AppIcon)).dx,
        lessThan(tester.getTopLeft(find.text('+160')).dx),
      );
    });

    testWidgets('Fill이 없는 아이콘은 Line으로 그린다', (tester) async {
      await tester.pumpWidget(
        _wrap(const AppBadge(label: '사진', leadingIcon: AppIcons.camera)),
      );

      expect(tester.widget<AppIcon>(find.byType(AppIcon)).isFilled, isFalse);
    });

    testWidgets('높이는 그대로이고 폭은 아이콘 + 간격 + 라벨 + 좌우 패딩이다', (tester) async {
      for (final size in AppBadgeSize.values) {
        await tester.pumpWidget(
          _wrap(
            AppBadge(label: '+160', size: size, leadingIcon: AppIcons.bone),
          ),
        );

        final labelWidth = tester.getSize(find.text('+160')).width;
        final iconWidth = tester.getSize(find.byType(AppIcon)).width;
        final badgeSize = tester.getSize(find.byType(AppBadge));
        expect(badgeSize.height, size.height);
        expect(
          badgeSize.width,
          iconWidth + AppSpacing.s1 + labelWidth + size.horizontalPadding * 2,
        );
      }
    });
  });
}
