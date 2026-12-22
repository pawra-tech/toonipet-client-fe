import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/components/modal/app_modal.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_solid_button.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_text_button.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';

/// 버튼을 누르면 [modal]을 띄우고, 닫힐 때 돌려받은 값을 [results]에 쌓는다.
Widget _launcher(AppModal modal, List<bool?> results) => MaterialApp(
  theme: AppTheme.light,
  home: Builder(
    builder: (context) => Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () async =>
              results.add(await showAppModal(context, modal)),
          child: const Text('열기'),
        ),
      ),
    ),
  ),
);

Finder get _card => find
    .descendant(of: find.byType(AppModal), matching: find.byType(Material))
    .first;

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.text('열기'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Alert는 확인 텍스트 버튼 하나이고 누르면 true로 닫힌다', (tester) async {
    final results = <bool?>[];
    await tester.pumpWidget(
      _launcher(
        const AppModal.alert(title: '포인트 적립 완료', description: '적립됐어요.'),
        results,
      ),
    );
    await _open(tester);

    expect(find.text('포인트 적립 완료'), findsOneWidget);
    expect(find.byType(AppSolidButton), findsNothing);
    final button = tester.widget<AppTextButton>(find.byType(AppTextButton));
    expect(button.variant, TextButtonVariant.brand);

    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    expect(results, [true]);
    expect(find.byType(AppModal), findsNothing);
  });

  testWidgets('Confirm은 취소 false, 확인 true를 돌려준다', (tester) async {
    final results = <bool?>[];
    await tester.pumpWidget(
      _launcher(
        const AppModal.confirm(
          title: '미션을 포기할까요?',
          cancelLabel: '계속하기',
          confirmLabel: '포기하기',
          confirmVariant: SolidButtonVariant.danger,
        ),
        results,
      ),
    );

    await _open(tester);
    await tester.tap(find.text('계속하기'));
    await tester.pumpAndSettle();

    await _open(tester);
    await tester.tap(find.text('포기하기'));
    await tester.pumpAndSettle();

    expect(results, [false, true]);
  });

  testWidgets('시스템 뒤로가기로 닫으면 null을 돌려준다', (tester) async {
    final results = <bool?>[];
    await tester.pumpWidget(
      _launcher(const AppModal.confirm(title: '제목'), results),
    );
    await _open(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(results, [null]);
    expect(find.byType(AppModal), findsNothing);
  });

  testWidgets('Alert 버튼은 좌우 20, 설명 아래 16, 카드 아래 8에 놓인다', (tester) async {
    await tester.pumpWidget(
      _launcher(const AppModal.alert(title: '제목', description: '설명'), []),
    );
    await _open(tester);

    final card = tester.getRect(_card);
    final button = tester.getRect(find.byType(TextButton).last);
    final description = tester.getRect(find.text('설명'));
    expect(card.right - button.right, 20);
    expect(button.top - description.bottom, 16);
    expect(card.bottom - button.bottom, 8);
  });

  testWidgets('Confirm 두 버튼은 폭이 같고 사이 간격은 8이다', (tester) async {
    await tester.pumpWidget(_launcher(const AppModal.confirm(title: '제목'), []));
    await _open(tester);

    final cancel = tester.getRect(find.widgetWithText(FilledButton, '아니요'));
    final confirm = tester.getRect(find.widgetWithText(FilledButton, '예'));
    expect(cancel.width, confirm.width);
    expect(confirm.left - cancel.right, 8);
  });

  testWidgets('Confirm 버튼은 좌우 20, 설명 아래 24, 카드 아래 20에 놓인다', (tester) async {
    await tester.pumpWidget(
      _launcher(const AppModal.confirm(title: '제목', description: '설명'), []),
    );
    await _open(tester);

    final card = tester.getRect(_card);
    final cancel = tester.getRect(find.widgetWithText(FilledButton, '아니요'));
    final confirm = tester.getRect(find.widgetWithText(FilledButton, '예'));
    final description = tester.getRect(find.text('설명'));
    expect(cancel.left - card.left, 20);
    expect(card.right - confirm.right, 20);
    expect(cancel.top - description.bottom, 24);
    expect(card.bottom - cancel.bottom, 20);
  });

  testWidgets('카드는 폭 318을 넘지 않고, 좁은 화면에서는 좌우 36을 남긴다', (tester) async {
    await tester.pumpWidget(_launcher(const AppModal.alert(title: '제목'), []));
    await _open(tester);
    expect(tester.getSize(_card).width, AppModal.width);

    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpAndSettle();
    expect(tester.getSize(_card).width, 320 - 36 * 2);
  });

  testWidgets('딤을 탭해도 닫히지 않고 딤은 overlayScrim이다', (tester) async {
    await tester.pumpWidget(_launcher(const AppModal.alert(title: '제목'), []));
    await _open(tester);

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.byType(AppModal), findsOneWidget);

    final barrier = tester.widget<ModalBarrier>(find.byType(ModalBarrier).last);
    expect(barrier.color, AppColors.overlayScrim);
  });

  testWidgets('스크린리더에 제목을 이름으로 한 대화상자 영역으로 알린다', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _launcher(const AppModal.confirm(title: '미션을 포기할까요?'), []),
    );
    await _open(tester);

    expect(
      tester.getSemantics(_card),
      isSemantics(label: '미션을 포기할까요?', scopesRoute: true, namesRoute: true),
    );
    handle.dispose();
  });

  testWidgets('설명이 없으면 제목만 그린다', (tester) async {
    await tester.pumpWidget(_launcher(const AppModal.alert(title: '제목'), []));
    await _open(tester);

    final texts = tester.widgetList<Text>(
      find.descendant(of: find.byType(AppModal), matching: find.byType(Text)),
    );
    expect([for (final text in texts) text.data], ['제목', '확인']);
  });

  group('띄울 Navigator', () {
    /// 바깥 앱(최상위 Navigator) 안에 400×400 영역과 그 안의 Navigator를 두고, 안쪽 화면에서 모달을 띄운다.
    Future<void> pumpNested(
      WidgetTester tester, {
      required bool useRootNavigator,
    }) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox.square(
                dimension: 400,
                child: Navigator(
                  onGenerateRoute: (_) => MaterialPageRoute<void>(
                    builder: (context) => Center(
                      child: TextButton(
                        onPressed: () => showAppModal(
                          context,
                          const AppModal.alert(title: '안내'),
                          useRootNavigator: useRootNavigator,
                        ),
                        child: const Text('열기'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await _open(tester);
    }

    testWidgets('기본은 최상위 Navigator라 바깥 화면 전체 가운데에 뜬다', (tester) async {
      await pumpNested(tester, useRootNavigator: true);

      expect(tester.getCenter(_card).dx, closeTo(600, 1));
    });

    testWidgets('useRootNavigator가 false면 가장 가까운 Navigator 영역 안에 뜬다', (
      tester,
    ) async {
      await pumpNested(tester, useRootNavigator: false);

      expect(tester.getCenter(_card).dx, closeTo(200, 1));
    });
  });
}
