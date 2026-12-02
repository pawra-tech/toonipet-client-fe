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

  group('폭', () {
    // 기본 테스트 폰트(Ahem)는 글자마다 폭이 글꼴 크기와 같아 라벨 폭을 계산할 수 있다.
    testWidgets('칩은 타입·상태와 상관없이 라벨 폭 + 좌우 패딩만큼만 차지한다', (tester) async {
      for (final type in AppChipType.values) {
        for (final size in AppChipSize.values) {
          for (final (isSelected, isEnabled) in [
            (false, true),
            (true, true),
            (false, false),
          ]) {
            await tester.pumpWidget(
              _wrap(
                AppChip(
                  label: '전체',
                  onTap: isEnabled ? () {} : null,
                  isSelected: isSelected,
                  type: type,
                  size: size,
                ),
              ),
            );
            await tester.pumpAndSettle();

            final labelWidth = tester.getSize(find.text('전체')).width;
            expect(
              tester.getSize(find.byType(AnimatedContainer)).width,
              labelWidth + size.horizontalPadding * 2,
              reason:
                  '${type.name} ${size.name} selected=$isSelected '
                  'enabled=$isEnabled',
            );
          }
        }
      }
    });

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

    testWidgets('Wrap 안에서 칩 여러 개가 한 줄에 나란히 놓인다', (tester) async {
      await tester.pumpWidget(
        _wrap(
          Wrap(
            children: [
              for (final label in ['전체', '대기중', '완료'])
                AppChip(label: label, onTap: () {}),
            ],
          ),
        ),
      );

      final tops = [
        for (final label in ['전체', '대기중', '완료'])
          tester.getTopLeft(find.text(label)).dy,
      ];
      expect(tops.toSet(), hasLength(1));
    });
  });
}
