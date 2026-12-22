import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/components/bottom_nav/app_bottom_nav.dart';
import 'package:toonipet_client_fe/core/components/bottom_nav/app_bottom_nav_item.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_layout.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';

const _destinations = <AppBottomNavDestination>[
  (icon: AppIcons.home, label: '홈'),
  (icon: AppIcons.flag, label: '미션'),
  (icon: AppIcons.basket, label: '상점'),
  (icon: AppIcons.user, label: '마이'),
];

Widget _app({int currentIndex = 0, ValueChanged<int>? onTap}) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(
    extendBody: true,
    body: const SizedBox.expand(),
    bottomNavigationBar: AppBottomNav(
      destinations: _destinations,
      currentIndex: currentIndex,
      onTap: onTap ?? (_) {},
    ),
  ),
);

Finder _item(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byType(AppBottomNavItem),
);

Finder get _indicator => find.byWidgetPredicate(
  (widget) =>
      widget is DecoratedBox &&
      widget.decoration is BoxDecoration &&
      (widget.decoration as BoxDecoration).color == AppColors.surfaceSubtle,
);

void main() {
  testWidgets('바는 높이 62, 좌우 16 여백이고 칸과 인디케이터는 높이 54다', (tester) async {
    await tester.pumpWidget(_app());

    final bar = tester.getRect(
      find
          .descendant(
            of: find.byType(AppBottomNav),
            matching: find.byType(Container),
          )
          .first,
    );
    expect(bar.height, AppBottomNav.height);
    expect(bar.left, AppLayout.screenHorizontal);
    expect(bar.right, 800 - AppLayout.screenHorizontal);

    expect(tester.getSize(_item('홈')).height, AppBottomNav.itemHeight);
    expect(tester.getSize(_indicator).height, AppBottomNav.itemHeight);
    // 탭은 균등 폭으로 나뉜다.
    expect(tester.getSize(_item('홈')).width, tester.getSize(_item('마이')).width);
  });

  group('화면 아래 간격', () {
    Future<double> gapBelowBar(WidgetTester tester, double systemInset) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = FakeViewPadding(bottom: systemInset);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app());

      final bar = tester.getRect(
        find
            .descendant(
              of: find.byType(AppBottomNav),
              matching: find.byType(Container),
            )
            .first,
      );
      return 844 - bar.bottom;
    }

    testWidgets('시스템 여백이 없으면 최소 간격만큼 띄운다', (tester) async {
      expect(await gapBelowBar(tester, 0), AppBottomNav.minBottomGap);
    });

    testWidgets('시스템 여백이 더 크면(iPhone 홈 인디케이터) 그 위에 놓인다', (tester) async {
      expect(await gapBelowBar(tester, 34), 34);
    });
  });

  testWidgets('선택된 탭만 Fill 아이콘이고 아이콘·라벨이 Figma 위치에 놓인다', (tester) async {
    await tester.pumpWidget(_app(currentIndex: 1));

    final icons = tester.widgetList<AppIcon>(find.byType(AppIcon)).toList();
    expect(
      [for (final icon in icons) icon.isFilled],
      [false, true, false, false],
    );

    final itemTop = tester.getTopLeft(_item('미션')).dy;
    final iconTop = tester
        .getTopLeft(
          find.descendant(of: _item('미션'), matching: find.byType(AppIcon)),
        )
        .dy;
    expect(iconTop - itemTop, 5);
    // 라벨은 아이콘 영역 29 아래, 라벨 영역 25의 가운데 (Figma 실측 41.5)
    expect(tester.getCenter(find.text('미션')).dy - itemTop, 29 + 25 / 2);
  });

  testWidgets('탭하면 onTap으로 번호만 알리고 선택은 바깥에서 바꾼다', (tester) async {
    final tapped = <int>[];
    await tester.pumpWidget(_app(onTap: tapped.add));

    await tester.tap(find.text('상점'));
    await tester.pumpAndSettle();

    expect(tapped, [2]);
    // currentIndex가 그대로라 인디케이터도 첫 칸에 남아 있다.
    expect(tester.getTopLeft(_indicator).dx, tester.getTopLeft(_item('홈')).dx);
  });

  testWidgets('currentIndex가 바뀌면 인디케이터가 그 칸으로 이동한다', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpWidget(_app(currentIndex: 3));

    // 이동 중에는 아직 목표 칸에 도착하지 않았다.
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      tester.getTopLeft(_indicator).dx,
      lessThan(tester.getTopLeft(_item('마이')).dx),
    );

    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(_indicator).dx,
      moreOrLessEquals(tester.getTopLeft(_item('마이')).dx, epsilon: 0.01),
    );
  });

  testWidgets('동작 줄이기가 켜져 있으면 인디케이터가 바로 이동한다', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(_app());
    await tester.pumpWidget(_app(currentIndex: 2));
    await tester.pump();

    expect(tester.getTopLeft(_indicator).dx, tester.getTopLeft(_item('상점')).dx);
  });

  testWidgets('글자 크기를 2배로 키워도 라벨은 상한(1.3배)까지만 커지고 칸을 넘치지 않는다', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(_app());

    expect(tester.takeException(), isNull);
    expect(tester.getSize(_item('홈')).height, AppBottomNav.itemHeight);
    expect(
      MediaQuery.textScalerOf(tester.element(find.text('홈'))).scale(1),
      AppTypography.maxTextScaleFactor,
    );
  });

  testWidgets('탭마다 따로 읽히고 선택된 탭만 selected다', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(currentIndex: 1));

    expect(
      tester.getSemantics(_item('미션')),
      isSemantics(label: '미션', isButton: true, isSelected: true),
    );
    expect(
      tester.getSemantics(_item('홈')),
      isSemantics(label: '홈', isButton: true, isSelected: false),
    );
    handle.dispose();
  });

  testWidgets('끝 칸으로 갈 때 스프링 overshoot가 안쪽 경계에서 잘리지 않는다', (tester) async {
    await tester.pumpWidget(_app(currentIndex: 3));
    await tester.pumpWidget(_app());

    // 0번 칸을 지나쳐 왼쪽으로 넘어가는 프레임이 있어야 스프링이 그대로 반영된 것이다.
    final firstLeft = tester.getTopLeft(_item('홈')).dx;
    var minLeft = double.infinity;
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      final left = tester.getTopLeft(_indicator).dx;
      if (left < minLeft) minLeft = left;
    }
    expect(minLeft, lessThan(firstLeft));

    // 넘어간 부분은 Stack이 아니라 바깥 Container의 둥근 클립이 자른다.
    final stack = tester.widget<Stack>(
      find.descendant(
        of: find.byType(AppBottomNav),
        matching: find.byType(Stack),
      ),
    );
    expect(stack.clipBehavior, Clip.none);
  });
}
