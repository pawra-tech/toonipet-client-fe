import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/media/photo_picker.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:toonipet_client_fe/features/mission/presentation/upload/widgets/photo_source_sheet.dart';

Widget _wrapSheet({
  ValueChanged<PhotoSource>? onSelect,
  VoidCallback? onClose,
}) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(
    body: Align(
      alignment: Alignment.bottomCenter,
      child: PhotoSourceSheet(
        onSelect: onSelect ?? (_) {},
        onClose: onClose ?? () {},
      ),
    ),
  ),
);

Finder _semanticsByLabel(String label) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.label == label,
);

/// 시트를 띄우고 닫힐 때 돌려받은 결과를 기록하는 테스트 호스트
class _SheetHost extends StatelessWidget {
  const _SheetHost({required this.onResult});

  final ValueChanged<PhotoSource?> onResult;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Center(
          child: Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  onResult(await showPhotoSourceSheet(context)),
              child: const Text('열기'),
            ),
          ),
        ),
      ),
    );
  }
}

void main() {
  testWidgets('제목·설명·카메라/앨범 항목·취소 버튼을 보여 준다', (tester) async {
    await tester.pumpWidget(_wrapSheet());

    expect(find.text('인증 사진 올리기'), findsOneWidget);
    expect(find.text('미션을 한 모습이 잘 보이는 사진을 골라주세요.'), findsOneWidget);
    expect(find.text('카메라로 촬영하기'), findsOneWidget);
    expect(find.text('지금 바로 사진을 찍어요'), findsOneWidget);
    expect(find.text('앨범에서 선택하기'), findsOneWidget);
    expect(find.text('갤러리에 있는 사진을 골라요'), findsOneWidget);
    expect(find.text('취소'), findsOneWidget);
  });

  testWidgets('카메라·앨범을 누르면 고른 출처로 onSelect가 불린다', (tester) async {
    final selected = <PhotoSource>[];
    await tester.pumpWidget(_wrapSheet(onSelect: selected.add));

    await tester.tap(find.text('카메라로 촬영하기'));
    await tester.tap(find.text('앨범에서 선택하기'));

    expect(selected, [PhotoSource.camera, PhotoSource.gallery]);
  });

  testWidgets('취소 버튼이나 손잡이를 누르면 onClose가 불린다', (tester) async {
    var closes = 0;
    await tester.pumpWidget(_wrapSheet(onClose: () => closes++));

    await tester.tap(find.text('취소'));
    await tester.tap(_semanticsByLabel('사진 선택 닫기'));

    expect(closes, 2);
  });

  testWidgets('손잡이와 카메라·앨범 항목을 스크린 리더에 버튼으로 알린다', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_wrapSheet());

    for (final label in [
      '사진 선택 닫기',
      '카메라로 촬영하기, 지금 바로 사진을 찍어요',
      '앨범에서 선택하기, 갤러리에 있는 사진을 골라요',
    ]) {
      expect(
        tester.getSemantics(_semanticsByLabel(label)),
        matchesSemantics(label: label, isButton: true, hasTapAction: true),
        reason: label,
      );
    }
    expect(
      tester.getSemantics(find.text('인증 사진 올리기')),
      matchesSemantics(label: '인증 사진 올리기', isHeader: true),
    );
    semantics.dispose();
  });

  group('showPhotoSourceSheet', () {
    Future<List<PhotoSource?>> pumpHost(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
      addTearDown(tester.view.reset);

      final results = <PhotoSource?>[];
      await tester.pumpWidget(_SheetHost(onResult: results.add));
      return results;
    }

    Future<void> openSheet(WidgetTester tester) async {
      await tester.tap(find.text('열기'));
      await tester.pumpAndSettle();
      expect(find.byType(PhotoSourceSheet), findsOneWidget);
    }

    testWidgets('카메라·앨범을 고르면 닫히며 고른 출처를 돌려준다', (tester) async {
      final results = await pumpHost(tester);

      await openSheet(tester);
      await tester.tap(find.text('카메라로 촬영하기'));
      await tester.pumpAndSettle();
      expect(find.byType(PhotoSourceSheet), findsNothing);

      await openSheet(tester);
      await tester.tap(find.text('앨범에서 선택하기'));
      await tester.pumpAndSettle();
      expect(find.byType(PhotoSourceSheet), findsNothing);

      expect(results, [PhotoSource.camera, PhotoSource.gallery]);
    });

    testWidgets('취소·손잡이·딤·뒤로가기로 닫으면 null을 돌려준다', (tester) async {
      final results = await pumpHost(tester);

      await openSheet(tester);
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();

      await openSheet(tester);
      await tester.tap(_semanticsByLabel('사진 선택 닫기'));
      await tester.pumpAndSettle();

      await openSheet(tester);
      // 시트 위쪽 딤 영역을 누른다.
      await tester.tapAt(const Offset(195, 100));
      await tester.pumpAndSettle();

      await openSheet(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(PhotoSourceSheet), findsNothing);
      expect(results, [null, null, null, null]);
    });

    testWidgets('아래로 끌어 내리면 닫히며 null을 돌려준다', (tester) async {
      final results = await pumpHost(tester);

      await openSheet(tester);
      await tester.fling(
        _semanticsByLabel('사진 선택 닫기'),
        const Offset(0, 300),
        1000,
      );
      await tester.pumpAndSettle();

      expect(find.byType(PhotoSourceSheet), findsNothing);
      expect(results, [null]);
    });

    testWidgets('작은 화면(375×667)·글자 2배에서도 넘치지 않는다', (tester) async {
      tester.view.physicalSize = const Size(375, 667);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 20, bottom: 0);
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(_SheetHost(onResult: (_) {}));
      await openSheet(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('취소'), findsOneWidget);
    });
  });
}
