import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';
import 'package:toonipet_client_fe/features/home/presentation/widgets/point_chip.dart';

Widget _wrap(int point) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(20),
      child: Align(
        alignment: Alignment.topLeft,
        child: PointChip(point: point),
      ),
    ),
  ),
);

Finder get _chip => find.descendant(
  of: find.byType(PointChip),
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is Container &&
        widget.decoration is BoxDecoration &&
        (widget.decoration! as BoxDecoration).color == AppColors.surfacePrimary,
  ),
);

void main() {
  testWidgets('Figma 프레임대로 칩은 x 14·높이 36, 숫자는 칩 왼쪽 36·오른쪽 8에 놓인다', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(300));

    final frame = tester.getRect(find.byType(PointChip));
    final chip = tester.getRect(_chip);
    final label = tester.getRect(find.text('300'));
    expect(frame.height, 38);
    expect(chip.left - frame.left, 14);
    expect(chip.height, 36);
    expect(chip.top - frame.top, 1);
    expect(label.left - chip.left, 36);
    expect(chip.right - label.right, 8);
    // 뼈다귀 칸(38) 끝에서 숫자까지 12
    expect(label.left - (frame.left + 38), 12);
  });

  testWidgets('뼈다귀 SVG(42×45)는 38 칸과 같은 중심에 놓여 칩 밖으로 넘친다', (tester) async {
    await tester.pumpWidget(_wrap(300));

    final frame = tester.getRect(find.byType(PointChip));
    final bone = tester.getRect(find.byType(SvgPicture));
    expect(bone.size, const Size(42, 45));
    expect(bone.left - frame.left, -2);
    expect(bone.top - frame.top, -3.5);
  });

  testWidgets('숫자는 body1Bold + textTertiary, 칩 모서리는 10이다', (tester) async {
    await tester.pumpWidget(_wrap(300));

    final style = tester.widget<Text>(find.text('300')).style!;
    expect(style.fontSize, 16);
    expect(style.fontWeight, FontWeight.w700);
    expect(style.color, AppColors.textTertiary);
    final decoration =
        tester.widget<Container>(_chip).decoration! as BoxDecoration;
    expect(decoration.borderRadius, BorderRadius.circular(10));
  });

  testWidgets('자릿수가 늘면 칩이 숫자 폭만큼 넓어진다', (tester) async {
    await tester.pumpWidget(_wrap(300));
    final short = tester.getSize(_chip).width;

    await tester.pumpWidget(_wrap(12500));
    expect(tester.getSize(_chip).width, greaterThan(short));
  });

  testWidgets('스크린리더는 "포인트 300"으로 읽는다', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_wrap(300));

    expect(
      tester.getSemantics(find.byType(PointChip)),
      isSemantics(label: '포인트 300'),
    );
    handle.dispose();
  });

  testWidgets('글자를 2배로 키워도 숫자는 상한(1.3배)까지만 커지고 칩 높이 36 안에서 넘치지 않는다', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(_wrap(300));

    expect(tester.takeException(), isNull);
    expect(tester.getSize(_chip).height, 36);
    // 고정 높이 칸 안의 Center라 상한이 빠져도 넘침 예외 없이 글자만 잘릴 수 있어 배율을 직접 본다.
    expect(
      MediaQuery.textScalerOf(tester.element(find.text('300'))).scale(1),
      AppTypography.maxTextScaleFactor,
    );
  });
}
