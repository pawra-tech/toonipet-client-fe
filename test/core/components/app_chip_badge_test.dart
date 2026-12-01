import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/components/app_badge.dart';
import 'package:toonipet_client_fe/core/components/app_chip.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

Color? _textColor(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

void main() {
  group('AppChip', () {
    testWidgets('탭하면 onTap이 호출된다', (tester) async {
      var count = 0;
      await tester.pumpWidget(
        _wrap(AppChip(label: '전체', onTap: () => count++)),
      );
      await tester.tap(find.text('전체'));

      expect(count, 1);
    });

    testWidgets('선택 상태에 맞는 색을 쓴다', (tester) async {
      await tester.pumpWidget(
        _wrap(AppChip(label: '전체', onTap: () {}, isSelected: true)),
      );
      await tester.pumpAndSettle();

      expect(_textColor(tester, '전체'), AppColors.textInversed);
    });

    testWidgets('onTap이 null이면 비활성 색을 쓴다', (tester) async {
      await tester.pumpWidget(
        _wrap(const AppChip(label: '전체', onTap: null, isSelected: true)),
      );

      expect(_textColor(tester, '전체'), AppColors.textDisabled);
    });

    testWidgets('사이즈별 높이가 같고 Outline도 Fill과 크기가 같다', (tester) async {
      for (final size in AppChipSize.values) {
        Future<Size> sizeOf(AppChipType type) async {
          await tester.pumpWidget(
            _wrap(AppChip(label: '전체', onTap: () {}, type: type, size: size)),
          );
          // AnimatedContainer가 이전 크기에서 애니메이션하므로 끝난 뒤에 잰다.
          await tester.pumpAndSettle();
          return tester.getSize(find.byType(AnimatedContainer));
        }

        final fill = await sizeOf(AppChipType.fill);
        final outline = await sizeOf(AppChipType.outline);
        expect(fill.height, size.height);
        expect(outline, fill);
      }
    });
  });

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
}
