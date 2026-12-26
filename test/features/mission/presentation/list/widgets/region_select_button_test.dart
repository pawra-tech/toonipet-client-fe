import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/widgets/region_select_button.dart';

Widget _wrap({
  bool isOpen = false,
  String label = '인천광역시 연수구',
  VoidCallback? onTap,
}) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(
    body: Center(
      child: RegionSelectButton(
        label: label,
        isOpen: isOpen,
        onTap: onTap ?? () {},
      ),
    ),
  ),
);

BoxDecoration _decoration(WidgetTester tester) =>
    tester
            .widget<Container>(
              find.descendant(
                of: find.byType(RegionSelectButton),
                matching: find.byType(Container),
              ),
            )
            .decoration!
        as BoxDecoration;

Finder _icon(AppIcons icon) => find.byWidgetPredicate(
  (widget) => widget is AppIcon && widget.icon == icon,
);

void main() {
  testWidgets('닫힘: 회색 배경, 테두리 없음, 아래 화살표(icon-tertiary)', (tester) async {
    await tester.pumpWidget(_wrap());

    final decoration = _decoration(tester);
    expect(decoration.color, AppColors.surfaceSecondary);
    expect(decoration.border, isNull);
    expect(
      tester.widget<AppIcon>(_icon(AppIcons.chevronDown)).color,
      AppColors.iconTertiary,
    );
    expect(
      tester.widget<Text>(find.text('인천광역시 연수구')).style?.color,
      AppColors.textSecondary,
    );
  });

  testWidgets('열림: 주황 배경·테두리, 위 화살표(icon-brand), 글자 text-brand', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(isOpen: true));

    final container = tester.widget<Container>(
      find.descendant(
        of: find.byType(RegionSelectButton),
        matching: find.byType(Container),
      ),
    );
    expect(
      (container.decoration! as BoxDecoration).color,
      AppColors.surfaceBrandSecondary,
    );
    expect(
      (container.foregroundDecoration! as BoxDecoration).border,
      Border.all(color: AppColors.borderBrand),
    );
    expect(
      tester.widget<AppIcon>(_icon(AppIcons.chevronUp)).color,
      AppColors.iconBrand,
    );
    expect(
      tester.widget<Text>(find.text('인천광역시 연수구')).style?.color,
      AppColors.textBrand,
    );
  });

  testWidgets('열고 닫아도 크기가 같고 높이는 30이다', (tester) async {
    await tester.pumpWidget(_wrap());
    final closed = tester.getSize(find.byType(RegionSelectButton));
    await tester.pumpWidget(_wrap(isOpen: true));
    final open = tester.getSize(find.byType(RegionSelectButton));

    expect(closed.height, 30);
    expect(open, closed);
  });

  testWidgets('누르면 onTap이 불린다', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_wrap(onTap: () => taps++));

    await tester.tap(find.byType(RegionSelectButton));
    expect(taps, 1);
  });

  testWidgets('좁은 자리에서 긴 지역명은 말줄임으로 자르고 넘치지 않는다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 120,
              child: RegionSelectButton(
                label: '경상북도 아주아주 긴 이름의 군',
                onTap: () {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('스크린 리더에 지역명과 펼침 상태를 알린다', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_wrap(isOpen: true));

    expect(
      tester.getSemantics(find.byType(RegionSelectButton)),
      matchesSemantics(
        label: '지역 선택, 인천광역시 연수구',
        isButton: true,
        hasExpandedState: true,
        isExpanded: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('위치 아이콘은 Fill 16(icon-brand), 화살표는 16이다', (tester) async {
    await tester.pumpWidget(_wrap());

    final pin = tester.widget<AppIcon>(_icon(AppIcons.mapPin));
    expect(pin.size, AppIconSize.s);
    expect(pin.isFilled, isTrue);
    expect(pin.color, AppColors.iconBrand);
    expect(
      tester.widget<AppIcon>(_icon(AppIcons.chevronDown)).size,
      AppIconSize.s,
    );
  });

  testWidgets('글자 2배에서도 열림·닫힘 모두 넘치지 않는다', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    for (final isOpen in [false, true]) {
      await tester.pumpWidget(_wrap(isOpen: isOpen));
      expect(tester.takeException(), isNull, reason: 'isOpen=$isOpen');
    }
  });
}
