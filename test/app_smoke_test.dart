import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/riverpod/app_retry.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';
import 'package:toonipet_client_fe/features/home/presentation/page/home_page.dart';
import 'package:toonipet_client_fe/main.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(
    const ProviderScope(retry: appProviderRetry, child: MyApp()),
  );
  // Fake 레포지토리의 응답 지연(0.8초)이 끝날 때까지 기다린다.
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('앱이 오류 없이 홈 화면을 렌더링한다', (tester) async {
    await _pumpApp(tester);

    expect(find.byType(HomePage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('앱 전체 글자 배율', () {
    for (final (deviceScale, expectedSize) in [
      (2.0, 10 * AppTypography.maxTextScaleFactor), // 상한으로 줄인다
      (1.2, 12.0), // 상한 아래는 기기 설정 그대로
      (0.85, 8.5), // 하한은 두지 않는다
    ]) {
      testWidgets(
        '기기 설정 $deviceScale배 → 글자 10이 ${expectedSize.toStringAsFixed(1)}',
        (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = deviceScale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          await _pumpApp(tester);

          final scaler = MediaQuery.textScalerOf(
            tester.element(find.byType(HomePage)),
          );
          expect(scaler.scale(10), moreOrLessEquals(expectedSize));
          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
