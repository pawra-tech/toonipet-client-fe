import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_button_size.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_solid_button.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_text_button.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

void main() {
  group('AppSolidButton', () {
    testWidgets('사이즈별 높이가 고정되고 내용 폭만큼만 커진다', (tester) async {
      for (final size in AppButtonSize.values) {
        await tester.pumpWidget(
          _wrap(AppSolidButton(label: '버튼', onPressed: () {}, size: size)),
        );

        final rendered = tester.getSize(find.byType(FilledButton));
        expect(rendered.height, size.height);
        expect(rendered.width, lessThan(400));
      }
    });

    testWidgets('hover해도 그림자(elevation)가 생기지 않는다', (tester) async {
      await tester.pumpWidget(
        _wrap(AppSolidButton(label: '버튼', onPressed: () {})),
      );

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(gesture.removePointer);
      await gesture.addPointer(location: Offset.zero);
      await gesture.moveTo(tester.getCenter(find.byType(FilledButton)));
      await tester.pumpAndSettle();

      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(FilledButton),
          matching: find.byType(Material),
        ),
      );
      expect(material.elevation, 0);
    });

    testWidgets('isExpanded면 가로를 꽉 채운다', (tester) async {
      await tester.pumpWidget(
        _wrap(
          AppSolidButton(label: '저장하기', onPressed: () {}, isExpanded: true),
        ),
      );

      expect(tester.getSize(find.byType(FilledButton)).width, 800);
    });

    testWidgets('테두리가 있는 Secondary도 Primary와 크기가 같다', (tester) async {
      Future<Size> sizeOf(SolidButtonVariant variant) async {
        await tester.pumpWidget(
          _wrap(
            AppSolidButton(label: '버튼', onPressed: () {}, variant: variant),
          ),
        );
        return tester.getSize(find.byType(FilledButton));
      }

      expect(
        await sizeOf(SolidButtonVariant.secondary),
        await sizeOf(SolidButtonVariant.primary),
      );
    });

    testWidgets('onPressed가 null이면 탭되지 않고 60% 투명도로 보인다', (tester) async {
      await tester.pumpWidget(
        _wrap(const AppSolidButton(label: '버튼', onPressed: null)),
      );
      await tester.tap(find.text('버튼'));
      await tester.pumpAndSettle();

      final opacity = tester.widget<AnimatedOpacity>(
        find.byType(AnimatedOpacity),
      );
      expect(opacity.opacity, AppOpacity.muted);
    });

    testWidgets('탭하면 onPressed가 호출된다', (tester) async {
      var count = 0;
      await tester.pumpWidget(
        _wrap(AppSolidButton(label: '버튼', onPressed: () => count++)),
      );
      await tester.tap(find.text('버튼'));

      expect(count, 1);
    });

    testWidgets('아이콘은 버튼 글자색을 따른다', (tester) async {
      await tester.pumpWidget(
        _wrap(
          AppSolidButton(
            label: '버튼',
            onPressed: () {},
            variant: SolidButtonVariant.secondary,
            leadingIcon: AppIcons.add,
            trailingIcon: AppIcons.chevronRight,
          ),
        ),
      );

      expect(find.byType(AppIcon), findsNWidgets(2));
      final iconColor = IconTheme.of(tester.element(find.byType(AppIcon).first))
          .color;
      expect(iconColor, SolidButtonVariant.secondary.foreground);
    });

    testWidgets('비활성이면 variant와 상관없이 textDisabled로 그린다', (tester) async {
      for (final variant in SolidButtonVariant.values) {
        await tester.pumpWidget(
          _wrap(
            AppSolidButton(
              label: '버튼',
              onPressed: null,
              variant: variant,
              leadingIcon: AppIcons.add,
            ),
          ),
        );

        final iconColor = IconTheme.of(
          tester.element(find.byType(AppIcon)),
        ).color;
        expect(iconColor, AppColors.textDisabled, reason: variant.name);
      }
    });
  });

  group('AppTextButton', () {
    testWidgets('배경 없이 variant 글자색으로 그린다', (tester) async {
      await tester.pumpWidget(
        _wrap(
          AppTextButton(
            label: '삭제',
            onPressed: () {},
            variant: TextButtonVariant.danger,
            leadingIcon: AppIcons.x,
          ),
        ),
      );

      final iconColor = IconTheme.of(tester.element(find.byType(AppIcon)))
          .color;
      expect(iconColor, AppColors.textRed);
      expect(
        tester.getSize(find.byType(TextButton)).height,
        AppButtonSize.l.height,
      );
    });

    testWidgets('brand는 활성 상태에서 textBrand로 그린다', (tester) async {
      await tester.pumpWidget(
        _wrap(
          AppTextButton(
            label: '확인',
            onPressed: () {},
            variant: TextButtonVariant.brand,
            leadingIcon: AppIcons.add,
          ),
        ),
      );

      final iconColor = IconTheme.of(
        tester.element(find.byType(AppIcon)),
      ).color;
      expect(iconColor, AppColors.textBrand);
    });

    testWidgets('onPressed가 null이면 탭되지 않는다', (tester) async {
      await tester.pumpWidget(
        _wrap(const AppTextButton(label: '초기화', onPressed: null)),
      );
      await tester.tap(find.text('초기화'));
      await tester.pumpAndSettle();

      final opacity = tester.widget<AnimatedOpacity>(
        find.byType(AnimatedOpacity),
      );
      expect(opacity.opacity, AppOpacity.muted);
    });

    testWidgets('비활성이면 variant와 상관없이 textDisabled로 그린다', (tester) async {
      for (final variant in TextButtonVariant.values) {
        await tester.pumpWidget(
          _wrap(
            AppTextButton(
              label: '삭제',
              onPressed: null,
              variant: variant,
              leadingIcon: AppIcons.x,
            ),
          ),
        );

        final iconColor = IconTheme.of(
          tester.element(find.byType(AppIcon)),
        ).color;
        expect(iconColor, AppColors.textDisabled, reason: variant.name);
      }
    });
  });
}
