import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/components/badge/app_badge.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/widgets/mission_card.dart';
import 'package:toonipet_client_fe/features/mission/presentation/widgets/reward_badge.dart';

import '../../test_image.dart';

Widget _wrap({
  MissionCardStatus status = MissionCardStatus.available,
  String title = '산책하러 나가기',
  VoidCallback? onTap,
  ImageProvider? thumbnail,
}) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(
    body: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Align(
        alignment: Alignment.topCenter,
        child: MissionCard(
          title: title,
          summary: '간단하게 산책하러 가볼까요?',
          rewardPoint: 160,
          thumbnail: thumbnail ?? testImage,
          status: status,
          onTap: onTap,
        ),
      ),
    ),
  ),
);

void _useFigmaScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// 완료 표시: 썸네일 위 주황 원.
Finder get _completedMark => find.byWidgetPredicate(
  (widget) =>
      widget is Container &&
      widget.decoration is BoxDecoration &&
      (widget.decoration! as BoxDecoration).shape == BoxShape.circle &&
      (widget.decoration! as BoxDecoration).color == AppColors.surfaceBrand,
);

void main() {
  testWidgets('390 화면에서 카드는 358×106, 썸네일은 74×74다', (tester) async {
    _useFigmaScreen(tester);
    await tester.pumpWidget(_wrap());

    expect(tester.getSize(find.byType(MissionCard)), const Size(358, 106));
    expect(tester.getSize(find.byType(Image)), const Size.square(74));
    // 카드 안쪽 여백 16: 썸네일이 카드 왼쪽 위에서 16씩 떨어져 있다.
    final card = tester.getTopLeft(find.byType(MissionCard));
    expect(tester.getTopLeft(find.byType(Image)) - card, const Offset(16, 16));
  });

  testWidgets('시작 전에는 보상 뱃지만 보인다', (tester) async {
    await tester.pumpWidget(_wrap());

    // 보상 뱃지도 AppBadge로 그리므로, 보상 뱃지 하나만 있어 상태 뱃지가 없음을 확인한다.
    expect(find.byType(AppBadge), findsOneWidget);
    expect(find.widgetWithText(RewardBadge, '+160'), findsOneWidget);
    expect(_completedMark, findsNothing);
  });

  testWidgets('대기중이면 대기중 뱃지와 보상 뱃지가 보인다', (tester) async {
    await tester.pumpWidget(_wrap(status: MissionCardStatus.waiting));

    expect(find.widgetWithText(AppBadge, '대기중'), findsOneWidget);
    expect(find.text('+160'), findsOneWidget);
    expect(_completedMark, findsNothing);
  });

  testWidgets('완료면 완료 뱃지·획득 표기와 썸네일 완료 표시가 보인다', (tester) async {
    await tester.pumpWidget(_wrap(status: MissionCardStatus.completed));

    expect(find.widgetWithText(AppBadge, '완료'), findsOneWidget);
    expect(find.text('+160 획득'), findsOneWidget);
    expect(_completedMark, findsOneWidget);
    expect(tester.getSize(_completedMark), const Size.square(32));
    // 완료 원은 썸네일 가운데에 놓인다.
    expect(
      tester.getCenter(_completedMark),
      tester.getCenter(find.byType(Image)),
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is ColoredBox && widget.color == AppColors.overlayScrim,
      ),
      findsOneWidget,
    );
  });

  testWidgets('카드를 누르면 onTap이 불린다', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_wrap(onTap: () => taps++));

    await tester.tap(find.byType(MissionCard));
    expect(taps, 1);
  });

  testWidgets('긴 제목은 한 줄 말줄임으로 자르고 넘치지 않는다', (tester) async {
    _useFigmaScreen(tester);
    await tester.pumpWidget(_wrap(title: '아주 긴 미션 제목' * 5));

    final title = tester.widget<Text>(find.textContaining('아주 긴 미션 제목'));
    expect(title.maxLines, 1);
    expect(title.overflow, TextOverflow.ellipsis);
    expect(tester.takeException(), isNull);
  });

  testWidgets('글자 2배에서도 모든 상태가 넘치지 않는다', (tester) async {
    _useFigmaScreen(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    for (final status in MissionCardStatus.values) {
      await tester.pumpWidget(_wrap(status: status));
      expect(tester.takeException(), isNull, reason: status.name);
    }
  });

  testWidgets('스크린 리더에는 제목·설명·상태·보상을 한 번에 읽어 준다', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _wrap(status: MissionCardStatus.waiting, onTap: () {}),
    );

    expect(
      tester.getSemantics(find.byType(MissionCard)),
      matchesSemantics(
        label: '산책하러 나가기, 간단하게 산책하러 가볼까요?, 대기중, 보상 뼈다귀 160개',
        isButton: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('onTap이 없으면 버튼으로 알리지 않는다', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_wrap());

    expect(
      tester.getSemantics(find.byType(MissionCard)),
      matchesSemantics(
        label: '산책하러 나가기, 간단하게 산책하러 가볼까요?, 보상 뼈다귀 160개',
      ),
    );
    handle.dispose();
  });

  testWidgets('썸네일을 불러오지 못하면 회색 칸을 그린다', (tester) async {
    await tester.pumpWidget(_wrap(thumbnail: const FailingImage()));
    await tester.pump();

    expect(
      find.descendant(
        of: find.byType(MissionCard),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is ColoredBox && widget.color == AppColors.surfaceTertiary,
        ),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
