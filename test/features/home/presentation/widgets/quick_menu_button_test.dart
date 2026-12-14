import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:toonipet_client_fe/features/home/presentation/widgets/quick_menu_button.dart';

const _imageKey = Key('image');

Widget _wrap({bool hasNewBadge = false, VoidCallback? onTap}) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(
    body: Align(
      alignment: Alignment.topLeft,
      child: QuickMenuButton(
        label: '꾸미기',
        image: const SizedBox.expand(key: _imageKey),
        hasNewBadge: hasNewBadge,
        onTap: onTap ?? () {},
      ),
    ),
  ),
);

Finder get _badge => find.byWidgetPredicate(
  (widget) =>
      widget is DecoratedBox &&
      widget.decoration is BoxDecoration &&
      (widget.decoration as BoxDecoration).color == AppColors.iconRed,
);

void main() {
  testWidgets('높이 89, 폭은 최소 73이고 그림은 위 12에 38×33으로 놓인다', (tester) async {
    await tester.pumpWidget(_wrap());

    final card = tester.getRect(find.byType(QuickMenuButton));
    final image = tester.getRect(find.byKey(_imageKey));
    expect(card.height, 89);
    expect(card.width, greaterThanOrEqualTo(QuickMenuButton.minWidth));
    expect(image.size, const Size(38, 33));
    expect(image.top - card.top, 12);
    // 그림과 라벨 사이 8, 라벨 아래 12
    final label = tester.getRect(find.text('꾸미기'));
    expect(label.top - image.bottom, 8);
    expect(card.bottom - label.bottom, 12);
  });

  testWidgets('라벨은 body1Medium + textSecondary다', (tester) async {
    await tester.pumpWidget(_wrap());

    final style = tester.widget<Text>(find.text('꾸미기')).style!;
    expect(style.fontSize, 16);
    expect(style.fontWeight, FontWeight.w500);
    expect(style.color, AppColors.textSecondary);
  });

  testWidgets('새 소식이 있으면 4×4 빨간 점이 오른쪽 12, 라벨 윗선에 놓인다', (tester) async {
    await tester.pumpWidget(_wrap());
    expect(_badge, findsNothing);

    await tester.pumpWidget(_wrap(hasNewBadge: true));
    final card = tester.getRect(find.byType(QuickMenuButton));
    final badge = tester.getRect(_badge);
    expect(badge.size, const Size(4, 4));
    expect(card.right - badge.right, 12);
    expect(badge.top, tester.getRect(find.text('꾸미기')).top);
  });

  testWidgets('탭하면 onTap이 호출되고 스크린리더는 새 소식 여부까지 읽는다', (tester) async {
    final handle = tester.ensureSemantics();
    var count = 0;
    await tester.pumpWidget(_wrap(hasNewBadge: true, onTap: () => count++));

    await tester.tap(find.byType(QuickMenuButton));
    expect(count, 1);
    expect(
      tester.getSemantics(find.byType(QuickMenuButton)),
      isSemantics(label: '꾸미기, 새 소식 있음', isButton: true),
    );
    handle.dispose();
  });

  testWidgets('글자를 키우면 잘리지 않고 카드가 늘어난다', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(_wrap());

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(QuickMenuButton)).height,
      greaterThan(89),
    );
  });
}
