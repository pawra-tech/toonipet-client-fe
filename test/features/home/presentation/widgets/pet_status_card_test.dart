import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/components/badge/app_badge.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_gradients.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:toonipet_client_fe/features/home/presentation/widgets/pet_status_card.dart';

Widget _wrap({String name = '냥냥이', int level = 7, double progress = 0.56}) =>
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.topCenter,
            child: PetStatusCard(name: name, level: level, progress: progress),
          ),
        ),
      ),
    );

// Container는 내부에 같은 장식의 DecoratedBox를 하나 더 만들므로, 트랙은 Container로만 찾는다.
// 레벨 뱃지(gray)도 같은 surfaceTertiary 배경이라 모서리 16으로 진행률 바 트랙만 고른다.
Finder get _track => find.descendant(
  of: find.byType(PetStatusCard),
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is Container &&
        widget.decoration is BoxDecoration &&
        (widget.decoration! as BoxDecoration).color ==
            AppColors.surfaceTertiary &&
        (widget.decoration! as BoxDecoration).borderRadius ==
            const BorderRadius.all(Radius.circular(16)),
  ),
);

Finder get _fill => find.descendant(
  of: find.byType(PetStatusCard),
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is DecoratedBox &&
        widget.decoration is BoxDecoration &&
        (widget.decoration as BoxDecoration).gradient == AppGradients.progress,
  ),
);

void main() {
  testWidgets('높이 111, 좌우 26, 이름 위 22, 이름→바 10, 바 아래 26(Figma 27 임시 보정)', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap());

    final card = tester.getRect(find.byType(PetStatusCard));
    final name = tester.getRect(find.text('냥냥이'));
    final track = tester.getRect(_track);
    expect(card.height, 111);
    expect(card.width, 800 - 32);
    expect(name.top - card.top, 22);
    expect(name.left - card.left, 26);
    expect(track.top - name.bottom, 10);
    expect(card.bottom - track.bottom, 26);
    expect(track.width, card.width - 52);
    expect(track.height, 26);
    // 이름이 짧아도 퍼센트는 오른쪽 끝(여백 26)에 붙는다.
    expect(card.right - tester.getRect(find.text('56%')).right, 26);
  });

  testWidgets('이름·퍼센트는 heading2Bold + textSecondary, 레벨은 AppBadge(gray, m)', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap());

    for (final text in ['냥냥이', '56%']) {
      final style = tester.widget<Text>(find.text(text)).style!;
      expect(style.fontSize, 18, reason: text);
      expect(style.fontWeight, FontWeight.w700, reason: text);
      expect(style.color, AppColors.textSecondary, reason: text);
    }
    final badge = tester.widget<AppBadge>(find.byType(AppBadge));
    expect(badge.label, 'LV.7');
    expect(badge.color, AppBadgeColor.gray);
    expect(badge.size, AppBadgeSize.m);
  });

  testWidgets('채움 폭은 진행률만큼이고 그라데이션을 쓴다', (tester) async {
    await tester.pumpWidget(_wrap(progress: 0.25));

    final track = tester.getRect(_track);
    final fill = tester.getRect(_fill);
    expect(fill.width, moreOrLessEquals(track.width * 0.25));
    expect(fill.left, track.left);
  });

  testWidgets('퍼센트는 내림하되 부동소수점 오차로 한 칸 내려가지 않는다', (tester) async {
    for (final (progress, label) in [
      (0.57, '57%'),
      (0.999, '99%'),
      (1.0, '100%'),
      (0.0, '0%'),
    ]) {
      await tester.pumpWidget(_wrap(progress: progress));
      expect(find.text(label), findsOneWidget, reason: '$progress');
    }
  });

  testWidgets('범위를 벗어난 진행률은 0~1로 잘라 그린다', (tester) async {
    await tester.pumpWidget(_wrap(progress: 1.4));
    expect(find.text('100%'), findsOneWidget);
    expect(
      tester.getSize(_fill).width,
      tester.getSize(_track).width,
    );

    await tester.pumpWidget(_wrap(progress: -0.2));
    expect(find.text('0%'), findsOneWidget);
  });

  testWidgets('이름이 길면 말줄임하고 퍼센트는 오른쪽 끝을 지킨다', (tester) async {
    await tester.pumpWidget(_wrap(name: '아주아주아주아주아주아주아주긴이름의반려동물'));

    expect(tester.takeException(), isNull);
    final card = tester.getRect(find.byType(PetStatusCard));
    expect(card.right - tester.getRect(find.text('56%')).right, 26);
  });

  testWidgets('스크린리더는 이름·레벨·경험치를 한 번에 읽는다', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_wrap());

    expect(
      tester.getSemantics(find.byType(PetStatusCard)),
      isSemantics(label: '냥냥이, 레벨 7, 경험치 56%'),
    );
    handle.dispose();
  });

  testWidgets('낮은 진행률에서도 채움이 트랙의 둥근 끝 밖으로 나가지 않도록 트랙이 잘라 그린다', (
    tester,
  ) async {
    // Figma 기준 화면(390)에서 트랙 폭은 306이라 1%·5%의 채움 폭(약 3·15)이 바 높이보다 좁다.
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final progress in [0.01, 0.05]) {
      await tester.pumpWidget(_wrap(progress: progress));

      final track = tester.widget<Container>(_track);
      expect(track.clipBehavior, Clip.antiAlias, reason: '$progress');
      // 채움은 트랙 안에 놓이고, 폭이 바 높이보다 좁은(세로 막대가 되는) 구간이다.
      final fill = tester.getRect(_fill);
      expect(
        fill.width,
        lessThan(PetStatusCard.barHeight),
        reason: '$progress',
      );
      expect(
        find.descendant(of: _track, matching: _fill),
        findsOneWidget,
        reason: '$progress',
      );
    }
  });
}
