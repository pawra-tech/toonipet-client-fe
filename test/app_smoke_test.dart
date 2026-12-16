import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/riverpod/app_retry.dart';
import 'package:toonipet_client_fe/features/home/presentation/page/home_page.dart';
import 'package:toonipet_client_fe/main.dart';

void main() {
  testWidgets('앱이 오류 없이 홈 화면을 렌더링한다', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(retry: appProviderRetry, child: MyApp()),
    );
    // Fake 레포지토리의 응답 지연(0.8초)이 끝날 때까지 기다린다.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
