import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/features/home/presentation/widgets/avatar_image.dart';

void main() {
  group('AvatarImage.providerFor', () {
    test('asset:/// 주소는 앞의 슬래시를 뗀 경로로 AssetImage를 만든다', () {
      final provider = AvatarImage.providerFor(
        'asset:///assets/images/home_avatar_sample.png',
      );

      expect(provider, isA<AssetImage>());
      expect(
        (provider as AssetImage).assetName,
        'assets/images/home_avatar_sample.png',
      );
    });

    test('슬래시 없는 asset: 주소도 같은 경로가 된다', () {
      final provider = AvatarImage.providerFor('asset:assets/images/a.png');

      expect((provider as AssetImage).assetName, 'assets/images/a.png');
    });

    test('https 주소는 NetworkImage를 만든다', () {
      final provider = AvatarImage.providerFor(
        'https://example.com/avatar.png',
      );

      expect(provider, isA<NetworkImage>());
      expect((provider as NetworkImage).url, 'https://example.com/avatar.png');
    });
  });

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
