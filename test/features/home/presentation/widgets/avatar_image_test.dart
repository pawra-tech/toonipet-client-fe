import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/features/home/presentation/widgets/avatar_image.dart';

void main() {
  testWidgets('샘플 에셋 이미지를 오류 없이 그린다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox.square(
            dimension: 200,
            child: AvatarImage(
              url: 'asset:///assets/images/home_avatar_sample.png',
              semanticLabel: '아바타',
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.bySemanticsLabel('아바타'), findsOneWidget);
  });

  testWidgets('없는 에셋이면 예외 대신 빈 자리로 그린다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AvatarImage(url: 'asset:///assets/images/not_exists.png'),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SizedBox), findsWidgets);
  });
}
