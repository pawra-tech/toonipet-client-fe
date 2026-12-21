import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:toonipet_client_fe/core/route/app_page_transitions.dart';

Future<GoRouter> _pumpRouter(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const Scaffold(body: Text('아래 화면')),
        routes: [
          GoRoute(
            path: 'next',
            pageBuilder: (context, state) => pushTransitionPage(
              key: state.pageKey,
              child: const Scaffold(body: Text('새 화면')),
            ),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(MaterialApp.router(routerConfig: router));
  return router;
}

double _left(WidgetTester tester, String text) => tester
    .getTopLeft(
      find.ancestor(of: find.text(text), matching: find.byType(Scaffold)),
    )
    .dx;

void main() {
  testWidgets('새 화면이 300ms 동안 오른쪽에서 들어오고 아래 화면은 움직이지 않는다', (tester) async {
    final router = await _pumpRouter(tester);

    router.go('/next');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    final midway = _left(tester, '새 화면');
    expect(midway, greaterThan(0));
    expect(midway, lessThan(390));
    expect(_left(tester, '아래 화면'), 0);

    await tester.pump(const Duration(milliseconds: 150));
    expect(_left(tester, '새 화면'), 0);
  });

  testWidgets('뒤로 가면 오른쪽으로 빠진다', (tester) async {
    final router = await _pumpRouter(tester);
    router.go('/next');
    await tester.pumpAndSettle();

    router.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(_left(tester, '새 화면'), greaterThan(0));
    expect(_left(tester, '아래 화면'), 0);

    await tester.pumpAndSettle();
    expect(find.text('새 화면'), findsNothing);
  });

  testWidgets('동작 줄이기가 켜져 있으면 미끄러지지 않고 바로 보인다', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final router = await _pumpRouter(tester);

    router.go('/next');
    // 라우터가 새 화면을 올리는 프레임까지만 진행한다 (전환 시간은 흐르지 않음).
    await tester.pump();
    await tester.pump();

    // 첫 프레임부터 제자리에 있다 (미끄러지기 시작하는 바깥 위치에 한 번도 그려지지 않는다).
    expect(_left(tester, '새 화면'), 0);
  });
}
